import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../services/api_service.dart';
import '../theme/app_theme.dart';

class ChatMessage {
  final String id;
  final String sender; // "user" or "king"
  final String type; // "text", "image", "video", "music", "audio"
  final String content; // text content or URL/Asset path
  final String? mediaDuration; // e.g. "03:45"
  final DateTime timestamp;
  final String? fileName; // name of song or media

  ChatMessage({
    required this.id,
    required this.sender,
    required this.type,
    required this.content,
    this.mediaDuration,
    required this.timestamp,
    this.fileName,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'sender': sender,
    'type': type,
    'content': content,
    'mediaDuration': mediaDuration,
    'timestamp': timestamp.toIso8601String(),
    'fileName': fileName,
  };

  factory ChatMessage.fromJson(Map<String, dynamic> json) => ChatMessage(
    id: json['id'] ?? '',
    sender: json['sender'] ?? 'user',
    type: json['type'] ?? 'text',
    content: json['content'] ?? '',
    mediaDuration: json['mediaDuration'],
    timestamp: DateTime.parse(
      json['timestamp'] ?? DateTime.now().toIso8601String(),
    ),
    fileName: json['fileName'],
  );
}

class KingChatScreen extends StatefulWidget {
  final bool isEnglish;

  const KingChatScreen({super.key, this.isEnglish = false});

  @override
  State<KingChatScreen> createState() => _KingChatScreenState();
}

class _KingChatScreenState extends State<KingChatScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<ChatMessage> _messages = [];

  WebSocket? _webSocket;
  StreamSubscription? _wsSubscription;
  bool _isConnected = false;
  bool _isTyping = false;
  bool _showEmoji = false;
  bool _showAttachments = false;

  // Voice recording mock state
  bool _isRecording = false;
  int _recordingSeconds = 0;
  Timer? _recordingTimer;

  // Active audio player for voice notes & music inside chat
  AudioPlayer? _activeAudioPlayer;
  String? _currentlyPlayingMsgId;
  Duration _audioPosition = Duration.zero;
  Duration _audioDuration = Duration.zero;
  StreamSubscription? _posSub;
  StreamSubscription? _durSub;
  StreamSubscription? _compSub;

  // List of classic Mohamed Mounir responses for the chatbot simulation
  final List<String> _arKingReplies = [
    "يا ليل يا عين يا ليل لا لا.. منور يا بطل وسعيد بوجودك معايا! 👑",
    "شبابيك الدنيا كلها شبابيك.. وعينيك هي السكة والباب الوحيد لقلبي. 🌟",
    "شيروفين يا جميل، عامل إيه؟ النوبة بتسلم عليك وعلى كل الحبايب. ⛵",
    "من أول لمسة حبيبي.. الفن هو رسالتي ليكم وهو اللي بيجمعنا دايماً. 🎵",
    "في عشق البنات أنا دُبت وتعبت.. مرحباً بك في عالمي الموسيقي الأصيل. 🎤",
    "علموني عينيكي أسافر.. علموني ألا أعود إلا بمحبتكم وتقديركم. ❤️",
    "أنا قلبي مساكن شعبية.. وجوه عيوني ناس تانية.. وبحبكم كلكم من كل قلبي! 🛖",
    "طعم البيوت دافي وجميل ويجمعنا.. شكراً لمحبتكم الكبيرة ودعمكم المستمر. 🏠",
    "يا أهل العرب والطرب.. الموسيقى هي لغة السلام والمحبة اللي بتوحدنا. 🎸",
    "النوبة هي روحي وقلبي، والنيل بيجري في عروقي وبيروي أغانينا وتراثنا. 🌴",
    "صوتك وصلني يا غالي.. خليك دايماً متفائل وبتحب الحياة والخير لكل الناس! ✨",
  ];

  final List<String> _enKingReplies = [
    "Oh night, oh eyes... Welcome, my friend! So glad you're here with me! 👑",
    "The windows of the world are all open... and your eyes are the only way to my heart. 🌟",
    "How are you doing, my beautiful friend? Sending you love from Nubia. ⛵",
    "From the very first touch... Art is my message to you, it's what connects us. 🎵",
    "In the love of girls, I fell... Welcome to my musical world! 🎤",
    "Your eyes taught me to travel... and never return without your love. ❤️",
    "My heart is a warm Nubian home, welcoming all of you with open arms! 🛖",
    "The taste of home is warm and beautiful. Thank you for your immense love. 🏠",
    "Oh people of music and song... Melody is the language of peace that unites us. 🎸",
    "Nubia is my soul, and the Nile flows in my veins, watering our heritage. 🌴",
    "Your voice reached me! Stay positive, keep loving life, and spread kindness! ✨",
  ];

  @override
  void initState() {
    super.initState();
    _connectWebSocket();
    _loadWelcomeMessage();
  }

  void _loadWelcomeMessage() {
    setState(() {
      _messages.add(
        ChatMessage(
          id: 'welcome',
          sender: 'king',
          type: 'text',
          content:
              widget.isEnglish
                  ? "Welcome to King Special's World. Ask me anything. Send your musical works, whether songs, melodies, or lyrics, and they will be reviewed.Feel free to contact me.👑"
                  : "مرحبا بك فى عالم الكينج الخاص اسالنى ما تشاء ارسل اعمالك من الحان او كلمات و ستتم مراجعتها تواصل معى. 👑",
          timestamp: DateTime.now(),
        ),
      );
    });
  }

  // Convert HTTP API URL to WebSocket URL
  String get _websocketUrl {
    final base = ApiService.baseUrl.replaceAll('/api', '');
    if (base.startsWith('http://')) {
      return '${base.replaceAll('http://', 'ws://')}/ws/chat';
    } else if (base.startsWith('https://')) {
      return '${base.replaceAll('https://', 'wss://')}/ws/chat';
    }
    return 'ws://localhost:8000/ws/chat';
  }

  void _connectWebSocket() async {
    if (kIsWeb) {
      debugPrint("WebSockets via dart:io are not supported on web. Falling back to simulation mode.");
      _enableSimulationMode();
      return;
    }
    final wsUrl = _websocketUrl;
    debugPrint('Connecting to WS: $wsUrl');
    try {
      _webSocket = await WebSocket.connect(
        wsUrl,
      ).timeout(const Duration(seconds: 2));
      _wsSubscription = _webSocket!.listen(
        (data) {
          try {
            final decoded = jsonDecode(data);
            final msg = ChatMessage.fromJson(decoded);
            // Avoid duplicates
            if (!_messages.any((m) => m.id == msg.id)) {
              setState(() {
                _messages.add(msg);
              });
              _scrollToBottom();
            }
          } catch (e) {
            debugPrint("WS parse error: $e");
          }
        },
        onError: (err) {
          debugPrint("WS error: $err");
          _enableSimulationMode();
        },
        onDone: () {
          debugPrint("WS connection closed.");
          _enableSimulationMode();
        },
      );
      setState(() {
        _isConnected = true;
      });
    } catch (e) {
      debugPrint("WS connect failed: $e");
      _enableSimulationMode();
    }
  }

  void _enableSimulationMode() {
    if (mounted) {
      setState(() {
        _isConnected = false;
      });
    }
  }

  @override
  void dispose() {
    _wsSubscription?.cancel();
    _webSocket?.close();
    _textController.dispose();
    _scrollController.dispose();
    _recordingTimer?.cancel();
    _disposeAudioPlayer();
    super.dispose();
  }

  void _disposeAudioPlayer() {
    _posSub?.cancel();
    _durSub?.cancel();
    _compSub?.cancel();
    _activeAudioPlayer?.dispose();
    _activeAudioPlayer = null;
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  // Play audio for voice notes and music
  Future<void> _playMessageAudio(String messageId, String assetPath) async {
    _disposeAudioPlayer();

    if (_currentlyPlayingMsgId == messageId) {
      // Toggle pause
      setState(() {
        _currentlyPlayingMsgId = null;
      });
      return;
    }

    final player = AudioPlayer();
    _activeAudioPlayer = player;

    _posSub = player.onPositionChanged.listen((pos) {
      setState(() {
        _audioPosition = pos;
      });
    });

    _durSub = player.onDurationChanged.listen((dur) {
      setState(() {
        _audioDuration = dur;
      });
    });

    _compSub = player.onPlayerComplete.listen((event) {
      setState(() {
        _currentlyPlayingMsgId = null;
        _audioPosition = Duration.zero;
      });
    });

    setState(() {
      _currentlyPlayingMsgId = messageId;
      _audioPosition = Duration.zero;
      _audioDuration = Duration.zero;
    });

    try {
      // assetPath will be "audio/Shababek.mp3"
      await player.play(AssetSource(assetPath));
    } catch (e) {
      debugPrint("Audio play error: $e");
      setState(() {
        _currentlyPlayingMsgId = null;
      });
    }
  }

  void _sendMessage(
    String text, {
    String type = 'text',
    String? mediaUrl,
    String? duration,
    String? fileName,
  }) {
    if (text.trim().isEmpty && mediaUrl == null) return;

    final msgId = DateTime.now().millisecondsSinceEpoch.toString();
    final message = ChatMessage(
      id: msgId,
      sender: 'user',
      type: type,
      content: mediaUrl ?? text,
      mediaDuration: duration,
      timestamp: DateTime.now(),
      fileName: fileName,
    );

    // If connected, broadcast via WebSocket
    if (_isConnected &&
        _webSocket != null &&
        _webSocket!.readyState == WebSocket.open) {
      _webSocket!.add(jsonEncode(message.toJson()));
    } else {
      // Local simulation mode
      setState(() {
        _messages.add(message);
      });
      _scrollToBottom();
      _triggerBotReply(text, type);
    }

    _textController.clear();
    setState(() {
      _showEmoji = false;
      _showAttachments = false;
    });
    _scrollToBottom();
  }

  // Bot response simulator
  void _triggerBotReply(String userText, String type) {
    setState(() {
      _isTyping = true;
    });
    _scrollToBottom();

    // The King replies with a delay
    Timer(const Duration(milliseconds: 2200), () {
      if (!mounted) return;

      ChatMessage reply;
      final replyId = DateTime.now().millisecondsSinceEpoch.toString();

      // Simple keyword matching for interactive chatbot
      String replyText = "";
      final textLower = userText.toLowerCase();

      if (type == 'audio') {
        replyText =
            widget.isEnglish
                ? "That is a beautiful voice message! Singing is the food of the soul. Listen to this recording..."
                : "تسجيل صوتي جميل جداً يا غالي! الموسيقى هي نبض الحياة. اسمع التسجيل ده مني...";
      } else if (type == 'image') {
        replyText =
            widget.isEnglish
                ? "What a lovely photo! It captures a moment of truth. Here is one of my memories."
                : "صورة رائعة! الصورة دايماً بتعبر عن لحظة صدق حقيقية. ودي صورة من ذكرياتي...";
      } else if (type == 'music') {
        replyText =
            widget.isEnglish
                ? "Ah, you sent a song! Music connects all of us. Let's sing together."
                : "الله على ذوقك! الموسيقى دايماً بتجمعنا وبتقرب القلوب.. خلينا نغني سوا.";
      } else if (textLower.contains("حب") ||
          textLower.contains("love") ||
          textLower.contains("بحبك")) {
        replyText =
            widget.isEnglish
                ? "Love is the message of all my songs. I love you all too! ❤️"
                : "الحب هو أساس كل غنوة غنيتها.. وأنا بحبكم أكتر بكتير والله! ❤️";
      } else if (textLower.contains("نوبة") ||
          textLower.contains("nubia") ||
          textLower.contains("نوبي")) {
        replyText =
            widget.isEnglish
                ? "Nubia is where my soul rests. The land of gold and authentic heritage. 🌴⛵"
                : "النوبة هي روحي ومطرح قلبي.. بلاد الذهب والنيل والأصل الطيب. 🌴⛵";
      } else if (textLower.contains("شبابيك") ||
          textLower.contains("shababek")) {
        replyText =
            widget.isEnglish
                ? "Shababek was a turning point in Egyptian music! Glad you remember it. 🌟"
                : "ألبوم شبابيك كان نقلة فنية وموسيقية غيرت حاجات كتير.. سعيد إنك فاكره دايماً. 🌟";
      } else {
        // Random fallback reply
        final random = Random();
        final replies = widget.isEnglish ? _enKingReplies : _arKingReplies;
        replyText = replies[random.nextInt(replies.length)];
      }

      // Sometimes King sends a music/audio message back!
      final randomType = Random().nextInt(5);
      if (randomType == 3) {
        reply = ChatMessage(
          id: replyId,
          sender: 'king',
          type: 'music',
          content: 'audio/Shababek.mp3', // Play Shababek
          fileName:
              widget.isEnglish
                  ? 'Shababek (Original)'
                  : 'شبابيك (النسخة الأصلية)',
          mediaDuration: '04:15',
          timestamp: DateTime.now(),
        );
      } else if (randomType == 4) {
        reply = ChatMessage(
          id: replyId,
          sender: 'king',
          type: 'audio',
          content: 'audio/Shababek.mp3',
          mediaDuration: '00:45',
          timestamp: DateTime.now(),
        );
      } else {
        reply = ChatMessage(
          id: replyId,
          sender: 'king',
          type: 'text',
          content: replyText,
          timestamp: DateTime.now(),
        );
      }

      setState(() {
        _isTyping = false;
        _messages.add(reply);
      });
      _scrollToBottom();

      // If connected to WS, also broadcast the King's reply to everyone
      if (_isConnected &&
          _webSocket != null &&
          _webSocket!.readyState == WebSocket.open) {
        _webSocket!.add(jsonEncode(reply.toJson()));
      }
    });
  }

  // Custom mock recording triggers
  void _toggleRecording() {
    if (_isRecording) {
      // Stop and send
      _recordingTimer?.cancel();
      setState(() {
        _isRecording = false;
      });
      // Send mock audio
      _sendMessage(
        'audio/Shababek.mp3',
        type: 'audio',
        duration: _formatDuration(_recordingSeconds),
        fileName: widget.isEnglish ? 'Voice Note' : 'تسجيل صوتي',
      );
    } else {
      // Start recording
      setState(() {
        _isRecording = true;
        _recordingSeconds = 0;
        _showEmoji = false;
        _showAttachments = false;
      });
      _recordingTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
        setState(() {
          _recordingSeconds++;
        });
      });
    }
  }

  String _formatDuration(int totalSeconds) {
    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  // Open Media Chooser Overlay
  void _showMediaChooser() {
    setState(() {
      _showAttachments = !_showAttachments;
      _showEmoji = false;
    });
  }

  // Standard emojis – 65 total
  final List<String> _emojis = [
    // ─ Royalty & Music ─
    '👑', '🎤', '🎵', '🎶', '🎷', '🎸', '🎹', '🥁', '🎺', '🎻',
    // ─ Feelings ─
    '❤️', '🧡', '💛', '💚', '💙', '💜', '💗', '💖', '💓', '😍',
    '😄', '😊', '😘', '😎', '😜', '🥰', '🙏', '🤩', '😢', '😂',
    // ─ Hands & People ─
    '👏', '🔥', '👌', '✌️', '🤝', '🙌', '🥳', '👍', '👊', '🤚',
    // ─ Nature & Egypt ─
    '🚢', '🌴', '🌊', '⛵', '🛖', '☘️', '🇪🇬', '🌅', '🌙', '✨',
    // ─ Objects & Symbols ─
    '🛶', '🎆', '🎁', '🎉', '❤️‍🔥', '💋', '💎', '🏆', '🌟', '🌈',
    // ─ Misc ─
    '☕', '🌻', '🌺', '💃', '🕺', '🎀',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.night,
      appBar: AppBar(
        backgroundColor: const Color(0xff221107),
        elevation: 2,
        shadowColor: AppColors.gold.withValues(alpha: 0.3),
        leadingWidth: 70,
        leading: Row(
          children: [
            const SizedBox(width: 4),
            IconButton(
              icon: const Icon(Icons.arrow_back, color: AppColors.gold),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              onPressed: () => Navigator.of(context).pop(),
            ),
            Stack(
              clipBehavior: Clip.none,
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: AppColors.gold,
                  backgroundImage: const AssetImage(
                    'assets/images/onboarding_king.jpeg',
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.gold, width: 1.2),
                    ),
                  ),
                ),
                Positioned(
                  top: -8,
                  left: -2,
                  child: Transform.rotate(
                    angle: -0.2,
                    child: const Icon(
                      Icons.star_rounded,
                      color: AppColors.gold,
                      size: 14,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Flexible(
                  child: Text(
                    widget.isEnglish ? 'The King' : 'الكينج محمد منير',
                    style: GoogleFonts.cairo(
                      color: AppColors.plaster,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(Icons.verified, color: Colors.blue, size: 14),
              ],
            ),
            Row(
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    color: Colors.green,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  _isTyping
                      ? (widget.isEnglish ? 'typing...' : 'يكتب الآن...')
                      : (widget.isEnglish ? 'Online' : 'متصل الآن'),
                  style: GoogleFonts.cairo(
                    color: _isTyping ? AppColors.gold : Colors.green,
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Status bar showing WebSocket Connection State
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 12),
              color:
                  _isConnected
                      ? Colors.green.withValues(alpha: 0.15)
                      : AppColors.clay.withValues(alpha: 0.15),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    _isConnected
                        ? Icons.cloud_done_rounded
                        : Icons.cloud_off_rounded,
                    color: _isConnected ? Colors.green : AppColors.clay,
                    size: 14,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    _isConnected
                        ? (widget.isEnglish
                            ? "WebSocket connected (Live Chat)"
                            : "متصل بالخادم (شات لحظي)")
                        : (widget.isEnglish
                            ? "Simulation Mode (Offline)"
                            : "التواصل مع الكينج محمد منير"),
                    style: GoogleFonts.cairo(
                      color:
                          _isConnected
                              ? Colors.green[300]
                              : AppColors.plasterDeep,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            // Main Chat Area
            Expanded(
              child: Stack(
                children: [
                  // Mounir Background
                  Positioned.fill(
                    child: Image.asset(
                      'assets/images/onboarding_king.jpeg',
                      fit: BoxFit.cover,
                    ),
                  ),
                  // Dark overlay for chat readability
                  Positioned.fill(
                    child: Container(
                      color: Colors.black.withValues(alpha: 0.72),
                    ),
                  ),
                  // Message ListView
                  ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(12),
                    itemCount: _messages.length + (_isTyping ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index == _messages.length && _isTyping) {
                        return _buildTypingIndicator();
                      }
                      final message = _messages[index];
                      return _buildChatBubble(message);
                    },
                  ),
                ],
              ),
            ),

            // Attachment Bar Overlay
            if (_showAttachments) _buildAttachmentPanel(),

            // Chat Input Controller Bar
            _buildInputBar(),

            // Emoji Picker Panel
            if (_showEmoji) _buildEmojiPicker(),
          ],
        ),
      ),
    );
  }

  Widget _buildTypingIndicator() {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0xff22140c),
          borderRadius: const BorderRadius.only(
            topRight: Radius.circular(16),
            topLeft: Radius.circular(16),
            bottomRight: Radius.circular(16),
          ),
          border: Border.all(color: AppColors.wood.withValues(alpha: 0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.isEnglish ? "The King is typing " : "الكينج يكتب الآن ",
              style: GoogleFonts.cairo(
                color: AppColors.plasterDeep,
                fontSize: 11,
              ),
            ),
            const SizedBox(width: 4),
            _BouncingDots(),
          ],
        ),
      ),
    );
  }

  Widget _buildChatBubble(ChatMessage msg) {
    final isMe = msg.sender == 'user';
    final bubbleColor =
        isMe
            ? AppColors.turquoiseDark.withValues(alpha: 0.85)
            : const Color(0xff2a180f);
    final borderSide =
        isMe
            ? BorderSide(color: AppColors.turquoise.withValues(alpha: 0.3))
            : const BorderSide(color: AppColors.gold, width: 0.8);

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.76,
        ),
        decoration: BoxDecoration(
          color: bubbleColor,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: isMe ? const Radius.circular(16) : Radius.zero,
            bottomRight: isMe ? Radius.zero : const Radius.circular(16),
          ),
          border: Border.fromBorderSide(borderSide),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.2),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Sender Name (if not me)
              if (!isMe)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.star_rounded,
                      color: AppColors.gold,
                      size: 12,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      widget.isEnglish ? 'The King' : 'الكينج',
                      style: GoogleFonts.cairo(
                        color: AppColors.gold,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              if (!isMe) const SizedBox(height: 4),

              // Content according to message type
              _buildBubbleContent(msg),

              const SizedBox(height: 4),
              // Time and read/sent receipt
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _formatTime(msg.timestamp),
                    style: GoogleFonts.cairo(
                      color: Colors.white60,
                      fontSize: 8,
                    ),
                  ),
                  if (isMe) ...[
                    const SizedBox(width: 4),
                    Icon(
                      _isConnected
                          ? Icons.done_all_rounded
                          : Icons.done_rounded,
                      color: _isConnected ? Colors.blue[300] : Colors.white60,
                      size: 12,
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBubbleContent(ChatMessage msg) {
    final isMe = msg.sender == 'user';
    switch (msg.type) {
      case 'image':
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              onTap: () => _viewFullMedia(msg.content, true),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: msg.content.startsWith('assets/')
                    ? Image.asset(
                        msg.content,
                        fit: BoxFit.cover,
                        width: 220,
                        height: 180,
                        errorBuilder: (c, e, s) => Image.asset(
                          'assets/images/onboarding_king.jpeg',
                          fit: BoxFit.cover,
                          width: 220,
                          height: 180,
                        ),
                      )
                    : Image.network(
                        msg.content,
                        fit: BoxFit.cover,
                        width: 220,
                        height: 180,
                        errorBuilder: (c, e, s) => Image.asset(
                          'assets/images/onboarding_king.jpeg',
                          fit: BoxFit.cover,
                          width: 220,
                          height: 180,
                        ),
                      ),
              ),
            ),
            if (msg.fileName != null) ...[
              const SizedBox(height: 6),
              Text(
                msg.fileName!,
                style: GoogleFonts.cairo(color: Colors.white, fontSize: 12),
              ),
            ],
          ],
        );
      case 'video':
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              onTap: () => _viewFullMedia(msg.content, false),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Image.asset(
                      'assets/images/onboarding_king.jpeg',
                      fit: BoxFit.cover,
                    ),
                    Container(
                      color: Colors.black38,
                      width: double.infinity,
                      height: 150,
                    ),
                    Container(
                      decoration: const BoxDecoration(
                        color: Colors.white24,
                        shape: BoxShape.circle,
                      ),
                      padding: const EdgeInsets.all(8),
                      child: const Icon(
                        Icons.play_arrow_rounded,
                        color: AppColors.gold,
                        size: 40,
                      ),
                    ),
                    Positioned(
                      bottom: 8,
                      right: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.8),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          msg.mediaDuration ?? "0:30",
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              msg.fileName ?? (widget.isEnglish ? "Video Clip" : "كليب غنائي"),
              style: GoogleFonts.cairo(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        );
      case 'music':
        final isPlaying = _currentlyPlayingMsgId == msg.id;
        return Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: Colors.black26,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              // Vinyl rotation animation or standard icon
              _MusicVinylIcon(isPlaying: isPlaying),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      msg.fileName ?? "شبابيك",
                      style: GoogleFonts.cairo(
                        color: AppColors.gold,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      widget.isEnglish ? "Mohamed Mounir" : "محمد منير",
                      style: GoogleFonts.cairo(
                        color: AppColors.plaster,
                        fontSize: 9,
                      ),
                    ),
                    if (isPlaying) ...[
                      const SizedBox(height: 4),
                      LinearProgressIndicator(
                        value:
                            _audioDuration.inMilliseconds > 0
                                ? _audioPosition.inMilliseconds /
                                    _audioDuration.inMilliseconds
                                : 0.0,
                        backgroundColor: Colors.white24,
                        color: AppColors.gold,
                        minHeight: 2,
                      ),
                    ],
                  ],
                ),
              ),
              GestureDetector(
                onTap: () => _playMessageAudio(msg.id, msg.content),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8.0,
                    vertical: 4.0,
                  ),
                  child: Icon(
                    isPlaying
                        ? Icons.pause_circle_filled_rounded
                        : Icons.play_circle_filled_rounded,
                    color: AppColors.gold,
                    size: 32,
                  ),
                ),
              ),
            ],
          ),
        );
      case 'audio': // Voice Note
        final isPlaying = _currentlyPlayingMsgId == msg.id;
        return Row(
          children: [
            GestureDetector(
              onTap: () => _playMessageAudio(msg.id, msg.content),
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Icon(
                  isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                  color: isMe ? Colors.white : AppColors.gold,
                  size: 24,
                ),
              ),
            ),
            Expanded(child: _VoiceWaveform(isPlaying: isPlaying)),
            const SizedBox(width: 6),
            Text(
              msg.mediaDuration ?? "0:04",
              style: GoogleFonts.cairo(color: Colors.white70, fontSize: 10),
            ),
          ],
        );
      case 'text':
      default:
        return Text(
          msg.content,
          style: GoogleFonts.cairo(
            color: Colors.white,
            fontSize: 13,
            height: 1.4,
          ),
        );
    }
  }

  void _viewFullMedia(String url, bool isImage) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder:
            (context) => Scaffold(
              backgroundColor: Colors.black,
              appBar: AppBar(
                backgroundColor: Colors.black,
                foregroundColor: Colors.white,
              ),
              body: Center(
                child:
                    isImage
                        ? Image.network(
                          url,
                          fit: BoxFit.contain,
                          errorBuilder:
                              (c, e, s) => Image.asset(
                                'assets/images/onboarding_king.jpeg',
                              ),
                        )
                        : Stack(
                          alignment: Alignment.center,
                          children: [
                            Image.asset(
                              'assets/images/onboarding_king.jpeg',
                              fit: BoxFit.contain,
                            ),
                            const Icon(
                              Icons.play_circle_outline,
                              color: Colors.white,
                              size: 80,
                            ),
                            Positioned(
                              bottom: 40,
                              child: Text(
                                widget.isEnglish
                                    ? "Playing Clip..."
                                    : "جاري تشغيل الكليب...",
                                style: GoogleFonts.cairo(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
              ),
            ),
      ),
    );
  }

  String _formatTime(DateTime time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  Widget _buildAttachmentPanel() {
    return Container(
      color: const Color(0xff2c170d),
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildAttachmentItem(
                icon: Icons.image_rounded,
                color: Colors.purple,
                label: widget.isEnglish ? 'Photo' : 'صورة الكينج',
                onTap: () => _pickMockMedia('image'),
              ),
              _buildAttachmentItem(
                icon: Icons.movie_creation_rounded,
                color: Colors.pink,
                label: widget.isEnglish ? 'Video' : 'فيديو كليب',
                onTap: () => _pickMockMedia('video'),
              ),
              _buildAttachmentItem(
                icon: Icons.music_note_rounded,
                color: Colors.orange,
                label: widget.isEnglish ? 'Music' : 'موسيقى',
                onTap: () => _pickMockMedia('music'),
              ),
              _buildAttachmentItem(
                icon: Icons.mic_none_rounded,
                color: Colors.blue,
                label: widget.isEnglish ? 'Audio' : 'ملف صوتي',
                onTap: () => _pickMockMedia('audio'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAttachmentItem({
    required IconData icon,
    required Color color,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: 0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Icon(icon, color: Colors.white),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: GoogleFonts.cairo(color: AppColors.plaster, fontSize: 11),
          ),
        ],
      ),
    );
  }

  // Pick a pre-loaded/mock resource for sending media messages
  void _pickMockMedia(String type) {
    if (type == 'image') {
      // Rotate through local Mounir photos for a realistic demo
      final photos = [
        'assets/images/pic/منير_1.jpg',
        'assets/images/pic/منير_2.jpg',
        'assets/images/pic/محمد_منير.jpg',
        'assets/images/pic/download (1).jpg',
        'assets/images/pic/download (2).jpg',
      ];
      final randomPhoto = photos[DateTime.now().millisecond % photos.length];
      _sendMessage(
        randomPhoto,
        type: 'image',
        fileName: widget.isEnglish ? 'The King Photo' : 'صورة الكينج',
      );
    } else if (type == 'video') {
      _sendMessage(
        'assets/images/onboarding_king.jpeg',
        type: 'video',
        duration: '03:12',
        fileName:
            widget.isEnglish
                ? 'Live performance of Shababek'
                : 'عرض حي لأغنية شبابيك',
      );
    } else if (type == 'music') {
      _sendMessage(
        'audio/Shababek.mp3',
        type: 'music',
        duration: '04:15',
        fileName:
            widget.isEnglish
                ? 'Shababek (Original)'
                : 'شبابيك (النسخة الأصلية)',
      );
    } else if (type == 'audio') {
      _sendMessage(
        'audio/Shababek.mp3',
        type: 'audio',
        duration: '00:20',
        fileName: widget.isEnglish ? 'Audio clip' : 'مقطع صوتي',
      );
    }
  }

  Widget _buildInputBar() {
    final hasText = _textController.text.isNotEmpty;

    return Container(
      color: const Color(0xff221107),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Row(
        children: [
          // Emoji Button
          IconButton(
            icon: Icon(
              _showEmoji
                  ? Icons.keyboard_rounded
                  : Icons.emoji_emotions_outlined,
              color: AppColors.gold,
            ),
            onPressed: () {
              setState(() {
                _showEmoji = !_showEmoji;
                _showAttachments = false;
              });
            },
          ),

          // Attachment Button
          IconButton(
            icon: Icon(
              _showAttachments
                  ? Icons.close_rounded
                  : Icons.attach_file_rounded,
              color: AppColors.gold,
            ),
            onPressed: _showMediaChooser,
          ),

          // Input Text Box or Voice Note Recording UI
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xff3a2010),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: AppColors.gold.withValues(alpha: 0.3),
                ),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child:
                  _isRecording
                      ? Row(
                        children: [
                          const Icon(
                            Icons.fiber_manual_record,
                            color: Colors.red,
                            size: 16,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            _formatDuration(_recordingSeconds),
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Spacer(),
                          TextButton(
                            onPressed: () {
                              _recordingTimer?.cancel();
                              setState(() {
                                _isRecording = false;
                              });
                            },
                            child: Text(
                              widget.isEnglish ? "Cancel" : "إلغاء",
                              style: const TextStyle(color: AppColors.gold),
                            ),
                          ),
                        ],
                      )
                      : TextField(
                        controller: _textController,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                        ),
                        onChanged: (val) {
                          setState(() {});
                        },
                        decoration: InputDecoration(
                          border: InputBorder.none,
                          hintText:
                              widget.isEnglish
                                  ? "Message The King..."
                                  : "اكتب رسالة للكينج...",
                          hintStyle: TextStyle(
                            color: AppColors.plasterDeep.withValues(alpha: 0.6),
                            fontSize: 12,
                          ),
                        ),
                      ),
            ),
          ),

          const SizedBox(width: 8),

          // Send / Mic Button
          GestureDetector(
            onLongPress: !hasText ? _toggleRecording : null,
            onTap: () {
              if (hasText) {
                _sendMessage(_textController.text);
              } else {
                _toggleRecording();
              }
            },
            child: Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(
                color: AppColors.gold,
                shape: BoxShape.circle,
              ),
              child: Icon(
                hasText ? Icons.send : (_isRecording ? Icons.stop : Icons.mic),
                color: AppColors.night,
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmojiPicker() {
    return Container(
      height: 200,
      color: const Color(0xff221107),
      child: GridView.builder(
        padding: const EdgeInsets.all(8),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 7,
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
        ),
        itemCount: _emojis.length,
        itemBuilder: (context, index) {
          final emoji = _emojis[index];
          return GestureDetector(
            onTap: () {
              setState(() {
                _textController.text += emoji;
              });
            },
            child: Center(
              child: Text(emoji, style: const TextStyle(fontSize: 24)),
            ),
          );
        },
      ),
    );
  }
}

// Bouncing dots widget for typing indicator
class _BouncingDots extends StatefulWidget {
  @override
  State<_BouncingDots> createState() => _BouncingDotsState();
}

class _BouncingDotsState extends State<_BouncingDots>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(3, (index) {
        return AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            final double offset = sin(
              (_controller.value * 2 * pi) + (index * 0.8),
            );
            return Container(
              width: 5,
              height: 5,
              margin: const EdgeInsets.symmetric(horizontal: 1.5),
              transform: Matrix4.translationValues(0.0, offset * 4, 0.0),
              decoration: const BoxDecoration(
                color: AppColors.gold,
                shape: BoxShape.circle,
              ),
            );
          },
        );
      }),
    );
  }
}

// Voice waveform painter during voice message playback
class _VoiceWaveform extends StatelessWidget {
  final bool isPlaying;

  const _VoiceWaveform({required this.isPlaying});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 30,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: List.generate(15, (index) {
          final randomHeight = Random(index).nextDouble() * 20 + 4;
          return AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            width: 2.5,
            height:
                isPlaying
                    ? (randomHeight +
                            (sin(DateTime.now().millisecond / 100 + index) * 6))
                        .clamp(2.0, 30.0)
                    : randomHeight,
            decoration: BoxDecoration(
              color: isPlaying ? AppColors.gold : Colors.white54,
              borderRadius: BorderRadius.circular(1),
            ),
          );
        }),
      ),
    );
  }
}

// Rotating vinyl disk widget for music bubbles
class _MusicVinylIcon extends StatefulWidget {
  final bool isPlaying;

  const _MusicVinylIcon({required this.isPlaying});

  @override
  State<_MusicVinylIcon> createState() => _MusicVinylIconState();
}

class _MusicVinylIconState extends State<_MusicVinylIcon>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );
    if (widget.isPlaying) {
      _controller.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant _MusicVinylIcon oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isPlaying) {
      _controller.repeat();
    } else {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RotationTransition(
      turns: _controller,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: Colors.black,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.gold, width: 2),
          boxShadow: [
            BoxShadow(
              color: AppColors.gold.withValues(alpha: 0.2),
              blurRadius: 4,
              spreadRadius: 1,
            ),
          ],
        ),
        child: const Center(
          child: Icon(Icons.album_rounded, color: AppColors.gold, size: 24),
        ),
      ),
    );
  }
}

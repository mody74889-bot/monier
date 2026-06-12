import 'package:flutter/material.dart';

/// خدمة إدارة حركات النوافذ ثلاثية الأبعاد
/// 3D Window Animation Service
class Window3DService {
  late AnimationController _controller;
  late Animation<double> _animation;

  AnimationController get controller => _controller;
  Animation<double> get animation => _animation;

  /// تهيئة الخدمة
  /// Initialize the animation service
  void initialize(TickerProvider vsync) {
    _controller = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: vsync,
    );

    // منحنى حركة ناعم Premium
    // Premium smooth curve animation
    _animation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOutCubic),
    );
  }

  /// فتح النافذة
  /// Open window
  Future<void> open() async {
    if (!_controller.isAnimating) {
      await _controller.forward();
    }
  }

  /// إغلاق النافذة
  /// Close window
  Future<void> close() async {
    if (!_controller.isAnimating) {
      await _controller.reverse();
    }
  }

  /// التحقق من حالة النافذة
  /// Get current window state
  String getState() {
    if (_controller.value == 0.0) {
      return 'closed';
    } else if (_controller.value == 1.0) {
      return 'open';
    } else if (_controller.status == AnimationStatus.forward) {
      return 'opening';
    } else {
      return 'closing';
    }
  }

  /// التخلص من الموارد
  /// Dispose resources
  void dispose() {
    _controller.dispose();
  }
}

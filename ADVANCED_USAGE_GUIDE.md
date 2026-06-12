# دليل استخدام نظام النوافذ ثلاثية الأبعاد
# 3D Windows System Usage Guide

## 🚀 البدء السريع | Quick Start

### تثبيت المكتبات المطلوبة
```bash
flutter pub get
```

### الاستخدام الأساسي
```dart
import 'package:monir/src/screens/home_facade_screen.dart';

// الدخول إلى الشاشة
Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) => const HomeFacadeScreen(),
  ),
);
```

---

## 🎯 الاستخدام المتقدم | Advanced Usage

### 1. تخصيص الحركات

```dart
Window3D(
  imagePath: 'assets/images/left.png',
  direction: WindowDirection.left,
  position: const Offset(50, 150),
  size: const Size(300, 400),
  animationSettings: const AnimationSettings(
    durationMs: 1000,        // مدة الحركة
    curveName: 'easeInOutQuint',
    rotationAngle: 1.5708,    // PI/2 (90 درجة)
    depthLevel: 0.7,          // عمق الظل
    shadowIntensity: 0.8,     // شدة الظلال
  ),
)
```

### 2. حالات الحركة المعرفة

```dart
// إعدادات سريعة (500ms)
animationSettings: AnimationSettings.fast

// إعدادات موصى بها (800ms) - الافتراضية
animationSettings: AnimationSettings.premium

// إعدادات سلسة (1200ms)
animationSettings: AnimationSettings.smooth
```

### 3. الاستماع لتغييرات الحالة

```dart
Window3D(
  // ... other parameters
  onStateChanged: () {
    print('حالة النافذة تغيرت');
    // قم بأي إجراء إضافي هنا
  },
)
```

---

## 🎵 إدارة الأصوات | Audio Management

### تشغيل صوت مباشر

```dart
import 'package:monir/src/services/audio_service.dart';

final audioService = AudioService();

// تشغيل صوت الفتح
await audioService.playWindowOpen();

// تشغيل صوت الإغلاق
await audioService.playWindowClose();

// إيقاف التشغيل
await audioService.stop();
```

### إضافة ملفات صوتية مخصصة

1. ضع الملفات الصوتية في `assets/audio/`
2. حدّث `pubspec.yaml`:

```yaml
flutter:
  assets:
    - assets/audio/wood_open.mp3
    - assets/audio/wood_close.mp3
```

---

## 🏗️ البنية المعمارية | Architecture

### Separation of Concerns

```
┌─ Services Layer
│  ├─ Window3DService    → منطق الحركات
│  └─ AudioService       → تشغيل الأصوات
├─ Widgets Layer
│  └─ Window3D           → widget النافذة
├─ Screens Layer
│  └─ HomeFacadeScreen   → تجميع العناصر
└─ Models Layer
   └─ window_models      → أنواع البيانات
```

---

## 🔧 التخصيص المتقدم | Advanced Customization

### إنشاء نافذة مخصصة

```dart
class CustomWindow3D extends Window3D {
  const CustomWindow3D({
    required super.imagePath,
    required super.direction,
    required super.position,
    required super.size,
    super.animationSettings = const AnimationSettings(
      durationMs: 1000,
      shadowIntensity: 0.9,
    ),
  });

  @override
  State<CustomWindow3D> createState() => _CustomWindow3DState();
}

class _CustomWindow3DState extends _Window3DState {
  @override
  Future<void> _toggleWindow() async {
    // إضافة منطق مخصص
    print('فتح نافذة مخصصة');
    await super._toggleWindow();
  }
}
```

### تطبيق تأثيرات إضافية

```dart
class EnhancedHomeFacadeScreen extends StatefulWidget {
  @override
  State<EnhancedHomeFacadeScreen> createState() => 
      _EnhancedHomeFacadeScreenState();
}

class _EnhancedHomeFacadeScreenState extends State<EnhancedHomeFacadeScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _cameraController;

  @override
  void initState() {
    super.initState();
    _cameraController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Transform(
        alignment: Alignment.center,
        transform: Matrix4.identity()
          ..setEntry(3, 2, 0.001)
          ..rotateX(0.02 * _cameraController.value),
        child: const HomeFacadeScreen(),
      ),
    );
  }

  @override
  void dispose() {
    _cameraController.dispose();
    super.dispose();
  }
}
```

---

## 📊 الأداء | Performance

### معايير الأداء
- **FPS Target**: 60 FPS
- **Memory**: < 50MB إضافي
- **CPU**: < 10% استخدام
- **Animation Duration**: 800ms (قابل للتخصيص)

### تحسين الأداء

```dart
// استخدم const constructors
const Window3D(
  imagePath: 'assets/images/left.png',
  // ...
);

// استخدم const AnimationSettings
const AnimationSettings.premium
```

---

## 🎮 التفاعل | Interaction Flow

```
مستخدم يضغط على النافذة
       ↓
GestureDetector يكتشف الضغطة
       ↓
_toggleWindow() يتم استدعاؤه
       ↓
تشغيل صوت (playWindowOpen/Close)
       ↓
بدء الحركة (controller.forward/reverse)
       ↓
تحديث الـ UI كل frame
       ↓
إنهاء الحركة
```

---

## 🐛 استكشاف الأخطاء | Troubleshooting

### المشكلة: الحركة بطيئة جداً
**الحل:**
```dart
AnimationSettings(
  durationMs: 500,  // قلل المدة
)
```

### المشكلة: الظلال غير واضحة
**الحل:**
```dart
AnimationSettings(
  shadowIntensity: 1.0,  // زد الشدة
)
```

### المشكلة: لا يتم تشغيل الأصوات
**الحل:**
1. تأكد من وجود الملفات في `assets/audio/`
2. تحقق من `pubspec.yaml`
3. نفذ `flutter pub get`

### المشكلة: الحركة متقطعة
**الحل:**
- تجنب العمليات الثقيلة أثناء الحركة
- استخدم `const` constructors
- تجنب إعادة بناء Widgets غير ضرورية

---

## 📚 أمثلة إضافية | More Examples

### مثال 1: عدة نوافذ

```dart
// يمكن إضافة أكثر من نافذتين
Window3D(
  imagePath: 'assets/images/center.png',
  direction: WindowDirection.left,
  position: const Offset(200, 300),
  size: const Size(300, 400),
),
```

### مثال 2: تحميل النوافذ بشكل ديناميكي

```dart
List<WindowConfig> windows = [
  WindowConfig(
    imagePath: 'assets/images/left.png',
    direction: WindowDirection.left,
  ),
  WindowConfig(
    imagePath: 'assets/images/right.png',
    direction: WindowDirection.right,
  ),
];

Stack(
  children: windows.map((config) => Window3D(
    imagePath: config.imagePath,
    direction: config.direction,
    // ...
  )).toList(),
)
```

### مثال 3: تأثيرات تفاعلية

```dart
int openCount = 0;

Window3D(
  onStateChanged: () {
    if (windowState.isOpen) {
      openCount++;
      print('تم فتح النافذة $openCount مرة');
    }
  },
)
```

---

## ✨ نصائح ذهبية | Pro Tips

1. **استخدم const**: اجعل جميع الـ constructors `const` للأداء الأفضل

2. **راقب الحالات**: استخدم `onStateChanged` لتتبع تغييرات النوافذ

3. **خصص الأصوات**: أضف أصوات مخصصة تتناسب مع تطبيقك

4. **اختبر الأداء**: استخدم DevTools لمراقبة الأداء

5. **وثق التغييرات**: احتفظ بسجل للتعديلات التي تجريها

---

## 🔗 الموارد | Resources

- [Flutter Documentation](https://flutter.dev/docs)
- [AnimationController](https://api.flutter.dev/flutter/animation/AnimationController-class.html)
- [Transform & Matrix4](https://api.flutter.dev/flutter/widgets/Transform-class.html)
- [Audio Players Package](https://pub.dev/packages/audioplayers)

---

## 📞 الدعم | Support

للمساعدة والاستفسارات:
- راجع الملفات الموثقة في المشروع
- تحقق من أمثلة الاستخدام
- راجع السجلات (Logs) للأخطاء التفصيلية

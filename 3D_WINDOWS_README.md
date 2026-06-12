# 3D Windows System - نظام النوافذ ثلاثية الأبعاد

## 📋 نظرة عامة | Overview

نظام نوافذ ثلاثية الأبعاد احترافي مع حركات واقعية وتأثيرات بصرية متقدمة.

Professional 3D window system with realistic animations and advanced visual effects.

---

## 🎯 المميزات | Features

✅ **نوافذ 3D واقعية** - Realistic 3D windows with Matrix4 transformations
✅ **حركات سلسة 60fps** - Smooth 60fps animations with premium easing curves
✅ **ظلال ديناميكية** - Dynamic shadows and depth effects
✅ **تأثيرات إضاءة** - Dynamic lighting gradients during rotation
✅ **نوافذ مستقلة** - Independent windows with separate controllers
✅ **صوت محيطي** - Ambient wood sounds for open/close actions
✅ **تصميم احترافي** - RPG-quality professional design
✅ **لا Popups** - No dialogs or popups - pure 3D transformation

---

## 📁 هيكل المشروع | Project Structure

```
lib/src/
├── services/
│   ├── audio_service.dart              # خدمة الصوت
│   ├── window_3d_service.dart          # خدمة الحركات
│   └── index.dart
├── widgets/
│   ├── window_3d.dart                  # widget النافذة ثلاثية الأبعاد
│   └── index.dart
├── screens/
│   ├── home_facade_screen.dart         # شاشة الواجهة الأمامية
│   └── index.dart
```

---

## 🏗️ Clean Architecture

### Layers:

1. **Services Layer** - Business logic and animations
   - `Window3DService` - Animation controller and state management
   - `AudioService` - Sound effects management

2. **Widgets Layer** - UI components
   - `Window3D` - Reusable 3D window widget

3. **Screens Layer** - Page composition
   - `HomeFacadeScreen` - Main facade with two windows

---

## 🎬 الحركة | Animation Details

### Rotation Transform
```dart
Matrix4.identity()
  ..setEntry(3, 2, 0.001)        // Perspective
  ..rotateY(rotationAngle)         // Y-axis rotation
  ..translate(0, -dy, 0)           // Subtle vertical movement
```

### Animation Values
- **Duration**: 800ms
- **Curve**: `Curves.easeInOutCubic` (Premium smooth motion)
- **Rotation**: ±PI/2 radians (90 degrees)
- **Direction**: 
  - Left window: Rotates outward to the left
  - Right window: Rotates outward to the right

### Visual Effects
- Depth shadows (increasing opacity during rotation)
- Dynamic gradient lighting during animation
- Smooth interpolation between states

---

## 🔧 الاستخدام | Usage

### في الشاشة الرئيسية | In Home Screen:

```dart
Window3D(
  imagePath: 'assets/images/left.png',
  direction: WindowDirection.left,
  position: Offset(x, y),
  size: Size(width, height),
  onStateChanged: () {
    setState(() {});
  },
)
```

### المعاملات | Parameters:
- `imagePath`: صورة النافذة
- `direction`: اتجاه الفتح (يسار/يمين)
- `position`: موضع النافذة على الشاشة
- `size`: حجم النافذة
- `onStateChanged`: callback عند تغيير الحالة

---

## 🎵 الأصوات | Audio

### ملفات الأصوات المطلوبة | Required Audio Files:
```
assets/audio/
├── wood_open.mp3   (اختياري - Optional fallback: nubian_ambience.wav)
└── wood_close.mp3  (اختياري - Optional fallback: nubian_ambience.wav)
```

### التشغيل | Playback:
- **عند الفتح**: `AudioService().playWindowOpen()`
- **عند الإغلاق**: `AudioService().playWindowClose()`

---

## 💻 الأداء | Performance

- **Target FPS**: 60fps
- **Animation Duration**: 800ms
- **Memory**: Optimized with proper disposal
- **Rendering**: Using Transform layers for efficient GPU acceleration

---

## 🎮 التفاعل | Interaction

### الإجراء | Action:
1. اضغط على النافذة → **الحركة الأولى**: الفتح (Opening)
2. اضغط مرة أخرى → **الحركة الثانية**: الإغلاق (Closing)

### الحالات | States:
```
WindowState {
  closed,    // مغلقة تماماً
  opening,   // في حالة الفتح
  open,      // مفتوحة تماماً
  closing    // في حالة الإغلاق
}
```

---

## 📱 التوافق | Compatibility

- **Platform**: Mobile (Flutter)
- **Screen sizes**: Responsive to all screen sizes
- **Direction**: RTL support built-in

---

## 🚀 التحسينات المستقبلية | Future Enhancements

- [ ] إضافة particle effects عند الفتح/الإغلاق
- [ ] دعم استشعار الاهتزاز (Haptic feedback)
- [ ] تأثيرات صوتية أكثر واقعية
- [ ] دعم متعدد النوافذ (More than 2 windows)
- [ ] Camera perspective adjustments based on device tilt

---

## 📝 ملاحظات المطور | Developer Notes

### تخصيص الحركة | Customizing Animation:

**تغيير سرعة الحركة:**
```dart
// في window_3d_service.dart
duration: const Duration(milliseconds: 800), // غير الرقم
```

**تغيير منحنى الحركة:**
```dart
// في window_3d_service.dart
curve: Curves.easeInOutQuint, // أو أي منحنى آخر
```

**تغيير زاوية الدوران:**
```dart
// في window_3d.dart
final rotationAngle = widget.direction == WindowDirection.left
    ? -animationValue * 1.5708  // -PI/2
    : animationValue * 1.5708;   // PI/2
```

---

## ✅ المتطلبات المكتملة | Requirements Met

✓ خلفية كاملة من home_facade_background.png
✓ ضلفات نوافذ حقيقية (left.png و right.png)
✓ فتح وإغلاق 3D فعلي (ليس popup)
✓ استخدام AnimationController و Transform و Matrix4.rotationY
✓ حركة واقعية مثل الأبواب الخشبية
✓ ظلال وعمق أثناء الفتح
✓ لا popup أو dialog
✓ كل نافذة مستقلة مع GestureDetector خاص
✓ استخدام Stack فوق الخلفية
✓ Mobile-only تطبيق
✓ أداء سلس 60fps
✓ Clean Architecture
✓ صوت فتح وإغلاق خشبي
✓ تصميم احترافي مثل RPG

---

## 🔗 الملفات الرئيسية | Key Files

- [window_3d.dart](../../widgets/window_3d.dart) - الـ Widget الرئيسي
- [window_3d_service.dart](../../services/window_3d_service.dart) - منطق الحركات
- [audio_service.dart](../../services/audio_service.dart) - إدارة الأصوات
- [home_facade_screen.dart](../../screens/home_facade_screen.dart) - الشاشة الرئيسية

// 📝 دليل تفعيل نظام النوافذ 3D
// 3D Windows System Activation Guide

// ✅ الطريقة 1: من HomeScreen مباشرة
// Add this button to your HomeScreen:

/*
ElevatedButton.icon(
  onPressed: () {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const HomeFacadeScreen(),
      ),
    );
  },
  icon: const Icon(Icons.door_front_door),
  label: const Text('فتح الشبابيك 3D'),
)
*/

// ✅ الطريقة 2: إضافة في AppBar
// Add to your HomeScreen AppBar:

/*
AppBar(
  actions: [
    IconButton(
      icon: const Icon(Icons.window),
      onPressed: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => const HomeFacadeScreen(),
          ),
        );
      },
      tooltip: 'النوافذ ثلاثية الأبعاد',
    ),
  ],
)
*/

// ✅ الطريقة 3: استخدام Named Routes
// في app.dart:

/*
MaterialApp(
  routes: {
    '/': (context) => const OnboardingScreen(),
    '/home': (context) => const HomeScreen(),
    '/facade': (context) => const HomeFacadeScreen(),
  },
)

// ثم استخدم:
Navigator.of(context).pushNamed('/facade');
*/

// 🎯 الاستخدام الكامل:
import 'package:flutter/material.dart';
import 'package:monir/src/screens/home_facade_screen.dart';

void exampleNavigation(BuildContext context) {
  // الطريقة الأساسية
  Navigator.of(context).push(
    MaterialPageRoute(
      builder: (context) => const HomeFacadeScreen(),
    ),
  );
}

// 🚀 الآن:
// 1. اضغط على أي نافذة
// 2. يجب أن ترى حركة 3D سلسة
// 3. الصوت يتشغل (إن وُجد)
// 4. اضغط مرة أخرى لإغلاق النافذة

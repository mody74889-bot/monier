# 🏛️ مشروع الكينج - دليل شامل للبناء والتثبيت

## 📋 المكونات الرئيسية

1. **FastAPI Backend** - خادم API الرئيسي
2. **PostgreSQL Database** - قاعدة البيانات
3. **Admin Panel** - لوحة الإدارة
4. **Flutter App** - التطبيق الأمامي

---

## 🚀 خطوات التثبيت

### 1️⃣ إعداد قاعدة البيانات PostgreSQL

#### على Windows (باستخدام WSL2 أو PostgreSQL مباشرة):

```bash
# إذا كنت تستخدم PostgreSQL مباشرة:
# افتح SQL Shell وقم بتشغيل:

CREATE DATABASE monir_db;

-- إنشاء مستخدم جديد (اختياري):
CREATE USER monir_user WITH PASSWORD 'your_password';
ALTER ROLE monir_user SET client_encoding TO 'utf8';
ALTER ROLE monir_user SET default_transaction_isolation TO 'read committed';
ALTER ROLE monir_user SET default_transaction_deferrable TO on;
GRANT ALL PRIVILEGES ON DATABASE monir_db TO monir_user;
```

### 2️⃣ تثبيت وتشغيل Backend (FastAPI)

```bash
# 1. انتقل إلى مجلد Backend
cd backend

# 2. أنشئ virtual environment
python -m venv venv

# 3. تفعيل البيئة الافتراضية
# على Windows:
venv\Scripts\activate
# على macOS/Linux:
source venv/bin/activate

# 4. تثبيت المكتبات
pip install -r requirements.txt

# 5. أنشئ ملف .env
copy .env.example .env

# 6. حدّث بيانات الاتصال في .env:
DATABASE_URL=postgresql://postgres:password@localhost:5432/monir_db

# 7. شغّل السيرفر
python main.py
```

✅ الخادم سيكون متاح على: `http://localhost:8000`
📚 API Documentation: `http://localhost:8000/docs`

### 3️⃣ تثبيت وتشغيل Admin Panel (Flask)

```bash
# 1. انتقل إلى مجلد Admin Panel
cd admin_panel

# 2. أنشئ virtual environment
python -m venv venv

# 3. تفعيل البيئة الافتراضية
# على Windows:
venv\Scripts\activate
# على macOS/Linux:
source venv/bin/activate

# 4. تثبيت المكتبات
pip install -r requirements.txt

# 5. أنشئ ملف .env
copy .env.example .env

# 6. شغّل لوحة الإدارة
python config.py
```

✅ لوحة الإدارة ستكون متاحة على: `http://localhost:5000`

---

## 📊 البيانات والأقسام

### الأقسام الستة:

1. **🎵 الألبومات** - الألبومات الموسيقية
2. **📷 الصور** - المعارض الفوتوغرافية
3. **🎙️ اللقاءات** - المقابلات والحوارات
4. **📖 السيرة الذاتية** - معلومات عن الفنان
5. **🎶 الأغاني المنفردة** - الأغاني الفردية
6. **🎬 الكليبات** - مقاطع الفيديو

### دعم أنواع الملفات:

- ✅ روابط YouTube مباشرة
- ✅ ملفات محلية (مرفوعة)
- ✅ روابط خارجية من VPS
- ✅ صور بصيغ متعددة (PNG, JPG, GIF)
- ✅ ملفات صوتية (MP3)
- ✅ مقاطع فيديو (MP4, WebM)

---

## 🎯 استخدام Admin Panel

### إضافة محتوى:

1. **افتح `http://localhost:5000`**
2. **اختر القسم من القائمة الجانبية**
3. **انقر على "إضافة" (Add)**
4. **ملء البيانات:**
   - الاسم/العنوان
   - الوصف
   - الرابط أو الملف
   - التاريخ (اختياري)
5. **احفظ البيانات**

### أمثلة للروابط:

```
# رابط YouTube:
https://www.youtube.com/embed/dQw4w9WgXcQ

# رابط محلي من VPS:
http://your-vps-domain.com/uploads/song.mp3

# رابط صورة:
https://example.com/image.jpg
```

---

## 📱 ربط Flutter App بـ Backend

### تحديث ملف `pubspec.yaml`:

```yaml
dependencies:
  http: ^1.1.0
  provider: ^6.0.0
```

### إنشاء Service للـ API:

```dart
// lib/src/services/api_service.dart

import 'package:http/http.dart' as http;
import 'dart:convert';

class ApiService {
  static const String baseUrl = 'http://your-vps-ip:8000/api';

  // الحصول على الألبومات
  static Future<List<dynamic>> getAlbums() async {
    final response = await http.get(Uri.parse('$baseUrl/albums'));
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    throw Exception('Failed to load albums');
  }

  // الحصول على الصور
  static Future<List<dynamic>> getPhotos() async {
    final response = await http.get(Uri.parse('$baseUrl/photos'));
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    throw Exception('Failed to load photos');
  }

  // الحصول على اللقاءات
  static Future<List<dynamic>> getInterviews() async {
    final response = await http.get(Uri.parse('$baseUrl/interviews'));
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    throw Exception('Failed to load interviews');
  }

  // الحصول على الأغاني
  static Future<List<dynamic>> getSongs() async {
    final response = await http.get(Uri.parse('$baseUrl/songs'));
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    throw Exception('Failed to load songs');
  }

  // الحصول على الكليبات
  static Future<List<dynamic>> getClips() async {
    final response = await http.get(Uri.parse('$baseUrl/clips'));
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    throw Exception('Failed to load clips');
  }

  // الحصول على السيرة الذاتية
  static Future<List<dynamic>> getBiography() async {
    final response = await http.get(Uri.parse('$baseUrl/biography'));
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    throw Exception('Failed to load biography');
  }
}
```

---

## 🔧 Troubleshooting

### مشكلة: "Connection refused"
```bash
# تحقق من أن PostgreSQL قيد التشغيل:
# على Windows:
net start postgresql-x64-15

# على macOS:
brew services start postgresql

# على Linux:
sudo systemctl start postgresql
```

### مشكلة: "Database does not exist"
```bash
# أنشئ قاعدة البيانات مرة أخرى:
createdb monir_db
```

### مشكلة: CORS errors
```python
# في main.py، تأكد من أن CORS مفعل:
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)
```

---

## 📞 الدعم والمساعدة

- تأكد من تثبيت جميع المكتبات المطلوبة
- احفظ جميع البيانات بصيغة صحيحة
- استخدم الروابط الصحيحة للملفات
- تحقق من أن الخادم يعمل قبل استخدام التطبيق

---

## 🎉 كل شيء جاهز!

الآن لديك:
✅ Backend API قوي وموثوق
✅ لوحة إدارة سهلة الاستخدام
✅ قاعدة بيانات موثوقة
✅ تطبيق Flutter متصل بـ Backend

**استمتع باستخدام الكينج! 🏛️**

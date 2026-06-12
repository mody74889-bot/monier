# 🎵 الكينج - Backend API

Backend API كامل لتطبيق الكينج باستخدام FastAPI و PostgreSQL

## 📋 المتطلبات

- Python 3.8+
- PostgreSQL 12+
- pip أو conda

## 🚀 التثبيت والإعداد

### 1. تثبيت المتطلبات

```bash
pip install -r requirements.txt
```

### 2. إعداد قاعدة البيانات

#### خيار A: استخدام PostgreSQL (الخيار الموصى به)

```bash
# إنشاء قاعدة البيانات
createdb monir_db

# تحديث ملف .env
# DATABASE_URL=postgresql://postgres:password@localhost:5432/monir_db
```

#### خيار B: استخدام SQLite (للاختبار السريع)

```bash
# تحديث ملف .env
# DATABASE_URL=sqlite:///./monir.db
```

### 3. تشغيل الخادم

```bash
# مع hot reload
uvicorn main:app --reload

# أو
python main.py
```

الخادم سيكون متاحاً على: `http://localhost:8000`

## 📚 الأقسام الرئيسية (6 أقسام)

### 1. 🎼 الألبومات (Albums)
- `GET /api/albums` - الحصول على جميع الألبومات
- `POST /api/albums` - إنشاء ألبوم جديد
- `GET /api/albums/{album_id}` - الحصول على ألبوم محدد
- `PUT /api/albums/{album_id}` - تحديث ألبوم
- `DELETE /api/albums/{album_id}` - حذف ألبوم

### 2. 📷 الصور (Photos)
- `GET /api/photos` - الحصول على جميع الصور
- `POST /api/photos` - إضافة صورة جديدة
- `GET /api/photos/{photo_id}` - الحصول على صورة محددة
- `PUT /api/photos/{photo_id}` - تحديث صورة
- `DELETE /api/photos/{photo_id}` - حذف صورة

### 3. 🎙️ اللقاءات (Interviews)
- `GET /api/interviews` - الحصول على جميع اللقاءات
- `POST /api/interviews` - إنشاء لقاء جديد
- `GET /api/interviews/{interview_id}` - الحصول على لقاء محدد
- `PUT /api/interviews/{interview_id}` - تحديث لقاء
- `DELETE /api/interviews/{interview_id}` - حذف لقاء

### 4. 👤 السيرة الذاتية (Biography)
- `GET /api/biography` - الحصول على السيرة الذاتية كاملة
- `POST /api/biography` - إضافة جزء من السيرة
- `GET /api/biography/{bio_id}` - الحصول على جزء محدد
- `PUT /api/biography/{bio_id}` - تحديث جزء من السيرة
- `DELETE /api/biography/{bio_id}` - حذف جزء من السيرة

### 5. 🎵 الأغاني المنفردة (Songs)
- `GET /api/songs` - الحصول على جميع الأغاني
- `POST /api/songs` - إنشاء أغنية جديدة
- `GET /api/songs/{song_id}` - الحصول على أغنية محددة
- `PUT /api/songs/{song_id}` - تحديث أغنية
- `DELETE /api/songs/{song_id}` - حذف أغنية

### 6. 🎬 الكليبات (Clips)
- `GET /api/clips` - الحصول على جميع الكليبات
- `POST /api/clips` - إنشاء كليب جديد
- `GET /api/clips/{clip_id}` - الحصول على كليب محدد
- `PUT /api/clips/{clip_id}` - تحديث كليب
- `DELETE /api/clips/{clip_id}` - حذف كليب

## 📤 رفع الملفات

### رفع صور
```bash
POST /api/upload/image
Content-Type: multipart/form-data

# الأنواع المسموحة: .jpg, .jpeg, .png, .gif, .webp
# الحد الأقصى: 10MB
```

### رفع ملفات صوتية
```bash
POST /api/upload/audio
Content-Type: multipart/form-data

# الأنواع المسموحة: .mp3, .wav, .m4a, .aac, .flac
# الحد الأقصى: 100MB
```

### رفع فيديوهات
```bash
POST /api/upload/video
Content-Type: multipart/form-data

# الأنواع المسموحة: .mp4, .avi, .mov, .mkv, .webm
# الحد الأقصى: 500MB
```

## 🧪 الاختبارات

### تشغيل جميع الاختبارات
```bash
pytest tests/ -v
```

### تشغيل اختبارات محددة
```bash
# اختبارات الألبومات
pytest tests/test_albums.py -v

# اختبارات e2e
pytest tests/test_e2e.py -v

# اختبارات الصحة
pytest tests/test_health.py -v
```

### تشغيل الاختبارات مع تقرير التغطية
```bash
pytest tests/ --cov=app --cov-report=html
```

## 🌱 إنشاء بيانات اختبار

```bash
python seed_data.py
```

هذا سينشئ:
- 6 أقسام
- 3 ألبومات
- 3 صور
- 2 لقاء
- 3 أجزاء من السيرة
- 3 أغاني
- 3 كليبات

## 📖 التوثيق التفاعلية

بعد تشغيل الخادم، يمكنك الوصول إلى:

- **Swagger UI**: http://localhost:8000/docs
- **ReDoc**: http://localhost:8000/redoc

## 🏗️ هيكل المشروع

```
backend/
├── app/
│   ├── __init__.py
│   ├── models/          # نماذج قاعدة البيانات
│   │   ├── section.py
│   │   └── __init__.py
│   ├── schemas/         # Pydantic schemas
│   │   ├── content.py
│   │   └── __init__.py
│   ├── api/             # API routes
│   │   ├── content.py   # محتوى CRUD
│   │   ├── uploads.py   # رفع الملفات
│   │   └── __init__.py
│   └── database/        # إعدادات قاعدة البيانات
│       ├── config.py
│       └── __init__.py
├── tests/               # الاختبارات
│   ├── conftest.py
│   ├── test_e2e.py     # اختبارات end-to-end
│   ├── test_albums.py
│   ├── test_photos.py
│   └── ...
├── main.py              # نقطة دخول التطبيق
├── .env                 # متغيرات البيئة
├── requirements.txt     # المتطلبات
├── seed_data.py        # سكريبت إنشاء البيانات
└── README.md
```

## 🔐 الأمان

- CORS مفعل لجميع النطاقات (يجب تغييره في الإنتاج)
- استخدم متغيرات البيئة للبيانات الحساسة
- غيّر `SECRET_KEY` في الإنتاج

## 📝 أمثلة الطلبات

### إنشاء ألبوم
```bash
curl -X POST "http://localhost:8000/api/albums" \
  -H "Content-Type: application/json" \
  -d '{
    "title": "ألبومي الجديد",
    "artist": "الكينج",
    "release_date": "2024-01-15",
    "description": "وصف الألبوم"
  }'
```

### الحصول على الأغاني
```bash
curl -X GET "http://localhost:8000/api/songs"
```

### تحديث أغنية
```bash
curl -X PUT "http://localhost:8000/api/songs/1" \
  -H "Content-Type: application/json" \
  -d '{
    "title": "أغنية محدثة",
    "artist": "الكينج المحترف"
  }'
```

### رفع صورة
```bash
curl -X POST "http://localhost:8000/api/upload/image" \
  -F "file=@photo.jpg"
```

## 🐛 استكشاف الأخطاء

### خطأ: "could not translate host name"
تأكد من أن PostgreSQL يعمل وأن DATABASE_URL صحيح

### خطأ: "relation ... does not exist"
قد تحتاج لحذف قاعدة البيانات وإنشاء جديدة:
```bash
dropdb monir_db
createdb monir_db
```

## 📞 الدعم

للحصول على المزيد من المعلومات:
- اطلع على `/docs` للتوثيق التفاعلية
- تحقق من `tests/` للأمثلة

## 📄 الترخيص

جميع الحقوق محفوظة © 2024

لوحة الإدارة ستكون متاحة على: `http://localhost:5000`

### API Endpoints

#### الألبومات
- `GET /api/albums` - الحصول على جميع الألبومات
- `GET /api/albums/{id}` - الحصول على ألبوم محدد

#### الصور
- `GET /api/photos` - الحصول على جميع الصور
- `GET /api/photos/{id}` - الحصول على صورة محددة

#### اللقاءات
- `GET /api/interviews` - الحصول على جميع اللقاءات
- `GET /api/interviews/{id}` - الحصول على لقاء محدد

#### السيرة الذاتية
- `GET /api/biography` - الحصول على السيرة الذاتية
- `GET /api/biography/{id}` - الحصول على جزء محدد

#### الأغاني
- `GET /api/songs` - الحصول على جميع الأغاني
- `GET /api/songs/{id}` - الحصول على أغنية محددة

#### الكليبات
- `GET /api/clips` - الحصول على جميع الكليبات
- `GET /api/clips/{id}` - الحصول على كليب محدد

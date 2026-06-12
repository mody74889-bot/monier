# 📋 API Reference - الكينج Backend

## Base URL
```
http://localhost:8000
```

## Authentication
حالياً بدون مصادقة (يمكن إضافتها لاحقاً)

---

## 🎼 الألبومات (Albums)

### الحصول على جميع الألبومات
```http
GET /api/albums?skip=0&limit=10
```

**Response:**
```json
[
  {
    "id": 1,
    "title": "ألبومي الأول",
    "artist": "الكينج",
    "release_date": "2024-01-15",
    "cover_image": "https://example.com/album.jpg",
    "description": "وصف الألبوم"
  }
]
```

### الحصول على ألبوم محدد
```http
GET /api/albums/{album_id}
```

### إنشاء ألبوم
```http
POST /api/albums
Content-Type: application/json

{
  "title": "ألبوم جديد",
  "artist": "الكينج",
  "release_date": "2024-01-20",
  "cover_image": "URL أو مسار",
  "description": "الوصف"
}
```

### تحديث ألبوم
```http
PUT /api/albums/{album_id}
Content-Type: application/json

{
  "title": "ألبوم محدث",
  "artist": "الكينج المحترف"
}
```

### حذف ألبوم
```http
DELETE /api/albums/{album_id}
```

---

## 📷 الصور (Photos)

### الحصول على جميع الصور
```http
GET /api/photos?skip=0&limit=10
```

### إضافة صورة
```http
POST /api/photos
Content-Type: application/json

{
  "title": "صورة جميلة",
  "image_url": "https://example.com/photo.jpg",
  "date_taken": "2024-01-15",
  "description": "وصف الصورة"
}
```

### تحديث صورة
```http
PUT /api/photos/{photo_id}
```

### حذف صورة
```http
DELETE /api/photos/{photo_id}
```

---

## 🎙️ اللقاءات (Interviews)

### الحصول على جميع اللقاءات
```http
GET /api/interviews?skip=0&limit=10
```

### إنشاء لقاء
```http
POST /api/interviews
Content-Type: application/json

{
  "title": "لقاء حصري",
  "guest_name": "اسم الضيف",
  "date": "2024-01-20",
  "video_url": "https://youtube.com/watch?v=...",
  "transcript": "نص اللقاء",
  "duration": "1:30:00"
}
```

### تحديث لقاء
```http
PUT /api/interviews/{interview_id}
```

### حذف لقاء
```http
DELETE /api/interviews/{interview_id}
```

---

## 👤 السيرة الذاتية (Biography)

### الحصول على السيرة كاملة
```http
GET /api/biography?skip=0&limit=10
```

### إضافة جزء من السيرة
```http
POST /api/biography
Content-Type: application/json

{
  "title": "البداية",
  "content": "محتوى السيرة...",
  "image_url": "https://example.com/bio.jpg",
  "order": 1
}
```

### تحديث جزء من السيرة
```http
PUT /api/biography/{bio_id}
```

### حذف جزء من السيرة
```http
DELETE /api/biography/{bio_id}
```

---

## 🎵 الأغاني المنفردة (Songs)

### الحصول على جميع الأغاني
```http
GET /api/songs?skip=0&limit=10
```

### إنشاء أغنية
```http
POST /api/songs
Content-Type: application/json

{
  "title": "أغنية جديدة",
  "artist": "الكينج",
  "release_date": "2024-01-15",
  "audio_url": "https://example.com/song.mp3",
  "cover_image": "https://example.com/cover.jpg",
  "lyrics": "كلمات الأغنية...",
  "duration": "3:45"
}
```

### تحديث أغنية
```http
PUT /api/songs/{song_id}
```

### حذف أغنية
```http
DELETE /api/songs/{song_id}
```

---

## 🎬 الكليبات (Clips)

### الحصول على جميع الكليبات
```http
GET /api/clips?skip=0&limit=10
```

### إنشاء كليب
```http
POST /api/clips
Content-Type: application/json

{
  "title": "كليب موسيقي",
  "video_url": "https://youtube.com/watch?v=...",
  "thumbnail": "https://example.com/thumb.jpg",
  "description": "وصف الكليب",
  "duration": "4:30",
  "release_date": "2024-01-15"
}
```

### تحديث كليب
```http
PUT /api/clips/{clip_id}
```

### حذف كليب
```http
DELETE /api/clips/{clip_id}
```

---

## 📤 رفع الملفات (Upload)

### رفع صورة
```http
POST /api/upload/image
Content-Type: multipart/form-data

file: (binary file)
```

**Response:**
```json
{
  "filename": "uuid.jpg",
  "url": "/uploads/images/uuid.jpg",
  "size": 1024000,
  "type": "image"
}
```

### رفع ملف صوتي
```http
POST /api/upload/audio
Content-Type: multipart/form-data

file: (binary file)
```

### رفع فيديو
```http
POST /api/upload/video
Content-Type: multipart/form-data

file: (binary file)
```

---

## 🏥 فحص الصحة

### التحقق من حالة الخادم
```http
GET /health
```

**Response:**
```json
{
  "status": "healthy",
  "database": "connected"
}
```

---

## ❌ رموز الخطأ

| Code | Description |
|------|-------------|
| 200 | نجح الطلب |
| 201 | تم الإنشاء بنجاح |
| 400 | طلب غير صحيح |
| 404 | المورد غير موجود |
| 500 | خطأ في الخادم |

---

## 🔄 مثال على سير عمل كامل

### 1. إنشاء ألبوم
```bash
curl -X POST http://localhost:8000/api/albums \
  -H "Content-Type: application/json" \
  -d '{"title":"ألبومي","artist":"الكينج"}'
```

### 2. إضافة أغاني للألبوم
```bash
curl -X POST http://localhost:8000/api/songs \
  -H "Content-Type: application/json" \
  -d '{"title":"أغنية1","artist":"الكينج","audio_url":"URL"}'
```

### 3. رفع صور
```bash
curl -X POST http://localhost:8000/api/upload/image \
  -F "file=@photo.jpg"
```

### 4. إنشاء لقاء
```bash
curl -X POST http://localhost:8000/api/interviews \
  -H "Content-Type: application/json" \
  -d '{"title":"لقاء","guest_name":"ضيف","video_url":"URL"}'
```

---

## 📚 مزيد من المعلومات

للحصول على توثيق تفاعلية:
- **Swagger UI**: http://localhost:8000/docs
- **ReDoc**: http://localhost:8000/redoc

---

**آخر تحديث: 2024**

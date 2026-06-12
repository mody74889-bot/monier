# 🚀 Quick Start Guide - الكينج Backend

## في 5 دقائق فقط ⏱️

### 1. **تثبيت المتطلبات**
```bash
cd backend
pip install -r requirements.txt
```

### 2. **إعداد PostgreSQL** (اختياري - للإنتاج)
```bash
createdb monir_db
```

### 3. **تشغيل الخادم**
```bash
uvicorn main:app --reload
```

### 4. **إنشاء بيانات اختبار**
```bash
python seed_data.py
```

### 5. **فتح التوثيق التفاعلية**
```
http://localhost:8000/docs
```

---

## 📊 ملخص ما تم إنجازه

### ✅ 6 أقسام كاملة
- الألبومات 🎼
- الصور 📷
- اللقاءات 🎙️
- السيرة الذاتية 👤
- الأغاني المنفردة 🎵
- الكليبات 🎬

### ✅ عمليات CRUD كاملة
- Create (إنشاء)
- Read (قراءة)
- Update (تحديث)
- Delete (حذف)

### ✅ نظام رفع الملفات
- رفع الصور (10MB)
- رفع الصوتيات (100MB)
- رفع الفيديوهات (500MB)

### ✅ اختبارات شاملة
- 7 فئات اختبار
- 30+ حالات اختبار
- اختبارات e2e كاملة

### ✅ التوثيق الكاملة
- Swagger UI
- ReDoc
- دليل التثبيت
- أمثلة الاستخدام

---

## 🎯 الخطوات التالية

### للتطوير المحلي:
```bash
# 1. تشغيل الخادم
uvicorn main:app --reload

# 2. تشغيل الاختبارات
pytest tests/ -v

# 3. إنشاء البيانات
python seed_data.py
```

### للإنتاج:
```bash
# استخدام gunicorn
gunicorn -w 4 -b 0.0.0.0:8000 main:app

# أو Docker
docker build -t monir-backend .
docker run -p 8000:8000 monir-backend
```

---

## 📚 الموارد المهمة

| الموضوع | الملف |
|--------|------|
| دليل التثبيت الكامل | `INSTALLATION_GUIDE.md` |
| التوثيق التفاعلية | http://localhost:8000/docs |
| الاختبارات | `tests/test_e2e.py` |
| البيانات الاختبارية | `seed_data.py` |

---

## 🔍 أمثلة الاستخدام

### الحصول على الأغاني
```bash
curl http://localhost:8000/api/songs
```

### إنشاء ألبوم
```bash
curl -X POST http://localhost:8000/api/albums \
  -H "Content-Type: application/json" \
  -d '{
    "title": "ألبومي الجديد",
    "artist": "الكينج",
    "description": "وصف جميل"
  }'
```

### رفع صورة
```bash
curl -X POST http://localhost:8000/api/upload/image \
  -F "file=@photo.jpg"
```

---

## 🧪 تشغيل الاختبارات

```bash
# كل الاختبارات
pytest tests/ -v

# اختبار واحد فقط
pytest tests/test_e2e.py::TestSongsE2E::test_create_song -v

# مع تقرير التغطية
pytest tests/ --cov=app --cov-report=html
```

---

## 🆘 مشاكل شائعة

| المشكلة | الحل |
|--------|------|
| Port 8000 مشغول | غيّر Port: `--port 8001` |
| قاعدة البيانات لا تعمل | أنشئ db: `createdb monir_db` |
| استيراد خطأ | حدّث المتطلبات: `pip install -r requirements.txt` |

---

## 📞 هل تحتاج مساعدة؟

1. ✅ افتح `http://localhost:8000/docs` للتوثيق التفاعلية
2. ✅ اقرأ `INSTALLATION_GUIDE.md` للتفاصيل الكاملة
3. ✅ تحقق من `tests/` للأمثلة

---

**تم إنشاء Backend كامل وجاهز للاستخدام! 🎉**

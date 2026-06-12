# 🎵 دليل تثبيت وتشغيل Backend الكينج

## ما تم إنجازه ✅

تم بناء **Backend API كامل** لتطبيق الكينج يحتوي على:

### 1. **6 أقسام رئيسية** 📚
- ✅ الألبومات (Albums)
- ✅ الصور (Photos)
- ✅ اللقاءات (Interviews)
- ✅ السيرة الذاتية (Biography)
- ✅ الأغاني المنفردة (Songs)
- ✅ الكليبات (Clips)

### 2. **عمليات CRUD كاملة** 🔄
كل قسم يحتوي على:
- ✅ GET (الحصول على البيانات)
- ✅ POST (إنشاء بيانات جديدة)
- ✅ PUT (تحديث البيانات)
- ✅ DELETE (حذف البيانات)
- ✅ Pagination support (دعم التصفح)

### 3. **نظام رفع الملفات** 📤
- ✅ رفع الصور (صيغ متعددة)
- ✅ رفع الملفات الصوتية (للأغاني)
- ✅ رفع الفيديوهات (للكليبات)

### 4. **قاعدة بيانات PostgreSQL** 🗄️
- ✅ 8 جداول (Section, Album, Photo, Interview, Biography, Song, Clip)
- ✅ علاقات صحيحة
- ✅ نماذج Pydantic للتحقق من البيانات

### 5. **اختبارات شاملة** 🧪
- ✅ اختبارات e2e (End-to-End)
- ✅ اختبارات الوحدة
- ✅ اختبارات التكامل
- ✅ معالجة الأخطاء

### 6. **توثيق تفاعلية** 📖
- ✅ Swagger UI (`/docs`)
- ✅ ReDoc (`/redoc`)

---

## خطوات التثبيت والتشغيل

### الخطوة 1️⃣: تثبيت Python والمتطلبات

```bash
# التأكد من وجود Python 3.8+
python --version

# تثبيت المتطلبات
pip install -r requirements.txt
```

### الخطوة 2️⃣: إعداد قاعدة البيانات PostgreSQL

#### على Windows:

```bash
# تحميل PostgreSQL من:
# https://www.postgresql.org/download/windows/

# تثبيت PostgreSQL مع كلمة المرور (مثلاً: postgres)

# فتح PowerShell وإنشاء قاعدة البيانات:
createdb monir_db

# التحقق:
psql -U postgres -c "\l"
```

#### على macOS:

```bash
# استخدام Homebrew
brew install postgresql@15
brew services start postgresql@15

# إنشاء قاعدة البيانات
createdb monir_db
```

#### على Linux (Ubuntu):

```bash
sudo apt-get install postgresql postgresql-contrib
sudo service postgresql start

# إنشاء قاعدة البيانات
sudo -u postgres createdb monir_db
```

### الخطوة 3️⃣: تحديث ملف .env

```bash
# ملف .env موجود بالفعل مع القيم الافتراضية
# تحقق من صحة:
# DATABASE_URL=postgresql://postgres:postgres@localhost:5432/monir_db
```

### الخطوة 4️⃣: تشغيل الخادم

```bash
# من مجلد backend
cd backend

# تشغيل الخادم
uvicorn main:app --reload

# أو
python main.py
```

**يجب أن تراه:**
```
INFO:     Uvicorn running on http://127.0.0.1:8000 (Press CTRL+C to quit)
INFO:     Application startup complete
```

---

## الخطوة 5️⃣: إنشاء بيانات اختبار (اختياري)

```bash
python seed_data.py
```

**النتيجة:**
```
✅ تم إنشاء الأقسام
✅ تم إنشاء الألبومات
✅ تم إنشاء الصور
✅ تم إنشاء اللقاءات
✅ تم إنشاء السيرة الذاتية
✅ تم إنشاء الأغاني
✅ تم إنشاء الكليبات

✅ تم إنشاء جميع البيانات بنجاح!
📊 الإحصائيات:
   - الأقسام: 6
   - الألبومات: 3
   - الصور: 3
   - اللقاءات: 2
   - السيرة: 3
   - الأغاني: 3
   - الكليبات: 3
```

---

## الخطوة 6️⃣: تشغيل الاختبارات

```bash
# تشغيل جميع الاختبارات
pytest tests/ -v

# تشغيل اختبارات e2e فقط
pytest tests/test_e2e.py -v

# تشغيل مع تقرير التغطية
pytest tests/ --cov=app --cov-report=html
```

---

## الوصول إلى الخادم 🌐

بعد التشغيل، يمكنك الوصول إلى:

1. **API الرئيسي**: http://localhost:8000
2. **Swagger Documentation**: http://localhost:8000/docs
3. **Alternative Documentation**: http://localhost:8000/redoc
4. **Health Check**: http://localhost:8000/health

---

## اختبار سريع للـ API

### 1️⃣ فتح Swagger UI
```
http://localhost:8000/docs
```

### 2️⃣ أو استخدام curl من Terminal

```bash
# الحصول على الأغاني
curl http://localhost:8000/api/songs

# إنشاء ألبوم جديد
curl -X POST http://localhost:8000/api/albums \
  -H "Content-Type: application/json" \
  -d '{
    "title": "ألبومي الأول",
    "artist": "الكينج",
    "description": "وصف رائع"
  }'

# الحصول على الصور مع التصفح
curl "http://localhost:8000/api/photos?skip=0&limit=10"
```

---

## هيكل قاعدة البيانات 🗄️

```sql
-- الأقسام
CREATE TABLE sections (
  id SERIAL PRIMARY KEY,
  title VARCHAR(255) UNIQUE,
  section_type VARCHAR(50),
  description TEXT,
  icon_name VARCHAR(100),
  room_tint VARCHAR(10),
  created_at TIMESTAMP,
  updated_at TIMESTAMP
);

-- الألبومات
CREATE TABLE albums (
  id SERIAL PRIMARY KEY,
  title VARCHAR(255),
  artist VARCHAR(255),
  release_date VARCHAR(50),
  cover_image VARCHAR(500),
  description TEXT,
  created_at TIMESTAMP
);

-- وغيرها...
```

---

## الملفات المهمة 📁

```
backend/
├── main.py                 # نقطة دخول التطبيق
├── .env                    # متغيرات البيئة
├── requirements.txt        # المتطلبات
├── seed_data.py           # سكريبت البيانات
├── run_tests.bat          # تشغيل الاختبارات
├── app/
│   ├── models/
│   │   └── section.py     # نماذج قاعدة البيانات
│   ├── schemas/
│   │   └── content.py     # نماذج Pydantic
│   ├── api/
│   │   ├── content.py     # API الرئيسي (CRUD)
│   │   └── uploads.py     # API رفع الملفات
│   └── database/
│       └── config.py      # إعدادات قاعدة البيانات
└── tests/
    ├── conftest.py        # إعدادات الاختبارات
    ├── test_e2e.py        # اختبارات End-to-End
    ├── test_albums.py
    ├── test_songs.py
    └── ...
```

---

## استكشاف الأخطاء الشائعة 🐛

### ❌ Error: "could not translate host name"
**الحل:**
```bash
# تأكد من أن PostgreSQL يعمل
# Windows: تحقق من Task Manager
# Mac/Linux: brew/sudo service status postgresql
```

### ❌ Error: "psycopg2.OperationalError: FATAL: role "postgres" does not exist"
**الحل:**
```bash
# تحديث كلمة المرور في .env
# أو إعادة تثبيت PostgreSQL
```

### ❌ Error: "relation ... does not exist"
**الحل:**
```bash
# حذف وإعادة إنشاء قاعدة البيانات
dropdb monir_db
createdb monir_db
# ثم تشغيل الخادم مرة أخرى
```

### ❌ Port 8000 already in use
**الحل:**
```bash
# تشغيل على port مختلف
uvicorn main:app --reload --port 8001
```

---

## أوامر مفيدة 🛠️

```bash
# تثبيت متطلبات جديدة
pip install -r requirements.txt

# تحديث الحزم
pip install --upgrade -r requirements.txt

# التحقق من إصدار Python
python --version

# فحص قاعدة البيانات
psql -U postgres -d monir_db -c "\dt"

# مسح البيانات واختبارات التخزين المؤقت
pytest --cache-clear
```

---

## 🎉 تم النجاح!

الآن لديك:
✅ Backend كامل مع FastAPI
✅ قاعدة بيانات PostgreSQL
✅ 6 أقسام رئيسية
✅ نظام رفع الملفات
✅ اختبارات شاملة e2e
✅ توثيق تفاعلية

---

## 📞 المزيد من المساعدة

- تحقق من `backend/README.md` للتفاصيل
- زر `http://localhost:8000/docs` للتوثيق التفاعلية
- اطلع على الاختبارات في `tests/` للأمثلة

---

**تم الإنجاز بنجاح! 🎊**

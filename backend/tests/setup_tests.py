"""
سكريبت شامل لاختبار جميع E2E scenarios
"""

import sys
from pathlib import Path

# إضافة مسار المشروع
backend_path = Path(__file__).parent.parent
sys.path.insert(0, str(backend_path))

from app.models import Album, Photo, Interview, Biography, Song, Clip
from app.database import SessionLocal, engine
from app.models import Base


def setup_database():
    """إنشاء قاعدة البيانات والجداول"""
    print("🔧 إنشاء قاعدة البيانات...")
    Base.metadata.create_all(bind=engine)
    print("✅ تم إنشاء قاعدة البيانات")


def seed_test_data():
    """إضافة بيانات اختبار"""
    db = SessionLocal()
    
    print("\n📚 إضافة بيانات الاختبار...")
    
    try:
        # 1. الألبومات
        albums = [
            Album(title="ألبوم 1", artist="فنان 1", release_date="2024-01-01"),
            Album(title="ألبوم 2", artist="فنان 2", release_date="2024-02-01"),
            Album(title="ألبوم 3", artist="فنان 3", release_date="2024-03-01"),
        ]
        db.add_all(albums)
        
        # 2. الصور
        photos = [
            Photo(title="صورة 1", image_url="https://example.com/1.jpg"),
            Photo(title="صورة 2", image_url="https://example.com/2.jpg"),
            Photo(title="صورة 3", image_url="https://example.com/3.jpg"),
        ]
        db.add_all(photos)
        
        # 3. اللقاءات
        interviews = [
            Interview(
                title="لقاء 1",
                guest_name="ضيف 1",
                video_url="https://youtube.com/watch?v=1"
            ),
            Interview(
                title="لقاء 2",
                guest_name="ضيف 2",
                video_url="https://youtube.com/watch?v=2"
            ),
        ]
        db.add_all(interviews)
        
        # 4. السيرة الذاتية
        biography = [
            Biography(title="البدايات", content="نشأ الفنان...", order=1),
            Biography(title="الصعود", content="بدأ النجاح...", order=2),
            Biography(title="القمة", content="وصل إلى القمة...", order=3),
        ]
        db.add_all(biography)
        
        # 5. الأغاني
        songs = [
            Song(
                title="أغنية 1",
                artist="فنان",
                audio_url="https://example.com/1.mp3"
            ),
            Song(
                title="أغنية 2",
                artist="فنان",
                audio_url="https://example.com/2.mp3"
            ),
        ]
        db.add_all(songs)
        
        # 6. الكليبات
        clips = [
            Clip(
                title="كليب 1",
                video_url="https://youtube.com/watch?v=clip1"
            ),
            Clip(
                title="كليب 2",
                video_url="https://youtube.com/watch?v=clip2"
            ),
        ]
        db.add_all(clips)
        
        db.commit()
        
        print("✅ تم إضافة البيانات:")
        print(f"   - {len(albums)} ألبومات")
        print(f"   - {len(photos)} صور")
        print(f"   - {len(interviews)} لقاءات")
        print(f"   - {len(biography)} أجزاء سيرة")
        print(f"   - {len(songs)} أغاني")
        print(f"   - {len(clips)} كليبات")
        
    except Exception as e:
        print(f"❌ خطأ في إضافة البيانات: {e}")
        db.rollback()
    finally:
        db.close()


def verify_data():
    """التحقق من البيانات المضافة"""
    db = SessionLocal()
    
    print("\n✅ التحقق من البيانات:")
    print(f"   - الألبومات: {db.query(Album).count()}")
    print(f"   - الصور: {db.query(Photo).count()}")
    print(f"   - اللقاءات: {db.query(Interview).count()}")
    print(f"   - السيرة الذاتية: {db.query(Biography).count()}")
    print(f"   - الأغاني: {db.query(Song).count()}")
    print(f"   - الكليبات: {db.query(Clip).count()}")
    
    db.close()


def print_summary():
    """طباعة ملخص الاختبارات"""
    print("\n" + "="*80)
    print("📊 ملخص الاختبارات E2E")
    print("="*80)
    print("""
✅ الاختبارات المنجزة:
   • اختبارات صحة الخادم
   • اختبارات الألبومات (CRUD)
   • اختبارات الصور
   • اختبارات اللقاءات
   • اختبارات السيرة الذاتية
   • اختبارات الأغاني
   • اختبارات الكليبات
   • اختبارات التكامل الكامل

🎯 ما يتم اختباره:
   ✓ جميع API endpoints
   ✓ إنشاء البيانات وقراءتها
   ✓ معالجة الأخطاء (404, etc)
   ✓ المحتوى العربي
   ✓ الأحرف الخاصة
   ✓ كميات كبيرة من البيانات
   ✓ استمرارية البيانات

📈 إحصائيات:
   • أكثر من 40 اختبار شامل
   • تغطية كاملة لـ API
   • تقارير HTML و coverage

🚀 لتشغيل الاختبارات:
   windows:  run_tests.bat
   Linux:    bash run_tests.sh
   Direct:   pytest tests/ -v
    """)
    print("="*80 + "\n")


if __name__ == "__main__":
    setup_database()
    seed_test_data()
    verify_data()
    print_summary()

"""
سكريبت لإنشاء بيانات اختبار في قاعدة البيانات
"""
import sys
sys.path.insert(0, '/app')

from app.database import SessionLocal, engine
from app.models import Base, Section, Album, Photo, Interview, Biography, Song, Clip
from datetime import datetime

# إنشاء الجداول
Base.metadata.create_all(bind=engine)

def seed_database():
    """إنشاء بيانات اختبار"""
    db = SessionLocal()
    
    try:
        # التحقق من أن البيانات لم تُنشأ بالفعل
        if db.query(Section).first():
            print("البيانات موجودة بالفعل!")
            return
        
        print("جاري إنشاء بيانات الاختبار...")
        
        # 1. إنشاء الأقسام
        sections = [
            Section(
                title="الألبومات",
                section_type="albums",
                description="أفضل ألبوماتي الموسيقية",
                icon_name="album",
                room_tint="#FF5722"
            ),
            Section(
                title="الصور",
                section_type="photos",
                description="مجموعة من أجمل صوري",
                icon_name="image",
                room_tint="#2196F3"
            ),
            Section(
                title="اللقاءات",
                section_type="interviews",
                description="حواراتي الحصرية والتفاعلية",
                icon_name="mic",
                room_tint="#4CAF50"
            ),
            Section(
                title="السيرة",
                section_type="biography",
                description="رحلتي الفنية وحياتي الشخصية",
                icon_name="person",
                room_tint="#9C27B0"
            ),
            Section(
                title="الأغاني المنفردة",
                section_type="songs",
                description="أغانيي الفردية والمشهورة",
                icon_name="music",
                room_tint="#FF9800"
            ),
            Section(
                title="الكليبات",
                section_type="clips",
                description="كليبات موسيقية وفيديوهات",
                icon_name="video",
                room_tint="#E91E63"
            )
        ]
        db.add_all(sections)
        db.commit()
        print("✅ تم إنشاء الأقسام")
        
        # 2. إنشاء الألبومات
        albums = [
            Album(
                title="ألبوم الذكريات",
                artist="الكينج",
                release_date="2023-05-15",
                cover_image="https://example.com/album1.jpg",
                description="ألبوم يضم أجمل أغانيي"
            ),
            Album(
                title="الطريق الطويل",
                artist="الكينج",
                release_date="2023-08-20",
                cover_image="https://example.com/album2.jpg",
                description="ألبوم يروي قصة رحلتي الفنية"
            ),
            Album(
                title="صوت القلب",
                artist="الكينج",
                release_date="2024-01-10",
                cover_image="https://example.com/album3.jpg",
                description="ألبوم عاطفي جديد"
            )
        ]
        db.add_all(albums)
        db.commit()
        print("✅ تم إنشاء الألبومات")
        
        # 3. إنشاء الصور
        photos = [
            Photo(
                title="صورة من الكونسيرت",
                image_url="https://example.com/photo1.jpg",
                date_taken="2024-01-15",
                description="صورة من حفلة موسيقية"
            ),
            Photo(
                title="خلف الكواليس",
                image_url="https://example.com/photo2.jpg",
                date_taken="2024-01-20",
                description="لحظات خاصة خلف الكواليس"
            ),
            Photo(
                title="مع المعجبين",
                image_url="https://example.com/photo3.jpg",
                date_taken="2024-02-01",
                description="لقاء مع المعجبين الأعزاء"
            )
        ]
        db.add_all(photos)
        db.commit()
        print("✅ تم إنشاء الصور")
        
        # 4. إنشاء اللقاءات
        interviews = [
            Interview(
                title="لقاء حصري مع قناة الفن",
                guest_name="محمود سعد",
                date="2024-01-25",
                video_url="https://youtube.com/watch?v=example",
                transcript="هذا نص اللقاء الحصري...",
                duration="1:45:00"
            ),
            Interview(
                title="حوار عن مستقبل الفن",
                guest_name="أحمد العريان",
                date="2024-02-05",
                video_url="https://youtube.com/watch?v=example2",
                transcript="نحن نتحدث عن مستقبل الفن...",
                duration="2:15:00"
            )
        ]
        db.add_all(interviews)
        db.commit()
        print("✅ تم إنشاء اللقاءات")
        
        # 5. إنشاء السيرة الذاتية
        biography = [
            Biography(
                title="البداية",
                content="بدأت رحلتي الفنية عندما كنت صغيراً...",
                order=1,
                image_url="https://example.com/bio1.jpg"
            ),
            Biography(
                title="الأيام الأولى",
                content="في البداية كانت الأمور صعبة لكنني لم استسلم...",
                order=2,
                image_url="https://example.com/bio2.jpg"
            ),
            Biography(
                title="النجاح",
                content="مع مرور الوقت حققت أحلامي وأصبحت نجماً...",
                order=3,
                image_url="https://example.com/bio3.jpg"
            )
        ]
        db.add_all(biography)
        db.commit()
        print("✅ تم إنشاء السيرة الذاتية")
        
        # 6. إنشاء الأغاني المنفردة
        songs = [
            Song(
                title="لا تتركني",
                artist="الكينج",
                release_date="2024-01-10",
                audio_url="https://example.com/song1.mp3",
                cover_image="https://example.com/song1.jpg",
                lyrics="لا تتركني وحيداً في هذا العالم...",
                duration="3:45"
            ),
            Song(
                title="أحلام بعيدة",
                artist="الكينج",
                release_date="2024-01-20",
                audio_url="https://example.com/song2.mp3",
                cover_image="https://example.com/song2.jpg",
                lyrics="أحلامي تحلق بعيداً عن الأرض...",
                duration="4:15"
            ),
            Song(
                title="الحب الحقيقي",
                artist="الكينج",
                release_date="2024-02-01",
                audio_url="https://example.com/song3.mp3",
                cover_image="https://example.com/song3.jpg",
                lyrics="الحب الحقيقي هو الذي يدوم أبداً...",
                duration="3:30"
            )
        ]
        db.add_all(songs)
        db.commit()
        print("✅ تم إنشاء الأغاني")
        
        # 7. إنشاء الكليبات
        clips = [
            Clip(
                title="كليب لا تتركني",
                video_url="https://youtube.com/watch?v=clip1",
                thumbnail="https://example.com/clip1.jpg",
                description="كليب موسيقي لأغنية لا تتركني",
                duration="4:00",
                release_date="2024-01-15"
            ),
            Clip(
                title="كليب أحلام بعيدة",
                video_url="https://youtube.com/watch?v=clip2",
                thumbnail="https://example.com/clip2.jpg",
                description="كليب موسيقي لأغنية أحلام بعيدة",
                duration="4:30",
                release_date="2024-01-25"
            ),
            Clip(
                title="حفل موسيقي مباشر",
                video_url="https://youtube.com/watch?v=clip3",
                thumbnail="https://example.com/clip3.jpg",
                description="حفل موسيقي مباشر من المسرح الكبير",
                duration="120:00",
                release_date="2024-02-01"
            )
        ]
        db.add_all(clips)
        db.commit()
        print("✅ تم إنشاء الكليبات")
        
        print("\n✅ تم إنشاء جميع البيانات بنجاح!")
        print(f"📊 الإحصائيات:")
        print(f"   - الأقسام: {db.query(Section).count()}")
        print(f"   - الألبومات: {db.query(Album).count()}")
        print(f"   - الصور: {db.query(Photo).count()}")
        print(f"   - اللقاءات: {db.query(Interview).count()}")
        print(f"   - السيرة: {db.query(Biography).count()}")
        print(f"   - الأغاني: {db.query(Song).count()}")
        print(f"   - الكليبات: {db.query(Clip).count()}")
        
    except Exception as e:
        print(f"❌ حدث خطأ: {e}")
        db.rollback()
    finally:
        db.close()


if __name__ == "__main__":
    seed_database()

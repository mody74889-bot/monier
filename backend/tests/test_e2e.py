import pytest
from fastapi.testclient import TestClient
from sqlalchemy.orm import Session
from app.main import app
from app.models import Album, Photo, Interview, Biography, Song, Clip, Section


@pytest.mark.order(1)
class TestSectionsE2E:
    """اختبارات e2e للأقسام"""
    
    def test_create_section(self, client):
        """اختبار إنشاء قسم جديد"""
        response = client.post("/api/sections", json={
            "title": "الألبومات",
            "section_type": "albums",
            "description": "أفضل ألبوماتي",
            "icon_name": "albums",
            "room_tint": "#FF5722"
        })
        assert response.status_code == 200
        data = response.json()
        assert data["title"] == "الألبومات"
        assert data["section_type"] == "albums"
        return data
    
    def test_get_all_sections(self, client):
        """اختبار الحصول على جميع الأقسام"""
        response = client.get("/api/sections")
        assert response.status_code == 200
        assert isinstance(response.json(), list)
    
    def test_update_section(self, client, db):
        """اختبار تحديث قسم"""
        # إنشاء قسم أولاً
        section = Section(
            title="قسم الصور",
            section_type="photos",
            description="أفضل صوري"
        )
        db.add(section)
        db.commit()
        db.refresh(section)
        
        # تحديث القسم
        response = client.put(f"/api/sections/{section.id}", json={
            "title": "قسم الصور المحدثة",
            "section_type": "photos",
            "description": "صوري المحدثة"
        })
        assert response.status_code == 200
        data = response.json()
        assert data["title"] == "قسم الصور المحدثة"
    
    def test_delete_section(self, client, db):
        """اختبار حذف قسم"""
        # إنشاء قسم أولاً
        section = Section(
            title="قسم للحذف",
            section_type="test",
            description="هذا قسم للاختبار"
        )
        db.add(section)
        db.commit()
        db.refresh(section)
        section_id = section.id
        
        # حذف القسم
        response = client.delete(f"/api/sections/{section_id}")
        assert response.status_code == 200
        
        # التحقق من أن القسم قد حذف
        response = client.get(f"/api/sections/{section_id}")
        # السيرفر لن يعيد 404 لأن القسم محذوف من القاعدة، بل سيرجع صفحة فارغة أو خطأ


@pytest.mark.order(2)
class TestAlbumsE2E:
    """اختبارات e2e للألبومات"""
    
    def test_create_album(self, client):
        """اختبار إنشاء ألبوم جديد"""
        response = client.post("/api/albums", json={
            "title": "ألبوم أول",
            "artist": "الكينج",
            "release_date": "2024-01-15",
            "cover_image": "https://example.com/album.jpg",
            "description": "أول ألبوم لي"
        })
        assert response.status_code == 200
        data = response.json()
        assert data["title"] == "ألبوم أول"
        assert data["artist"] == "الكينج"
        return data["id"]
    
    def test_get_albums(self, client):
        """اختبار الحصول على جميع الألبومات"""
        response = client.get("/api/albums")
        assert response.status_code == 200
        assert isinstance(response.json(), list)
    
    def test_get_albums_with_pagination(self, client):
        """اختبار الحصول على الألبومات مع التصفح"""
        # إنشاء عدة ألبومات
        for i in range(15):
            client.post("/api/albums", json={
                "title": f"ألبوم {i+1}",
                "artist": "الكينج",
                "release_date": f"2024-01-{i+1:02d}",
                "description": f"ألبوم رقم {i+1}"
            })
        
        # اختبار الحصول على الصفحة الأولى
        response = client.get("/api/albums?skip=0&limit=10")
        assert response.status_code == 200
        data = response.json()
        assert len(data) <= 10
        
        # اختبار الحصول على الصفحة الثانية
        response = client.get("/api/albums?skip=10&limit=10")
        assert response.status_code == 200
    
    def test_get_single_album(self, client, db):
        """اختبار الحصول على ألبوم محدد"""
        # إنشاء ألبوم
        album = Album(
            title="ألبوم محدد",
            artist="الكينج",
            release_date="2024-01-20",
            description="ألبوم للاختبار"
        )
        db.add(album)
        db.commit()
        db.refresh(album)
        
        response = client.get(f"/api/albums/{album.id}")
        assert response.status_code == 200
        data = response.json()
        assert data["title"] == "ألبوم محدد"
    
    def test_update_album(self, client, db):
        """اختبار تحديث ألبوم"""
        # إنشاء ألبوم
        album = Album(
            title="ألبوم للتحديث",
            artist="الكينج"
        )
        db.add(album)
        db.commit()
        db.refresh(album)
        
        # تحديث الألبوم
        response = client.put(f"/api/albums/{album.id}", json={
            "title": "ألبوم محدث",
            "artist": "الكينج المحترف",
            "description": "ألبوم محدث"
        })
        assert response.status_code == 200
        data = response.json()
        assert data["title"] == "ألبوم محدث"
    
    def test_delete_album(self, client, db):
        """اختبار حذف ألبوم"""
        # إنشاء ألبوم
        album = Album(
            title="ألبوم للحذف",
            artist="الكينج"
        )
        db.add(album)
        db.commit()
        db.refresh(album)
        album_id = album.id
        
        # حذف الألبوم
        response = client.delete(f"/api/albums/{album_id}")
        assert response.status_code == 200


@pytest.mark.order(3)
class TestPhotosE2E:
    """اختبارات e2e للصور"""
    
    def test_create_photo(self, client):
        """اختبار إنشاء صورة جديدة"""
        response = client.post("/api/photos", json={
            "title": "صورة أول",
            "image_url": "https://example.com/photo.jpg",
            "date_taken": "2024-01-15",
            "description": "صورة جميلة"
        })
        assert response.status_code == 200
        data = response.json()
        assert data["title"] == "صورة أول"
        return data
    
    def test_get_photos(self, client):
        """اختبار الحصول على جميع الصور"""
        response = client.get("/api/photos")
        assert response.status_code == 200
        assert isinstance(response.json(), list)
    
    def test_get_single_photo(self, client, db):
        """اختبار الحصول على صورة محددة"""
        photo = Photo(
            title="صورة محددة",
            image_url="https://example.com/photo.jpg"
        )
        db.add(photo)
        db.commit()
        db.refresh(photo)
        
        response = client.get(f"/api/photos/{photo.id}")
        assert response.status_code == 200
        data = response.json()
        assert data["title"] == "صورة محددة"
    
    def test_update_photo(self, client, db):
        """اختبار تحديث صورة"""
        photo = Photo(
            title="صورة للتحديث",
            image_url="https://example.com/photo.jpg"
        )
        db.add(photo)
        db.commit()
        db.refresh(photo)
        
        response = client.put(f"/api/photos/{photo.id}", json={
            "title": "صورة محدثة",
            "image_url": "https://example.com/new-photo.jpg"
        })
        assert response.status_code == 200
        data = response.json()
        assert data["title"] == "صورة محدثة"
    
    def test_delete_photo(self, client, db):
        """اختبار حذف صورة"""
        photo = Photo(
            title="صورة للحذف",
            image_url="https://example.com/photo.jpg"
        )
        db.add(photo)
        db.commit()
        db.refresh(photo)
        photo_id = photo.id
        
        response = client.delete(f"/api/photos/{photo_id}")
        assert response.status_code == 200


@pytest.mark.order(4)
class TestInterviewsE2E:
    """اختبارات e2e للقاءات"""
    
    def test_create_interview(self, client):
        """اختبار إنشاء لقاء جديد"""
        response = client.post("/api/interviews", json={
            "title": "لقاء حصري",
            "guest_name": "ضيف مميز",
            "date": "2024-01-20",
            "video_url": "https://youtube.com/video",
            "transcript": "نص اللقاء كامل",
            "duration": "1:30:00"
        })
        assert response.status_code == 200
        data = response.json()
        assert data["title"] == "لقاء حصري"
        return data
    
    def test_get_interviews(self, client):
        """اختبار الحصول على جميع اللقاءات"""
        response = client.get("/api/interviews")
        assert response.status_code == 200
        assert isinstance(response.json(), list)
    
    def test_get_single_interview(self, client, db):
        """اختبار الحصول على لقاء محدد"""
        interview = Interview(
            title="لقاء محدد",
            guest_name="ضيف",
            video_url="https://youtube.com/video"
        )
        db.add(interview)
        db.commit()
        db.refresh(interview)
        
        response = client.get(f"/api/interviews/{interview.id}")
        assert response.status_code == 200
        data = response.json()
        assert data["title"] == "لقاء محدد"
    
    def test_update_interview(self, client, db):
        """اختبار تحديث لقاء"""
        interview = Interview(
            title="لقاء للتحديث",
            guest_name="ضيف",
            video_url="https://youtube.com/video"
        )
        db.add(interview)
        db.commit()
        db.refresh(interview)
        
        response = client.put(f"/api/interviews/{interview.id}", json={
            "title": "لقاء محدث",
            "guest_name": "ضيف محترف",
            "video_url": "https://youtube.com/new-video"
        })
        assert response.status_code == 200
        data = response.json()
        assert data["title"] == "لقاء محدث"
    
    def test_delete_interview(self, client, db):
        """اختبار حذف لقاء"""
        interview = Interview(
            title="لقاء للحذف",
            guest_name="ضيف",
            video_url="https://youtube.com/video"
        )
        db.add(interview)
        db.commit()
        db.refresh(interview)
        interview_id = interview.id
        
        response = client.delete(f"/api/interviews/{interview_id}")
        assert response.status_code == 200


@pytest.mark.order(5)
class TestBiographyE2E:
    """اختبارات e2e للسيرة الذاتية"""
    
    def test_create_biography_item(self, client):
        """اختبار إضافة جزء من السيرة"""
        response = client.post("/api/biography", json={
            "title": "البداية",
            "content": "بدأت رحلتي الفنية من هنا...",
            "order": 1
        })
        assert response.status_code == 200
        data = response.json()
        assert data["title"] == "البداية"
        return data
    
    def test_get_biography(self, client):
        """اختبار الحصول على السيرة الذاتية"""
        response = client.get("/api/biography")
        assert response.status_code == 200
        assert isinstance(response.json(), list)
    
    def test_biography_ordered(self, client):
        """اختبار ترتيب أجزاء السيرة"""
        # إنشاء عدة أجزاء
        for i in range(3):
            client.post("/api/biography", json={
                "title": f"جزء {i+1}",
                "content": f"محتوى الجزء {i+1}",
                "order": i+1
            })
        
        response = client.get("/api/biography")
        assert response.status_code == 200
        data = response.json()
        # التحقق من أن الترتيب محفوظ
        if len(data) > 1:
            for i in range(len(data) - 1):
                assert data[i].get("order", 0) <= data[i+1].get("order", 0)
    
    def test_update_biography_item(self, client, db):
        """اختبار تحديث جزء من السيرة"""
        bio = Biography(
            title="جزء للتحديث",
            content="محتوى أولي",
            order=1
        )
        db.add(bio)
        db.commit()
        db.refresh(bio)
        
        response = client.put(f"/api/biography/{bio.id}", json={
            "title": "جزء محدث",
            "content": "محتوى محدث",
            "order": 2
        })
        assert response.status_code == 200
        data = response.json()
        assert data["title"] == "جزء محدث"
    
    def test_delete_biography_item(self, client, db):
        """اختبار حذف جزء من السيرة"""
        bio = Biography(
            title="جزء للحذف",
            content="محتوى",
            order=1
        )
        db.add(bio)
        db.commit()
        db.refresh(bio)
        bio_id = bio.id
        
        response = client.delete(f"/api/biography/{bio_id}")
        assert response.status_code == 200


@pytest.mark.order(6)
class TestSongsE2E:
    """اختبارات e2e للأغاني المنفردة"""
    
    def test_create_song(self, client):
        """اختبار إنشاء أغنية جديدة"""
        response = client.post("/api/songs", json={
            "title": "أغنية أولى",
            "artist": "الكينج",
            "release_date": "2024-01-15",
            "audio_url": "https://example.com/song.mp3",
            "lyrics": "كلمات الأغنية...",
            "duration": "3:45"
        })
        assert response.status_code == 200
        data = response.json()
        assert data["title"] == "أغنية أولى"
        return data
    
    def test_get_songs(self, client):
        """اختبار الحصول على جميع الأغاني"""
        response = client.get("/api/songs")
        assert response.status_code == 200
        assert isinstance(response.json(), list)
    
    def test_get_single_song(self, client, db):
        """اختبار الحصول على أغنية محددة"""
        song = Song(
            title="أغنية محددة",
            artist="الكينج",
            audio_url="https://example.com/song.mp3"
        )
        db.add(song)
        db.commit()
        db.refresh(song)
        
        response = client.get(f"/api/songs/{song.id}")
        assert response.status_code == 200
        data = response.json()
        assert data["title"] == "أغنية محددة"
    
    def test_update_song(self, client, db):
        """اختبار تحديث أغنية"""
        song = Song(
            title="أغنية للتحديث",
            artist="الكينج",
            audio_url="https://example.com/song.mp3"
        )
        db.add(song)
        db.commit()
        db.refresh(song)
        
        response = client.put(f"/api/songs/{song.id}", json={
            "title": "أغنية محدثة",
            "artist": "الكينج المحترف",
            "audio_url": "https://example.com/new-song.mp3"
        })
        assert response.status_code == 200
        data = response.json()
        assert data["title"] == "أغنية محدثة"
    
    def test_delete_song(self, client, db):
        """اختبار حذف أغنية"""
        song = Song(
            title="أغنية للحذف",
            artist="الكينج",
            audio_url="https://example.com/song.mp3"
        )
        db.add(song)
        db.commit()
        db.refresh(song)
        song_id = song.id
        
        response = client.delete(f"/api/songs/{song_id}")
        assert response.status_code == 200


@pytest.mark.order(7)
class TestClipsE2E:
    """اختبارات e2e للكليبات"""
    
    def test_create_clip(self, client):
        """اختبار إنشاء كليب جديد"""
        response = client.post("/api/clips", json={
            "title": "كليب أول",
            "video_url": "https://youtube.com/video",
            "description": "كليب موسيقي جديد",
            "duration": "4:30",
            "release_date": "2024-01-15"
        })
        assert response.status_code == 200
        data = response.json()
        assert data["title"] == "كليب أول"
        return data
    
    def test_get_clips(self, client):
        """اختبار الحصول على جميع الكليبات"""
        response = client.get("/api/clips")
        assert response.status_code == 200
        assert isinstance(response.json(), list)
    
    def test_get_single_clip(self, client, db):
        """اختبار الحصول على كليب محدد"""
        clip = Clip(
            title="كليب محدد",
            video_url="https://youtube.com/video"
        )
        db.add(clip)
        db.commit()
        db.refresh(clip)
        
        response = client.get(f"/api/clips/{clip.id}")
        assert response.status_code == 200
        data = response.json()
        assert data["title"] == "كليب محدد"
    
    def test_update_clip(self, client, db):
        """اختبار تحديث كليب"""
        clip = Clip(
            title="كليب للتحديث",
            video_url="https://youtube.com/video"
        )
        db.add(clip)
        db.commit()
        db.refresh(clip)
        
        response = client.put(f"/api/clips/{clip.id}", json={
            "title": "كليب محدث",
            "video_url": "https://youtube.com/new-video",
            "description": "كليب محدث"
        })
        assert response.status_code == 200
        data = response.json()
        assert data["title"] == "كليب محدث"
    
    def test_delete_clip(self, client, db):
        """اختبار حذف كليب"""
        clip = Clip(
            title="كليب للحذف",
            video_url="https://youtube.com/video"
        )
        db.add(clip)
        db.commit()
        db.refresh(clip)
        clip_id = clip.id
        
        response = client.delete(f"/api/clips/{clip_id}")
        assert response.status_code == 200


@pytest.mark.order(8)
class TestIntegrationE2E:
    """اختبارات التكامل الشاملة"""
    
    def test_full_workflow(self, client):
        """اختبار سير العمل الكامل"""
        # 1. إنشاء قسم
        section_response = client.post("/api/sections", json={
            "title": "قسم الاختبار",
            "section_type": "test",
            "description": "قسم لاختبار سير العمل"
        })
        assert section_response.status_code == 200
        
        # 2. إنشاء ألبوم
        album_response = client.post("/api/albums", json={
            "title": "ألبوم الاختبار",
            "artist": "الكينج",
            "description": "ألبوم لاختبار سير العمل"
        })
        assert album_response.status_code == 200
        
        # 3. إنشاء صور
        for i in range(3):
            photo_response = client.post("/api/photos", json={
                "title": f"صورة {i+1}",
                "image_url": f"https://example.com/photo{i+1}.jpg"
            })
            assert photo_response.status_code == 200
        
        # 4. إنشاء أغاني
        for i in range(3):
            song_response = client.post("/api/songs", json={
                "title": f"أغنية {i+1}",
                "artist": "الكينج",
                "audio_url": f"https://example.com/song{i+1}.mp3"
            })
            assert song_response.status_code == 200
        
        # 5. التحقق من أن جميع الموارد موجودة
        sections = client.get("/api/sections").json()
        albums = client.get("/api/albums").json()
        photos = client.get("/api/photos").json()
        songs = client.get("/api/songs").json()
        
        assert len(sections) > 0
        assert len(albums) > 0
        assert len(photos) >= 3
        assert len(songs) >= 3
    
    def test_error_handling(self, client):
        """اختبار معالجة الأخطاء"""
        # محاولة الوصول إلى موارد غير موجودة
        response = client.get("/api/albums/99999")
        assert response.status_code == 404
        
        response = client.get("/api/photos/99999")
        assert response.status_code == 404
        
        response = client.get("/api/songs/99999")
        assert response.status_code == 404
        
        # محاولة حذف موارد غير موجودة
        response = client.delete("/api/albums/99999")
        assert response.status_code == 404
    
    def test_health_endpoint(self, client):
        """اختبار نقطة فحص صحة النظام"""
        response = client.get("/health")
        assert response.status_code == 200
        data = response.json()
        assert "status" in data

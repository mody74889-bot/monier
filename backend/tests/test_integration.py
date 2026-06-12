import pytest
from app.models import Album, Photo, Interview, Biography, Song, Clip


def test_complete_workflow(client, db_session):
    """اختبار كامل سير العمل: إنشاء وقراءة البيانات"""
    
    # 1️⃣ إضافة ألبوم
    album = Album(
        title="ألبوم كامل",
        artist="الفنان الأساسي",
        release_date="2024-05-24",
        description="ألبوم كامل للاختبار"
    )
    db_session.add(album)
    db_session.commit()
    
    # 2️⃣ إضافة صور
    for i in range(3):
        photo = Photo(
            title=f"صورة {i+1}",
            image_url=f"https://example.com/photo{i+1}.jpg",
            description=f"وصف الصورة {i+1}"
        )
        db_session.add(photo)
    db_session.commit()
    
    # 3️⃣ إضافة لقاءات
    interview = Interview(
        title="لقاء شامل",
        guest_name="الضيف الشهير",
        video_url="https://youtube.com/watch?v=test",
        transcript="نص اللقاء كامل",
        duration="50:30"
    )
    db_session.add(interview)
    db_session.commit()
    
    # 4️⃣ إضافة السيرة الذاتية
    for i in range(2):
        bio = Biography(
            title=f"مرحلة {i+1}",
            content=f"محتوى المرحلة {i+1}",
            order=i+1
        )
        db_session.add(bio)
    db_session.commit()
    
    # 5️⃣ إضافة أغاني
    song = Song(
        title="أغنية رائعة",
        artist="الفنان",
        audio_url="https://example.com/song.mp3",
        lyrics="كلمات الأغنية",
        duration="4:00"
    )
    db_session.add(song)
    db_session.commit()
    
    # 6️⃣ إضافة كليبات
    clip = Clip(
        title="كليب مميز",
        video_url="https://youtube.com/watch?v=clip",
        duration="5:20"
    )
    db_session.add(clip)
    db_session.commit()
    
    # ✅ التحقق من جميع البيانات
    
    # التحقق من الألبومات
    response = client.get("/api/albums")
    assert response.status_code == 200
    assert len(response.json()) == 1
    
    # التحقق من الصور
    response = client.get("/api/photos")
    assert response.status_code == 200
    assert len(response.json()) == 3
    
    # التحقق من اللقاءات
    response = client.get("/api/interviews")
    assert response.status_code == 200
    assert len(response.json()) == 1
    
    # التحقق من السيرة الذاتية
    response = client.get("/api/biography")
    assert response.status_code == 200
    assert len(response.json()) == 2
    
    # التحقق من الأغاني
    response = client.get("/api/songs")
    assert response.status_code == 200
    assert len(response.json()) == 1
    
    # التحقق من الكليبات
    response = client.get("/api/clips")
    assert response.status_code == 200
    assert len(response.json()) == 1


def test_all_sections_endpoints(client, db_session):
    """اختبار جميع الـ endpoints للأقسام الستة"""
    
    # إضافة بيانات لكل قسم
    album = Album(title="ألبوم", artist="فنان")
    photo = Photo(title="صورة", image_url="https://example.com/photo.jpg")
    interview = Interview(title="لقاء", guest_name="ضيف", video_url="https://youtube.com/watch?v=test")
    bio = Biography(title="السيرة", content="محتوى", order=1)
    song = Song(title="أغنية", artist="فنان", audio_url="https://example.com/song.mp3")
    clip = Clip(title="كليب", video_url="https://youtube.com/watch?v=clip")
    
    db_session.add_all([album, photo, interview, bio, song, clip])
    db_session.commit()
    
    # الحصول على جميع الـ endpoints
    endpoints = [
        "/api/albums",
        "/api/photos",
        "/api/interviews",
        "/api/biography",
        "/api/songs",
        "/api/clips",
    ]
    
    for endpoint in endpoints:
        response = client.get(endpoint)
        assert response.status_code == 200
        assert isinstance(response.json(), list)
        assert len(response.json()) >= 1


def test_data_persistence(client, db_session):
    """اختبار استمرارية البيانات"""
    
    # إضافة البيانات
    album = Album(title="ألبوم مستمر", artist="فنان")
    db_session.add(album)
    db_session.commit()
    album_id = album.id
    
    # استرجاع البيانات مرة أخرى
    response = client.get(f"/api/albums/{album_id}")
    assert response.status_code == 200
    data = response.json()
    assert data["title"] == "ألبوم مستمر"
    
    # محاولة استرجاع نفس البيانات مرة ثالثة
    response = client.get(f"/api/albums/{album_id}")
    assert response.status_code == 200
    data = response.json()
    assert data["title"] == "ألبوم مستمر"


def test_large_dataset(client, db_session):
    """اختبار مع كمية كبيرة من البيانات"""
    
    # إضافة 100 أغنية
    for i in range(100):
        song = Song(
            title=f"أغنية {i+1}",
            artist=f"فنان {i+1}",
            audio_url=f"https://example.com/song{i+1}.mp3"
        )
        db_session.add(song)
    
    db_session.commit()
    
    # الحصول على جميع الأغاني
    response = client.get("/api/songs")
    assert response.status_code == 200
    songs = response.json()
    assert len(songs) == 100
    
    # التحقق من العنوان الأول والأخير
    assert songs[0]["title"] == "أغنية 1"
    assert songs[99]["title"] == "أغنية 100"


def test_arabic_content(client, db_session):
    """اختبار المحتوى العربي"""
    
    album = Album(
        title="ألبوم عربي جميل جداً",
        artist="الفنان العربي",
        release_date="2024-05-24",
        description="هذا وصف عربي جميل يحتوي على حروف عربية"
    )
    db_session.add(album)
    db_session.commit()
    
    response = client.get(f"/api/albums/{album.id}")
    assert response.status_code == 200
    data = response.json()
    assert "عربي" in data["title"]
    assert "العربي" in data["artist"]
    assert "عربي" in data["description"]


def test_special_characters_in_content(client, db_session):
    """اختبار الأحرف الخاصة في المحتوى"""
    
    interview = Interview(
        title='لقاء بعنوان "مميز" و خاص!',
        guest_name="الضيف [الشهير]",
        video_url="https://youtube.com/watch?v=test&v=special",
        transcript='كلام يحتوي على "علامات" و (أقواس)'
    )
    db_session.add(interview)
    db_session.commit()
    
    response = client.get(f"/api/interviews/{interview.id}")
    assert response.status_code == 200
    data = response.json()
    assert '"مميز"' in data["title"]
    assert "[الشهير]" in data["guest_name"]

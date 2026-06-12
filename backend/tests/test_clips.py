import pytest
from app.models import Clip


def test_get_empty_clips(client):
    """اختبار الحصول على كليبات فارغة"""
    response = client.get("/api/clips")
    assert response.status_code == 200
    assert response.json() == []


def test_create_clip(client, db_session):
    """اختبار إنشاء كليب"""
    clip = Clip(
        title="كليب جميل",
        video_url="https://youtube.com/watch?v=test",
        thumbnail="https://example.com/thumb.jpg",
        description="وصف الكليب",
        duration="4:30",
        release_date="2024-05-24"
    )
    db_session.add(clip)
    db_session.commit()
    
    response = client.get("/api/clips")
    assert response.status_code == 200
    clips = response.json()
    assert len(clips) == 1
    assert clips[0]["title"] == "كليب جميل"


def test_get_clip_by_id(client, db_session):
    """اختبار الحصول على كليب محدد"""
    clip = Clip(
        title="كليب للاختبار",
        video_url="https://youtube.com/watch?v=test"
    )
    db_session.add(clip)
    db_session.commit()
    
    response = client.get(f"/api/clips/{clip.id}")
    assert response.status_code == 200
    data = response.json()
    assert data["title"] == "كليب للاختبار"


def test_get_clip_not_found(client):
    """اختبار الحصول على كليب غير موجود"""
    response = client.get("/api/clips/999")
    assert response.status_code == 404


def test_clip_with_youtube_url(client, db_session):
    """اختبار كليب مع رابط يوتيوب"""
    clip = Clip(
        title="كليب من يوتيوب",
        video_url="https://www.youtube.com/watch?v=dQw4w9WgXcQ",
        description="كليب محبوب"
    )
    db_session.add(clip)
    db_session.commit()
    
    response = client.get(f"/api/clips/{clip.id}")
    assert response.status_code == 200
    data = response.json()
    assert "youtube.com" in data["video_url"]


def test_multiple_clips(client, db_session):
    """اختبار عدة كليبات"""
    clips_data = [
        {"title": "كليب 1", "video_url": "https://youtube.com/watch?v=1"},
        {"title": "كليب 2", "video_url": "https://youtube.com/watch?v=2"},
        {"title": "كليب 3", "video_url": "https://youtube.com/watch?v=3"},
    ]
    
    for data in clips_data:
        clip = Clip(**data)
        db_session.add(clip)
    db_session.commit()
    
    response = client.get("/api/clips")
    assert response.status_code == 200
    clips = response.json()
    assert len(clips) == 3

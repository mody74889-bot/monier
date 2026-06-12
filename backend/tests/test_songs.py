import pytest
from app.models import Song


def test_get_empty_songs(client):
    """اختبار الحصول على أغاني فارغة"""
    response = client.get("/api/songs")
    assert response.status_code == 200
    assert response.json() == []


def test_create_song(client, db_session):
    """اختبار إنشاء أغنية"""
    song = Song(
        title="أغنية جميلة",
        artist="الفنان",
        release_date="2024-05-24",
        audio_url="https://example.com/song.mp3",
        cover_image="https://example.com/cover.jpg",
        lyrics="كلمات الأغنية",
        duration="3:45"
    )
    db_session.add(song)
    db_session.commit()
    
    response = client.get("/api/songs")
    assert response.status_code == 200
    songs = response.json()
    assert len(songs) == 1
    assert songs[0]["title"] == "أغنية جميلة"


def test_get_song_by_id(client, db_session):
    """اختبار الحصول على أغنية محددة"""
    song = Song(
        title="أغنية للاختبار",
        artist="فنان اختبار",
        audio_url="https://example.com/test.mp3"
    )
    db_session.add(song)
    db_session.commit()
    
    response = client.get(f"/api/songs/{song.id}")
    assert response.status_code == 200
    data = response.json()
    assert data["title"] == "أغنية للاختبار"


def test_get_song_not_found(client):
    """اختبار الحصول على أغنية غير موجودة"""
    response = client.get("/api/songs/999")
    assert response.status_code == 404


def test_song_with_lyrics(client, db_session):
    """اختبار أغنية مع كلمات"""
    lyrics = """
    يا أجمل يا أجمل
    يا ليل قل لي ما بك
    """
    
    song = Song(
        title="أغنية مع كلمات",
        artist="الفنان",
        audio_url="https://example.com/song.mp3",
        lyrics=lyrics
    )
    db_session.add(song)
    db_session.commit()
    
    response = client.get(f"/api/songs/{song.id}")
    assert response.status_code == 200
    data = response.json()
    assert data["lyrics"] == lyrics


def test_multiple_songs(client, db_session):
    """اختبار عدة أغاني"""
    songs_data = [
        {"title": "أغنية 1", "artist": "فنان", "audio_url": "http://example.com/1.mp3"},
        {"title": "أغنية 2", "artist": "فنان", "audio_url": "http://example.com/2.mp3"},
        {"title": "أغنية 3", "artist": "فنان", "audio_url": "http://example.com/3.mp3"},
    ]
    
    for data in songs_data:
        song = Song(**data)
        db_session.add(song)
    db_session.commit()
    
    response = client.get("/api/songs")
    assert response.status_code == 200
    songs = response.json()
    assert len(songs) == 3

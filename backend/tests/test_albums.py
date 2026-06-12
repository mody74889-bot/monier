import pytest
from app.models import Album


def test_get_empty_albums(client):
    """اختبار الحصول على ألبومات فارغة"""
    response = client.get("/api/albums")
    assert response.status_code == 200
    assert response.json() == []


def test_create_album_via_db(client, db_session):
    """اختبار إنشاء ألبوم عبر قاعدة البيانات"""
    from app.models import Album
    
    album = Album(
        title="ألبوم جديد",
        artist="الفنان",
        release_date="2024-05-24",
        description="وصف الألبوم"
    )
    db_session.add(album)
    db_session.commit()
    
    # التحقق من الحصول عليه عبر API
    response = client.get("/api/albums")
    assert response.status_code == 200
    albums = response.json()
    assert len(albums) == 1
    assert albums[0]["title"] == "ألبوم جديد"
    assert albums[0]["artist"] == "الفنان"


def test_get_album_by_id(client, db_session):
    """اختبار الحصول على ألبوم محدد"""
    album = Album(
        title="ألبوم للاختبار",
        artist="اختبار الفنان",
        release_date="2024-05-24"
    )
    db_session.add(album)
    db_session.commit()
    
    album_id = album.id
    
    # الحصول على الألبوم
    response = client.get(f"/api/albums/{album_id}")
    assert response.status_code == 200
    data = response.json()
    assert data["title"] == "ألبوم للاختبار"


def test_get_album_not_found(client):
    """اختبار الحصول على ألبوم غير موجود"""
    response = client.get("/api/albums/999")
    assert response.status_code == 404
    assert "not found" in response.json()["detail"].lower()


def test_multiple_albums(client, db_session):
    """اختبار عدة ألبومات"""
    albums_data = [
        {"title": "ألبوم 1", "artist": "فنان 1"},
        {"title": "ألبوم 2", "artist": "فنان 2"},
        {"title": "ألبوم 3", "artist": "فنان 3"},
    ]
    
    for data in albums_data:
        album = Album(**data)
        db_session.add(album)
    db_session.commit()
    
    response = client.get("/api/albums")
    assert response.status_code == 200
    albums = response.json()
    assert len(albums) == 3
    assert albums[0]["title"] == "ألبوم 1"
    assert albums[1]["title"] == "ألبوم 2"
    assert albums[2]["title"] == "ألبوم 3"

import pytest
from app.models import Photo


def test_get_empty_photos(client):
    """اختبار الحصول على صور فارغة"""
    response = client.get("/api/photos")
    assert response.status_code == 200
    assert response.json() == []


def test_create_photo_via_db(client, db_session):
    """اختبار إنشاء صورة"""
    photo = Photo(
        title="صورة جديدة",
        image_url="https://example.com/photo.jpg",
        date_taken="2024-05-24",
        description="وصف الصورة"
    )
    db_session.add(photo)
    db_session.commit()
    
    response = client.get("/api/photos")
    assert response.status_code == 200
    photos = response.json()
    assert len(photos) == 1
    assert photos[0]["title"] == "صورة جديدة"


def test_get_photo_by_id(client, db_session):
    """اختبار الحصول على صورة محددة"""
    photo = Photo(
        title="صورة للاختبار",
        image_url="https://example.com/test.jpg"
    )
    db_session.add(photo)
    db_session.commit()
    
    photo_id = photo.id
    
    response = client.get(f"/api/photos/{photo_id}")
    assert response.status_code == 200
    data = response.json()
    assert data["title"] == "صورة للاختبار"


def test_get_photo_not_found(client):
    """اختبار الحصول على صورة غير موجودة"""
    response = client.get("/api/photos/999")
    assert response.status_code == 404


def test_multiple_photos(client, db_session):
    """اختبار عدة صور"""
    photos_data = [
        {"title": "صورة 1", "image_url": "http://example.com/1.jpg"},
        {"title": "صورة 2", "image_url": "http://example.com/2.jpg"},
        {"title": "صورة 3", "image_url": "http://example.com/3.jpg"},
    ]
    
    for data in photos_data:
        photo = Photo(**data)
        db_session.add(photo)
    db_session.commit()
    
    response = client.get("/api/photos")
    assert response.status_code == 200
    photos = response.json()
    assert len(photos) == 3

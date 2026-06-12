import pytest
from app.models import Biography


def test_get_biography(client):
    """اختبار الحصول على السيرة الذاتية"""
    response = client.get("/api/biography")
    assert response.status_code == 200
    assert response.json() == []


def test_create_biography_item(client, db_session):
    """اختبار إنشاء جزء من السيرة"""
    bio_item = Biography(
        title="البدايات",
        content="نشأ الفنان في بيئة فنية منذ الصغر",
        order=1
    )
    db_session.add(bio_item)
    db_session.commit()
    
    response = client.get("/api/biography")
    assert response.status_code == 200
    biography = response.json()
    assert len(biography) == 1
    assert biography[0]["title"] == "البدايات"


def test_biography_ordered(client, db_session):
    """اختبار ترتيب السيرة الذاتية"""
    bio_items = [
        {"title": "البدايات", "content": "المرحلة الأولى", "order": 1},
        {"title": "الصعود", "content": "مرحلة النجاح", "order": 2},
        {"title": "القمة", "content": "أيام المجد", "order": 3},
    ]
    
    for item in bio_items:
        bio = Biography(**item)
        db_session.add(bio)
    db_session.commit()
    
    response = client.get("/api/biography")
    assert response.status_code == 200
    biography = response.json()
    assert len(biography) == 3
    assert biography[0]["order"] == 1
    assert biography[1]["order"] == 2
    assert biography[2]["order"] == 3


def test_get_biography_item_by_id(client, db_session):
    """اختبار الحصول على جزء من السيرة"""
    bio = Biography(
        title="جزء من السيرة",
        content="محتوى الجزء",
        image_url="https://example.com/image.jpg"
    )
    db_session.add(bio)
    db_session.commit()
    
    response = client.get(f"/api/biography/{bio.id}")
    assert response.status_code == 200
    data = response.json()
    assert data["title"] == "جزء من السيرة"
    assert data["image_url"] == "https://example.com/image.jpg"

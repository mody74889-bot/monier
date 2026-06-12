import pytest
from app.models import Interview


def test_get_empty_interviews(client):
    """اختبار الحصول على لقاءات فارغة"""
    response = client.get("/api/interviews")
    assert response.status_code == 200
    assert response.json() == []


def test_create_interview_via_db(client, db_session):
    """اختبار إنشاء لقاء"""
    interview = Interview(
        title="لقاء شيق",
        guest_name="الضيف",
        date="2024-05-24",
        video_url="https://youtube.com/watch?v=test",
        transcript="نص اللقاء",
        duration="45:30"
    )
    db_session.add(interview)
    db_session.commit()
    
    response = client.get("/api/interviews")
    assert response.status_code == 200
    interviews = response.json()
    assert len(interviews) == 1
    assert interviews[0]["title"] == "لقاء شيق"
    assert interviews[0]["guest_name"] == "الضيف"


def test_get_interview_by_id(client, db_session):
    """اختبار الحصول على لقاء محدد"""
    interview = Interview(
        title="لقاء للاختبار",
        guest_name="اختبار الضيف",
        video_url="https://youtube.com/watch?v=test"
    )
    db_session.add(interview)
    db_session.commit()
    
    interview_id = interview.id
    
    response = client.get(f"/api/interviews/{interview_id}")
    assert response.status_code == 200
    data = response.json()
    assert data["title"] == "لقاء للاختبار"
    assert data["guest_name"] == "اختبار الضيف"


def test_get_interview_not_found(client):
    """اختبار الحصول على لقاء غير موجود"""
    response = client.get("/api/interviews/999")
    assert response.status_code == 404


def test_interview_with_transcript(client, db_session):
    """اختبار لقاء مع نص"""
    transcript_text = "هذا نص اللقاء الكامل مع جميع التفاصيل والمعلومات"
    
    interview = Interview(
        title="لقاء مع نص",
        guest_name="الضيف",
        video_url="https://youtube.com/watch?v=test",
        transcript=transcript_text
    )
    db_session.add(interview)
    db_session.commit()
    
    response = client.get(f"/api/interviews/{interview.id}")
    assert response.status_code == 200
    data = response.json()
    assert data["transcript"] == transcript_text

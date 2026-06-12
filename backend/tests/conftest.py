import pytest
from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker
from fastapi.testclient import TestClient
import os
import tempfile
import sys

# إضافة مسار التطبيق
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from app.main import app
from app.models import Base
from app.database import get_db

# إنشاء قاعدة بيانات مؤقتة للاختبارات
@pytest.fixture(scope="function")
def test_db():
    """إنشاء قاعدة بيانات للاختبار"""
    db_fd, db_path = tempfile.mkstemp()
    
    # استخدام SQLite للاختبارات (أسرع من PostgreSQL)
    SQLALCHEMY_DATABASE_URL = f"sqlite:///{db_path}"
    
    engine = create_engine(
        SQLALCHEMY_DATABASE_URL, 
        connect_args={"check_same_thread": False}
    )
    
    TestingSessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)
    
    # إنشاء الجداول
    Base.metadata.create_all(bind=engine)
    
    def override_get_db():
        try:
            db = TestingSessionLocal()
            yield db
        finally:
            db.close()
    
    app.dependency_overrides[get_db] = override_get_db
    
    # إنشاء session للاختبارات
    db_session = TestingSessionLocal()
    
    yield db_session
    
    # تنظيف
    db_session.close()
    os.close(db_fd)
    os.unlink(db_path)
    app.dependency_overrides.clear()


@pytest.fixture
def db(test_db):
    """إنشاء عميل قاعدة البيانات"""
    return test_db


@pytest.fixture
def client(test_db):
    """إنشاء عميل اختبار"""
    return TestClient(app)

    return TestClient(app)


@pytest.fixture
def db_session(test_db):
    """جلسة قاعدة البيانات للاختبار"""
    from sqlalchemy.orm import sessionmaker
    
    TestingSessionLocal = sessionmaker(bind=test_db)
    db = TestingSessionLocal()
    yield db
    db.close()

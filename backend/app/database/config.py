from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker
from sqlalchemy.exc import OperationalError
from pydantic_settings import BaseSettings
import os

class Settings(BaseSettings):
    DATABASE_URL: str = os.getenv(
        "DATABASE_URL",
        "postgresql://postgres:postgres@localhost:5432/monir_db"
    )
    SECRET_KEY: str = os.getenv("SECRET_KEY", "your-secret-key-change-in-production")
    DEBUG: bool = os.getenv("DEBUG", "True").lower() == "true"
    UPLOAD_DIR: str = os.getenv("UPLOAD_DIR", "uploads")

    # Support Pydantic v2 settings config
    model_config = {
        "extra": "ignore",
        "env_file": ".env"
    }


settings = Settings()

def get_workspace_root():
    path = os.path.abspath(__file__)
    for _ in range(10):
        if os.path.basename(path).lower() == 'monir':
            return path
        parent = os.path.dirname(path)
        if parent == path:
            break
        path = parent
    return r"C:\Users\ghali\Desktop\monir"

db_url = settings.DATABASE_URL
engine = None

# Try PostgreSQL connection, fall back to SQLite if it fails
if db_url.startswith("postgresql"):
    try:
        temp_engine = create_engine(db_url, pool_pre_ping=True)
        with temp_engine.connect() as conn:
            pass
        engine = temp_engine
        print("[SUCCESS] Backend connected to PostgreSQL successfully.")
    except Exception as e:
        print("[WARNING] PostgreSQL connection failed. Falling back to SQLite...")
        workspace_root = get_workspace_root()
        sqlite_path = os.path.join(workspace_root, "monir_db.sqlite")
        db_url = f"sqlite:///{sqlite_path}"

if engine is None:
    connect_args = {"check_same_thread": False} if db_url.startswith("sqlite") else {}
    engine = create_engine(
        db_url,
        connect_args=connect_args,
        echo=settings.DEBUG
    )
    print(f"[INFO] Backend initialized using database at: {db_url}")

# إنشاء جلسة قاعدة البيانات
SessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)


def get_db():
    """دالة للحصول على جلسة قاعدة البيانات"""
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()


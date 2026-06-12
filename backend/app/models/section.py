from sqlalchemy import Column, Integer, String, Text, DateTime, ForeignKey, func
from sqlalchemy.orm import relationship
from sqlalchemy.ext.declarative import declarative_base

Base = declarative_base()


class Section(Base):
    """قاعدة بيانات الأقسام الستة"""
    __tablename__ = "sections"

    id = Column(Integer, primary_key=True, index=True)
    title = Column(String(255), unique=True, index=True, nullable=False)
    section_type = Column(String(50), nullable=False)
    description = Column(Text)
    icon_name = Column(String(100))
    room_tint = Column(String(10))
    created_at = Column(DateTime, server_default=func.now())
    updated_at = Column(DateTime, server_default=func.now(), onupdate=func.now())


class Album(Base):
    """ألبومات الموسيقى"""
    __tablename__ = "albums"

    id = Column(Integer, primary_key=True, index=True)
    title = Column(String(255), nullable=False)
    artist = Column(String(255), default="محمد منير")
    release_date = Column(String(50))
    year = Column(String(10))
    cover_image = Column(String(500))
    description = Column(Text)
    youtube_url = Column(String(500))
    created_at = Column(DateTime, server_default=func.now())

    # علاقة بالأغاني
    songs = relationship("AlbumSong", back_populates="album", cascade="all, delete-orphan")


class AlbumSong(Base):
    """أغاني الألبومات"""
    __tablename__ = "album_songs"

    id = Column(Integer, primary_key=True, index=True)
    album_id = Column(Integer, ForeignKey("albums.id", ondelete="CASCADE"), nullable=False)
    title = Column(String(255), nullable=False)
    track_number = Column(Integer)
    duration = Column(String(20))
    lyrics = Column(Text)
    meaning = Column(Text)  # شرح معاني الكلمات
    youtube_url = Column(String(500))
    created_at = Column(DateTime, server_default=func.now())

    # علاقة بالألبوم
    album = relationship("Album", back_populates="songs")


class Photo(Base):
    """الصور"""
    __tablename__ = "photos"

    id = Column(Integer, primary_key=True, index=True)
    title = Column(String(255))
    image_url = Column(String(500), nullable=False)
    occasion = Column(String(255))  # المناسبة
    date_taken = Column(String(50))
    year = Column(String(10))
    description = Column(Text)
    created_at = Column(DateTime, server_default=func.now())


class Interview(Base):
    """اللقاءات"""
    __tablename__ = "interviews"

    id = Column(Integer, primary_key=True, index=True)
    title = Column(String(255), nullable=False)
    guest_name = Column(String(255))
    date = Column(String(50))
    year = Column(String(10))
    youtube_url = Column(String(500))  # رابط يوتيوب
    video_url = Column(String(500))    # رابط فيديو عام
    transcript = Column(Text)          # نص اللقاء / المحتوى
    duration = Column(String(20))
    created_at = Column(DateTime, server_default=func.now())


class Biography(Base):
    """السيرة الذاتية"""
    __tablename__ = "biography"

    id = Column(Integer, primary_key=True, index=True)
    title = Column(String(255), nullable=False)
    life_stage = Column(String(255))   # مرحلة الحياة (طفولة، شباب، نضج...)
    content = Column(Text, nullable=False)
    image_url = Column(String(500))
    year_from = Column(String(10))     # من سنة
    year_to = Column(String(10))       # إلى سنة
    order = Column(Integer)
    created_at = Column(DateTime, server_default=func.now())
    updated_at = Column(DateTime, server_default=func.now(), onupdate=func.now())


class Song(Base):
    """الأغاني المنفردة"""
    __tablename__ = "songs"

    id = Column(Integer, primary_key=True, index=True)
    title = Column(String(255), nullable=False)
    artist = Column(String(255), default="محمد منير")
    release_date = Column(String(50))
    year = Column(String(10))
    audio_url = Column(String(500))
    youtube_url = Column(String(500))  # رابط يوتيوب
    cover_image = Column(String(500))
    lyrics = Column(Text)
    meaning = Column(Text)             # شرح معاني الكلمات
    duration = Column(String(20))
    created_at = Column(DateTime, server_default=func.now())


class Clip(Base):
    """كليبات الفيديو"""
    __tablename__ = "clips"

    id = Column(Integer, primary_key=True, index=True)
    title = Column(String(255), nullable=False)
    youtube_url = Column(String(500))  # رابط يوتيوب
    video_url = Column(String(500))    # رابط فيديو عام
    thumbnail = Column(String(500))
    description = Column(Text)
    duration = Column(String(20))
    release_date = Column(String(50))
    year = Column(String(10))
    created_at = Column(DateTime, server_default=func.now())

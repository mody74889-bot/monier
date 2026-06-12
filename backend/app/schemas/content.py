from pydantic import BaseModel
from typing import Optional, List
from datetime import datetime


# ─── Album Song ───────────────────────────────────────────────────────────────
class AlbumSongBase(BaseModel):
    title: str
    track_number: Optional[int] = None
    duration: Optional[str] = None
    lyrics: Optional[str] = None
    meaning: Optional[str] = None
    youtube_url: Optional[str] = None

class AlbumSongCreate(AlbumSongBase):
    album_id: int

class AlbumSongSchema(AlbumSongBase):
    id: int
    album_id: int

    class Config:
        from_attributes = True


# ─── Album ────────────────────────────────────────────────────────────────────
class AlbumBase(BaseModel):
    title: str
    artist: Optional[str] = "محمد منير"
    release_date: Optional[str] = None
    year: Optional[str] = None
    cover_image: Optional[str] = None
    description: Optional[str] = None
    youtube_url: Optional[str] = None

class AlbumCreate(AlbumBase):
    pass

class AlbumSchema(AlbumBase):
    id: int
    songs: List[AlbumSongSchema] = []

    class Config:
        from_attributes = True


# ─── Photo ────────────────────────────────────────────────────────────────────
class PhotoBase(BaseModel):
    title: Optional[str] = None
    image_url: str
    occasion: Optional[str] = None
    date_taken: Optional[str] = None
    year: Optional[str] = None
    description: Optional[str] = None

class PhotoCreate(PhotoBase):
    pass

class PhotoSchema(PhotoBase):
    id: int

    class Config:
        from_attributes = True


# ─── Interview ────────────────────────────────────────────────────────────────
class InterviewBase(BaseModel):
    title: str
    guest_name: Optional[str] = None
    date: Optional[str] = None
    year: Optional[str] = None
    youtube_url: Optional[str] = None
    video_url: Optional[str] = None
    transcript: Optional[str] = None
    duration: Optional[str] = None

class InterviewCreate(InterviewBase):
    pass

class InterviewSchema(InterviewBase):
    id: int

    class Config:
        from_attributes = True


# ─── Biography ────────────────────────────────────────────────────────────────
class BiographyBase(BaseModel):
    title: str
    life_stage: Optional[str] = None
    content: str
    image_url: Optional[str] = None
    year_from: Optional[str] = None
    year_to: Optional[str] = None
    order: Optional[int] = None

class BiographyCreate(BiographyBase):
    pass

class BiographySchema(BiographyBase):
    id: int

    class Config:
        from_attributes = True


# ─── Song ─────────────────────────────────────────────────────────────────────
class SongBase(BaseModel):
    title: str
    artist: Optional[str] = "محمد منير"
    release_date: Optional[str] = None
    year: Optional[str] = None
    audio_url: Optional[str] = None
    youtube_url: Optional[str] = None
    cover_image: Optional[str] = None
    lyrics: Optional[str] = None
    meaning: Optional[str] = None
    duration: Optional[str] = None

class SongCreate(SongBase):
    pass

class SongSchema(SongBase):
    id: int

    class Config:
        from_attributes = True


# ─── Clip ─────────────────────────────────────────────────────────────────────
class ClipBase(BaseModel):
    title: str
    youtube_url: Optional[str] = None
    video_url: Optional[str] = None
    thumbnail: Optional[str] = None
    description: Optional[str] = None
    duration: Optional[str] = None
    release_date: Optional[str] = None
    year: Optional[str] = None

class ClipCreate(ClipBase):
    pass

class ClipSchema(ClipBase):
    id: int

    class Config:
        from_attributes = True


# ─── Section ──────────────────────────────────────────────────────────────────
class SectionBase(BaseModel):
    title: str
    section_type: str
    description: Optional[str] = None
    icon_name: Optional[str] = None
    room_tint: Optional[str] = None

class SectionCreate(SectionBase):
    pass

class SectionSchema(SectionBase):
    id: int

    class Config:
        from_attributes = True

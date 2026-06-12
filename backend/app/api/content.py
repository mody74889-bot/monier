from fastapi import APIRouter, Depends, HTTPException, Query
from sqlalchemy.orm import Session
from typing import List
from app.database import get_db
from app.models import Album, AlbumSong, Photo, Interview, Biography, Song, Clip, Section
from app.schemas import (
    AlbumSchema, AlbumCreate,
    AlbumSongSchema, AlbumSongCreate,
    PhotoSchema, PhotoCreate,
    InterviewSchema, InterviewCreate,
    BiographySchema, BiographyCreate,
    SongSchema, SongCreate,
    ClipSchema, ClipCreate,
    SectionSchema, SectionCreate,
)

router = APIRouter()

# ======================= Sections =======================

@router.get("/sections", response_model=List[SectionSchema])
async def get_all_sections(db: Session = Depends(get_db)):
    return db.query(Section).all()

@router.post("/sections", response_model=SectionSchema)
async def create_section(section: SectionCreate, db: Session = Depends(get_db)):
    db_section = Section(**section.dict())
    db.add(db_section)
    db.commit()
    db.refresh(db_section)
    return db_section

@router.put("/sections/{section_id}", response_model=SectionSchema)
async def update_section(section_id: int, section: SectionCreate, db: Session = Depends(get_db)):
    db_section = db.query(Section).filter(Section.id == section_id).first()
    if not db_section:
        raise HTTPException(status_code=404, detail="Section not found")
    for key, value in section.dict().items():
        setattr(db_section, key, value)
    db.commit()
    db.refresh(db_section)
    return db_section

@router.delete("/sections/{section_id}")
async def delete_section(section_id: int, db: Session = Depends(get_db)):
    db_section = db.query(Section).filter(Section.id == section_id).first()
    if not db_section:
        raise HTTPException(status_code=404, detail="Section not found")
    db.delete(db_section)
    db.commit()
    return {"message": "Section deleted successfully"}


# ======================= Albums =======================

@router.get("/albums", response_model=List[AlbumSchema])
async def get_albums(
    skip: int = Query(0, ge=0),
    limit: int = Query(100, ge=1),
    db: Session = Depends(get_db)
):
    return db.query(Album).offset(skip).limit(limit).all()

@router.get("/albums/{album_id}", response_model=AlbumSchema)
async def get_album(album_id: int, db: Session = Depends(get_db)):
    album = db.query(Album).filter(Album.id == album_id).first()
    if not album:
        raise HTTPException(status_code=404, detail="Album not found")
    return album

@router.post("/albums", response_model=AlbumSchema)
async def create_album(album: AlbumCreate, db: Session = Depends(get_db)):
    db_album = Album(**album.dict())
    db.add(db_album)
    db.commit()
    db.refresh(db_album)
    return db_album

@router.put("/albums/{album_id}", response_model=AlbumSchema)
async def update_album(album_id: int, album: AlbumCreate, db: Session = Depends(get_db)):
    db_album = db.query(Album).filter(Album.id == album_id).first()
    if not db_album:
        raise HTTPException(status_code=404, detail="Album not found")
    for key, value in album.dict(exclude_unset=True).items():
        setattr(db_album, key, value)
    db.commit()
    db.refresh(db_album)
    return db_album

@router.delete("/albums/{album_id}")
async def delete_album(album_id: int, db: Session = Depends(get_db)):
    db_album = db.query(Album).filter(Album.id == album_id).first()
    if not db_album:
        raise HTTPException(status_code=404, detail="Album not found")
    db.delete(db_album)
    db.commit()
    return {"message": "Album deleted successfully"}


# ======================= Album Songs =======================

@router.get("/albums/{album_id}/songs", response_model=List[AlbumSongSchema])
async def get_album_songs(album_id: int, db: Session = Depends(get_db)):
    album = db.query(Album).filter(Album.id == album_id).first()
    if not album:
        raise HTTPException(status_code=404, detail="Album not found")
    return db.query(AlbumSong).filter(AlbumSong.album_id == album_id).order_by(AlbumSong.track_number).all()

@router.post("/albums/{album_id}/songs", response_model=AlbumSongSchema)
async def create_album_song(album_id: int, song: AlbumSongCreate, db: Session = Depends(get_db)):
    album = db.query(Album).filter(Album.id == album_id).first()
    if not album:
        raise HTTPException(status_code=404, detail="Album not found")
    data = song.dict()
    data["album_id"] = album_id
    db_song = AlbumSong(**data)
    db.add(db_song)
    db.commit()
    db.refresh(db_song)
    return db_song

@router.put("/album-songs/{song_id}", response_model=AlbumSongSchema)
async def update_album_song(song_id: int, song: AlbumSongCreate, db: Session = Depends(get_db)):
    db_song = db.query(AlbumSong).filter(AlbumSong.id == song_id).first()
    if not db_song:
        raise HTTPException(status_code=404, detail="Song not found")
    for key, value in song.dict(exclude_unset=True).items():
        setattr(db_song, key, value)
    db.commit()
    db.refresh(db_song)
    return db_song

@router.delete("/album-songs/{song_id}")
async def delete_album_song(song_id: int, db: Session = Depends(get_db)):
    db_song = db.query(AlbumSong).filter(AlbumSong.id == song_id).first()
    if not db_song:
        raise HTTPException(status_code=404, detail="Song not found")
    db.delete(db_song)
    db.commit()
    return {"message": "Song deleted successfully"}


# ======================= Photos =======================

@router.get("/photos", response_model=List[PhotoSchema])
async def get_photos(skip: int = Query(0, ge=0), limit: int = Query(100, ge=1), db: Session = Depends(get_db)):
    return db.query(Photo).offset(skip).limit(limit).all()

@router.get("/photos/{photo_id}", response_model=PhotoSchema)
async def get_photo(photo_id: int, db: Session = Depends(get_db)):
    photo = db.query(Photo).filter(Photo.id == photo_id).first()
    if not photo:
        raise HTTPException(status_code=404, detail="Photo not found")
    return photo

@router.post("/photos", response_model=PhotoSchema)
async def create_photo(photo: PhotoCreate, db: Session = Depends(get_db)):
    db_photo = Photo(**photo.dict())
    db.add(db_photo)
    db.commit()
    db.refresh(db_photo)
    return db_photo

@router.put("/photos/{photo_id}", response_model=PhotoSchema)
async def update_photo(photo_id: int, photo: PhotoCreate, db: Session = Depends(get_db)):
    db_photo = db.query(Photo).filter(Photo.id == photo_id).first()
    if not db_photo:
        raise HTTPException(status_code=404, detail="Photo not found")
    for key, value in photo.dict(exclude_unset=True).items():
        setattr(db_photo, key, value)
    db.commit()
    db.refresh(db_photo)
    return db_photo

@router.delete("/photos/{photo_id}")
async def delete_photo(photo_id: int, db: Session = Depends(get_db)):
    db_photo = db.query(Photo).filter(Photo.id == photo_id).first()
    if not db_photo:
        raise HTTPException(status_code=404, detail="Photo not found")
    db.delete(db_photo)
    db.commit()
    return {"message": "Photo deleted successfully"}


# ======================= Interviews =======================

@router.get("/interviews", response_model=List[InterviewSchema])
async def get_interviews(skip: int = Query(0, ge=0), limit: int = Query(100, ge=1), db: Session = Depends(get_db)):
    return db.query(Interview).offset(skip).limit(limit).all()

@router.get("/interviews/{interview_id}", response_model=InterviewSchema)
async def get_interview(interview_id: int, db: Session = Depends(get_db)):
    interview = db.query(Interview).filter(Interview.id == interview_id).first()
    if not interview:
        raise HTTPException(status_code=404, detail="Interview not found")
    return interview

@router.post("/interviews", response_model=InterviewSchema)
async def create_interview(interview: InterviewCreate, db: Session = Depends(get_db)):
    db_interview = Interview(**interview.dict())
    db.add(db_interview)
    db.commit()
    db.refresh(db_interview)
    return db_interview

@router.put("/interviews/{interview_id}", response_model=InterviewSchema)
async def update_interview(interview_id: int, interview: InterviewCreate, db: Session = Depends(get_db)):
    db_interview = db.query(Interview).filter(Interview.id == interview_id).first()
    if not db_interview:
        raise HTTPException(status_code=404, detail="Interview not found")
    for key, value in interview.dict(exclude_unset=True).items():
        setattr(db_interview, key, value)
    db.commit()
    db.refresh(db_interview)
    return db_interview

@router.delete("/interviews/{interview_id}")
async def delete_interview(interview_id: int, db: Session = Depends(get_db)):
    db_interview = db.query(Interview).filter(Interview.id == interview_id).first()
    if not db_interview:
        raise HTTPException(status_code=404, detail="Interview not found")
    db.delete(db_interview)
    db.commit()
    return {"message": "Interview deleted successfully"}


# ======================= Biography =======================

@router.get("/biography", response_model=List[BiographySchema])
async def get_biography(skip: int = Query(0, ge=0), limit: int = Query(100, ge=1), db: Session = Depends(get_db)):
    return db.query(Biography).order_by(Biography.order).offset(skip).limit(limit).all()

@router.get("/biography/{bio_id}", response_model=BiographySchema)
async def get_bio_item(bio_id: int, db: Session = Depends(get_db)):
    bio = db.query(Biography).filter(Biography.id == bio_id).first()
    if not bio:
        raise HTTPException(status_code=404, detail="Biography not found")
    return bio

@router.post("/biography", response_model=BiographySchema)
async def create_bio_item(biography: BiographyCreate, db: Session = Depends(get_db)):
    db_bio = Biography(**biography.dict())
    db.add(db_bio)
    db.commit()
    db.refresh(db_bio)
    return db_bio

@router.put("/biography/{bio_id}", response_model=BiographySchema)
async def update_bio_item(bio_id: int, biography: BiographyCreate, db: Session = Depends(get_db)):
    db_bio = db.query(Biography).filter(Biography.id == bio_id).first()
    if not db_bio:
        raise HTTPException(status_code=404, detail="Biography not found")
    for key, value in biography.dict(exclude_unset=True).items():
        setattr(db_bio, key, value)
    db.commit()
    db.refresh(db_bio)
    return db_bio

@router.delete("/biography/{bio_id}")
async def delete_bio_item(bio_id: int, db: Session = Depends(get_db)):
    db_bio = db.query(Biography).filter(Biography.id == bio_id).first()
    if not db_bio:
        raise HTTPException(status_code=404, detail="Biography not found")
    db.delete(db_bio)
    db.commit()
    return {"message": "Biography item deleted successfully"}


# ======================= Songs (منفردة) =======================

@router.get("/songs", response_model=List[SongSchema])
async def get_songs(skip: int = Query(0, ge=0), limit: int = Query(100, ge=1), db: Session = Depends(get_db)):
    return db.query(Song).offset(skip).limit(limit).all()

@router.get("/songs/{song_id}", response_model=SongSchema)
async def get_song(song_id: int, db: Session = Depends(get_db)):
    song = db.query(Song).filter(Song.id == song_id).first()
    if not song:
        raise HTTPException(status_code=404, detail="Song not found")
    return song

@router.post("/songs", response_model=SongSchema)
async def create_song(song: SongCreate, db: Session = Depends(get_db)):
    db_song = Song(**song.dict())
    db.add(db_song)
    db.commit()
    db.refresh(db_song)
    return db_song

@router.put("/songs/{song_id}", response_model=SongSchema)
async def update_song(song_id: int, song: SongCreate, db: Session = Depends(get_db)):
    db_song = db.query(Song).filter(Song.id == song_id).first()
    if not db_song:
        raise HTTPException(status_code=404, detail="Song not found")
    for key, value in song.dict(exclude_unset=True).items():
        setattr(db_song, key, value)
    db.commit()
    db.refresh(db_song)
    return db_song

@router.delete("/songs/{song_id}")
async def delete_song(song_id: int, db: Session = Depends(get_db)):
    db_song = db.query(Song).filter(Song.id == song_id).first()
    if not db_song:
        raise HTTPException(status_code=404, detail="Song not found")
    db.delete(db_song)
    db.commit()
    return {"message": "Song deleted successfully"}


# ======================= Clips =======================

@router.get("/clips", response_model=List[ClipSchema])
async def get_clips(skip: int = Query(0, ge=0), limit: int = Query(100, ge=1), db: Session = Depends(get_db)):
    return db.query(Clip).offset(skip).limit(limit).all()

@router.get("/clips/{clip_id}", response_model=ClipSchema)
async def get_clip(clip_id: int, db: Session = Depends(get_db)):
    clip = db.query(Clip).filter(Clip.id == clip_id).first()
    if not clip:
        raise HTTPException(status_code=404, detail="Clip not found")
    return clip

@router.post("/clips", response_model=ClipSchema)
async def create_clip(clip: ClipCreate, db: Session = Depends(get_db)):
    db_clip = Clip(**clip.dict())
    db.add(db_clip)
    db.commit()
    db.refresh(db_clip)
    return db_clip

@router.put("/clips/{clip_id}", response_model=ClipSchema)
async def update_clip(clip_id: int, clip: ClipCreate, db: Session = Depends(get_db)):
    db_clip = db.query(Clip).filter(Clip.id == clip_id).first()
    if not db_clip:
        raise HTTPException(status_code=404, detail="Clip not found")
    for key, value in clip.dict(exclude_unset=True).items():
        setattr(db_clip, key, value)
    db.commit()
    db.refresh(db_clip)
    return db_clip

@router.delete("/clips/{clip_id}")
async def delete_clip(clip_id: int, db: Session = Depends(get_db)):
    db_clip = db.query(Clip).filter(Clip.id == clip_id).first()
    if not db_clip:
        raise HTTPException(status_code=404, detail="Clip not found")
    db.delete(db_clip)
    db.commit()
    return {"message": "Clip deleted successfully"}

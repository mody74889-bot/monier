from fastapi import APIRouter, UploadFile, File, HTTPException
from pathlib import Path
import os
import shutil
from datetime import datetime
import uuid

router = APIRouter()

# إنشاء مجلدات التحميل إذا لم تكن موجودة
UPLOAD_DIR = "uploads"
IMAGES_DIR = f"{UPLOAD_DIR}/images"
AUDIO_DIR = f"{UPLOAD_DIR}/audio"
VIDEO_DIR = f"{UPLOAD_DIR}/videos"

for directory in [IMAGES_DIR, AUDIO_DIR, VIDEO_DIR]:
    Path(directory).mkdir(parents=True, exist_ok=True)


# الأنواع المسموحة
ALLOWED_IMAGE_EXTENSIONS = {".jpg", ".jpeg", ".png", ".gif", ".webp"}
ALLOWED_AUDIO_EXTENSIONS = {".mp3", ".wav", ".m4a", ".aac", ".flac"}
ALLOWED_VIDEO_EXTENSIONS = {".mp4", ".avi", ".mov", ".mkv", ".webm"}

MAX_IMAGE_SIZE = 10 * 1024 * 1024  # 10MB
MAX_AUDIO_SIZE = 100 * 1024 * 1024  # 100MB
MAX_VIDEO_SIZE = 500 * 1024 * 1024  # 500MB


@router.post("/upload/image")
async def upload_image(file: UploadFile = File(...)):
    """رفع صورة"""
    if not file.filename:
        raise HTTPException(status_code=400, detail="No filename provided")
    
    # التحقق من امتداد الملف
    file_extension = Path(file.filename).suffix.lower()
    if file_extension not in ALLOWED_IMAGE_EXTENSIONS:
        raise HTTPException(
            status_code=400, 
            detail=f"Image type not allowed. Allowed types: {', '.join(ALLOWED_IMAGE_EXTENSIONS)}"
        )
    
    try:
        contents = await file.read()
        
        # التحقق من حجم الملف
        if len(contents) > MAX_IMAGE_SIZE:
            raise HTTPException(status_code=400, detail="Image too large (max 10MB)")
        
        # إنشاء اسم ملف فريد
        unique_filename = f"{uuid.uuid4()}{file_extension}"
        file_path = os.path.join(IMAGES_DIR, unique_filename)
        
        # حفظ الملف
        with open(file_path, "wb") as f:
            f.write(contents)
        
        return {
            "filename": unique_filename,
            "url": f"/uploads/images/{unique_filename}",
            "size": len(contents),
            "type": "image"
        }
    
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Upload failed: {str(e)}")


@router.post("/upload/audio")
async def upload_audio(file: UploadFile = File(...)):
    """رفع ملف صوتي"""
    if not file.filename:
        raise HTTPException(status_code=400, detail="No filename provided")
    
    # التحقق من امتداد الملف
    file_extension = Path(file.filename).suffix.lower()
    if file_extension not in ALLOWED_AUDIO_EXTENSIONS:
        raise HTTPException(
            status_code=400, 
            detail=f"Audio type not allowed. Allowed types: {', '.join(ALLOWED_AUDIO_EXTENSIONS)}"
        )
    
    try:
        contents = await file.read()
        
        # التحقق من حجم الملف
        if len(contents) > MAX_AUDIO_SIZE:
            raise HTTPException(status_code=400, detail="Audio file too large (max 100MB)")
        
        # إنشاء اسم ملف فريد
        unique_filename = f"{uuid.uuid4()}{file_extension}"
        file_path = os.path.join(AUDIO_DIR, unique_filename)
        
        # حفظ الملف
        with open(file_path, "wb") as f:
            f.write(contents)
        
        return {
            "filename": unique_filename,
            "url": f"/uploads/audio/{unique_filename}",
            "size": len(contents),
            "type": "audio"
        }
    
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Upload failed: {str(e)}")


@router.post("/upload/video")
async def upload_video(file: UploadFile = File(...)):
    """رفع ملف فيديو"""
    if not file.filename:
        raise HTTPException(status_code=400, detail="No filename provided")
    
    # التحقق من امتداد الملف
    file_extension = Path(file.filename).suffix.lower()
    if file_extension not in ALLOWED_VIDEO_EXTENSIONS:
        raise HTTPException(
            status_code=400, 
            detail=f"Video type not allowed. Allowed types: {', '.join(ALLOWED_VIDEO_EXTENSIONS)}"
        )
    
    try:
        contents = await file.read()
        
        # التحقق من حجم الملف
        if len(contents) > MAX_VIDEO_SIZE:
            raise HTTPException(status_code=400, detail="Video too large (max 500MB)")
        
        # إنشاء اسم ملف فريد
        unique_filename = f"{uuid.uuid4()}{file_extension}"
        file_path = os.path.join(VIDEO_DIR, unique_filename)
        
        # حفظ الملف
        with open(file_path, "wb") as f:
            f.write(contents)
        
        return {
            "filename": unique_filename,
            "url": f"/uploads/videos/{unique_filename}",
            "size": len(contents),
            "type": "video"
        }
    
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Upload failed: {str(e)}")

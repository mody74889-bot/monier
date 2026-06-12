from fastapi import FastAPI, Depends, WebSocket, WebSocketDisconnect
from fastapi.middleware.cors import CORSMiddleware
from fastapi.staticfiles import StaticFiles
from app.models import Base
from app.database import engine, get_db, settings
from app.api.content import router as content_router
from app.api.uploads import router as uploads_router
import os
from pathlib import Path

# إنشاء مجلد uploads إذا لم يكن موجوداً
Path("uploads").mkdir(exist_ok=True)
Path("uploads/images").mkdir(parents=True, exist_ok=True)
Path("uploads/audio").mkdir(parents=True, exist_ok=True)
Path("uploads/videos").mkdir(parents=True, exist_ok=True)

# إنشاء جداول قاعدة البيانات
Base.metadata.create_all(bind=engine)

app = FastAPI(
    title="الكينج API",
    description="Backend API لتطبيق الكينج",
    version="1.0.0"
)

# إضافة CORS middleware
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# إضافة المسارات
app.include_router(content_router, prefix="/api", tags=["content"])
app.include_router(uploads_router, prefix="/api", tags=["uploads"])

# خدمة الملفات الثابتة
try:
    app.mount("/uploads", StaticFiles(directory="uploads"), name="uploads")
except Exception as e:
    print(f"Warning: Could not mount uploads directory: {e}")


@app.get("/")
async def root():
    """الصفحة الرئيسية"""
    return {
        "message": "مرحباً بك في API الكينج",
        "version": "1.0.0",
        "docs": "/docs"
    }


@app.get("/health")
async def health_check(db = Depends(get_db)):
    """فحص صحة الخادم وقاعدة البيانات"""
    try:
        # محاولة استعلام بسيط
        from app.models import Section
        db.query(Section).first()
        return {"status": "healthy", "database": "connected"}
    except Exception as e:
        return {"status": "unhealthy", "error": str(e)}, 500


class ConnectionManager:
    def __init__(self):
        self.active_connections: list[WebSocket] = []

    async def connect(self, websocket: WebSocket):
        await websocket.accept()
        self.active_connections.append(websocket)

    def disconnect(self, websocket: WebSocket):
        if websocket in self.active_connections:
            self.active_connections.remove(websocket)

    async def broadcast(self, message: str):
        for connection in self.active_connections:
            try:
                await connection.send_text(message)
            except Exception:
                pass

manager = ConnectionManager()


@app.websocket("/ws/chat")
async def websocket_chat(websocket: WebSocket):
    await manager.connect(websocket)
    try:
        while True:
            data = await websocket.receive_text()
            await manager.broadcast(data)
    except WebSocketDisconnect:
        manager.disconnect(websocket)
    except Exception:
        manager.disconnect(websocket)


if __name__ == "__main__":
    import uvicorn
    uvicorn.run(
        "main:app",
        host="0.0.0.0",
        port=8000,
        reload=settings.DEBUG
    )

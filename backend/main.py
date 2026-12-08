"""Entry point alternatif. Jalankan dari folder backend: uvicorn main:app --host 0.0.0.0 --port 8000"""
from app import app

__all__ = ["app"]

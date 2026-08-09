@echo off
title Sistem Pemeriksaan BIG — SKVT + Peta Batas Desa
color 0B
cls

echo ============================================================
echo   SISTEM PEMERIKSAAN DOKUMEN BIG
echo   [Pemeriksaan Dokumen SKVT] + [Pemeriksaan Peta]
echo   Versi Terintegrasi — Satu Server, Dua Mode
echo ============================================================
echo.

:: Pindah ke direktori root project
cd /d "%~dp0"

:: Cek Python
python --version >nul 2>&1
if errorlevel 1 (
    echo [ERROR] Python tidak ditemukan. Pastikan Python 3.9+ sudah terinstall.
    pause
    exit /b 1
)

:: Cek apakah server sudah berjalan di port 8008
netstat -ano | findstr ":8008" >nul 2>&1
if not errorlevel 1 (
    echo [INFO] Server sudah berjalan di port 8008.
    echo [INFO] Membuka aplikasi di browser...
    start "" "http://localhost:8008"
    pause
    exit /b 0
)

echo [INFO] Memulai server terintegrasi di port 8008...
echo [INFO] Kedua mode pemeriksaan akan tersedia:
echo         - Pemeriksaan Dokumen SKVT : http://localhost:8008/
echo         - Pemeriksaan Peta         : http://localhost:8008/peta/
echo [INFO] Tekan Ctrl+C untuk menghentikan server.
echo.

:: Buka browser setelah 3 detik
start /b cmd /c "timeout /t 3 /nobreak >nul && start http://localhost:8008"

:: Jalankan server terintegrasi dari direktori backend
cd backend
python -m uvicorn main:app --host 127.0.0.1 --port 8008 --reload --reload-exclude "*.duckdb" --reload-exclude "*.pdf"

pause

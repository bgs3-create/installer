@echo off
:: ============================================================
::  install.bat - Auto Installer Script
::  Menginstal semua file .exe dan .msi di folder yang sama
::  Kompatibel: Windows 7, 8, 10, 11
:: ============================================================

setlocal EnableDelayedExpansion

:: ---- Simpan direktori tempat file .bat ini berada ----
set "SCRIPT_DIR=%~dp0"

:: ---- Cek parameter silent mode ----
set "SILENT=0"
if /i "%~1"=="silent" set "SILENT=1"

:: ============================================================
::  CEK HAK ADMINISTRATOR
:: ============================================================
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo.
    echo  [!] PERINGATAN: Script tidak dijalankan sebagai Administrator^^!
    echo      Beberapa installer mungkin gagal atau memerlukan UAC prompt.
    echo      Disarankan klik kanan pada file .bat ini dan pilih:
    echo      "Run as administrator"
    echo.
    if "!SILENT!"=="0" pause
)

:: ============================================================
::  HEADER TAMPILAN
:: ============================================================
cls
echo ============================================================
echo   AUTO INSTALLER SCRIPT
echo   Folder: !SCRIPT_DIR!
echo ============================================================
echo.

:: ============================================================
::  DETEKSI FILE INSTALLER (.exe dan .msi)
::  FIX: Dua loop terpisah untuk .exe dan .msi
::       agar path dengan spasi tidak bermasalah
:: ============================================================
set "COUNT=0"

echo  [*] Mencari file installer...
echo.

:: -- Loop untuk file .exe --
for %%F in ("!SCRIPT_DIR!*.exe") do (
    if exist "%%~F" (
        set /a COUNT+=1
        echo     [!COUNT!] %%~nxF
        set "FILE_!COUNT!=%%~F"
    )
)

:: -- Loop untuk file .msi --
for %%F in ("!SCRIPT_DIR!*.msi") do (
    if exist "%%~F" (
        set /a COUNT+=1
        echo     [!COUNT!] %%~nxF
        set "FILE_!COUNT!=%%~F"
    )
)

:: ---- Jika tidak ada file ditemukan ----
if !COUNT!==0 (
    echo  [-] Tidak ada file .exe atau .msi yang ditemukan di folder ini.
    echo.
    pause
    exit /b 0
)

echo.
echo  [*] Total installer ditemukan: !COUNT! file
echo.

:: ============================================================
::  KONFIRMASI SEBELUM INSTALASI (kecuali silent mode)
:: ============================================================
if "!SILENT!"=="0" (
    set /p "CONFIRM= Mulai instalasi semua file di atas? (Y/N): "
    if /i "!CONFIRM!" neq "Y" (
        echo.
        echo  [!] Instalasi dibatalkan oleh pengguna.
        echo.
        pause
        exit /b 0
    )
)

echo.
echo ============================================================
echo   MEMULAI PROSES INSTALASI...
echo ============================================================
echo.

:: ============================================================
::  PROSES INSTALASI SATU PER SATU
:: ============================================================
set "SUCCESS_COUNT=0"
set "FAILED_COUNT=0"

for /L %%I in (1,1,!COUNT!) do (
    set "CURRENT_FILE=!FILE_%%I!"

    :: Ambil nama file dan ekstensi dari path lengkap
    for %%E in ("!CURRENT_FILE!") do (
        set "EXT=%%~xE"
        set "FNAME=%%~nxE"
    )

    echo  [>>] Menginstal: !FNAME!

    :: ---- Proses file .msi menggunakan msiexec ----
    if /i "!EXT!"==".msi" (
        if "!SILENT!"=="1" (
            start /wait msiexec /i "!CURRENT_FILE!" /qn /norestart
        ) else (
            start /wait msiexec /i "!CURRENT_FILE!" /passive /norestart
        )
    )

    :: ---- Proses file .exe ----
    if /i "!EXT!"==".exe" (
        if "!SILENT!"=="1" (
            start /wait "" "!CURRENT_FILE!" /S /silent /quiet /norestart
        ) else (
            start /wait "" "!CURRENT_FILE!"
        )
    )

    :: ---- Cek hasil berdasarkan exit code ----
    if !errorlevel!==0 (
        echo  [SUCCESS] !FNAME! berhasil diinstal.
        set /a SUCCESS_COUNT+=1
    ) else (
        echo  [FAILED]  !FNAME! gagal. ^(Exit code: !errorlevel!^)
        set /a FAILED_COUNT+=1
    )

    echo.
)

:: ============================================================
::  RINGKASAN HASIL
:: ============================================================
echo ============================================================
echo   RINGKASAN INSTALASI
echo ============================================================
echo.
echo   Total file diproses : !COUNT!
echo   Berhasil            : !SUCCESS_COUNT!
echo   Gagal               : !FAILED_COUNT!
echo.

if !FAILED_COUNT! gtr 0 (
    echo  [!] Beberapa installer gagal. Coba jalankan sebagai Administrator.
) else (
    echo  [OK] Semua installer berhasil dijalankan^^!
)

echo.
if "!SILENT!"=="0" pause

endlocal
exit /b 0

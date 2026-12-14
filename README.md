# MSYS2 One-Click Easy Installer (C / C++ Toolchain)

A lightweight, GUI-based one-click installer for **MSYS2** and the **MinGW-w64 UCRT64 toolchain** (`gcc`, `g++`, `gdb`, `make`) on Windows. Built for beginners who want to start coding in C/C++ immediately without dealing with terminal commands or manual `PATH` setup.

**[Download Latest Installer (EXE)](https://github.com/samf12-cyber/MSYS2-OneClick-EasyInstaller/releases/latest)**

---

### Features
- **Zero Terminal Hassle:** Silently downloads and installs MSYS2 to `C:\msys64` with no popup console windows.
- **Full C/C++ Toolchain:** Installs `base-devel` and `mingw-w64-ucrt-x86_64-toolchain` with automatic retry on network drops.
- **Auto Environment Setup:** Adds `C:\msys64\ucrt64\bin` to the Windows User `PATH` automatically.
- **No Admin Required:** Runs cleanly under standard user permissions without UAC prompts.
- **Transparent Build:** The `.exe` binary is compiled directly from `Install-MSYS2-GUI.ps1` via GitHub Actions.

---

<div dir="rtl">

## نصب‌کننده تک‌کلیک MSYS2 و کامپایلر C/C++

یک نصب‌کننده گرافیکی و سبک برای نصب خودکار **MSYS2** و کامپایلرهای **GCC / G++ / GDB** در ویندوز؛ ساخته شده برای افراد تازه‌کار تا بدون درگیر شدن با دستورات ترمینال و تنظیمات دستی ویندوز، تنها با یک کلیک محیط برنامه‌نویسی C و C++ را آماده کنند.

### امکانات
* **نصب کاملاً گرافیکی و بدون پنجره سیاه:** دانلود آخرین نسخه رسمی MSYS2 و نصب بی‌صدا در مسیر `C:\msys64`.
* **نصب کامل ابزارهای کامپایل:** دریافت خودکار پکیج‌های `base-devel` و `mingw-w64-ucrt-x86_64-toolchain` همراه با تلاش مجدد در صورت قطعی لحظه‌ای اینترنت.
* **تنظیم خودکار PATH ویندوز:** اضافه کردن مسیر `C:\msys64\ucrt64\bin` به متغیرهای محیطی ویندوز بدون نیاز به دخالت کاربر.
* **بدون نیاز به دسترسی Administrator:** اجرا و نصب بدون خطاهای دسترسی ویندوز.

### راهنمای استفاده
۱. از بخش **[Releases](https://github.com/samf12-cyber/MSYS2-OneClick-EasyInstaller/releases/latest)** آخرین نسخه فایل `MSYS2-Installer-GUI.exe` را دانلود کنید.
۲. فایل را اجرا کرده و روی دکمه **«شروع نصب»** کلیک کنید.
۳. پس از پایان نصب، پنجره **CMD** یا **PowerShell** را باز کنید و برای اطمینان دستور زیر را بزنید:
```powershell
g++ --version

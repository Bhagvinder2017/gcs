// HelloFlight — Windows build (x64)
// Requires: Windows 10/11, Visual Studio 2022 (Desktop development with C++), Qt 6.8.3 MSVC 2022 64-bit
//
// App version: cmake/CustomOptions.cmake -> QGC_APP_VERSION_OVERRIDE (default 1.0.0)
// Package id (Android): com.hellogeo.gcs — Windows uses QGC_APP_NAME / org settings in same file

// ── One-time setup ──────────────────────────────────────────────────────────

// 1) Clone + submodules (Git Bash or PowerShell)
cd C:\path\to\qgroundcontrol
git submodule update --init --recursive

// 2) Visual Studio 2022 Community — install workload "Desktop development with C++"

// 3) Qt 6.8.3 — Qt Online Installer OR script:
//    Select: Qt 6.8.3 -> MSVC 2022 64-bit + all Additional Libraries
//    Default install path: C:\Qt\6.8.3\msvc2022_64
//
//    Or (PowerShell, needs Python):
//    cd C:\path\to\qgroundcontrol
//    .\tools\setup\install-qt-windows.ps1

// 4) GStreamer + Vulkan (PowerShell as Administrator):
//    .\tools\setup\install-dependencies-windows.ps1
//
//    GStreamer installs to: C:\gstreamer\1.0\msvc_x86_64
//    Enable Windows Developer Mode if GStreamer symlink errors occur during build.

// 5) Optional — NSIS installer (.exe setup), install from https://nsis.sourceforge.io/

// 6) Open "x64 Native Tools Command Prompt for VS 2022" OR PowerShell with VS env:
//    & "C:\Program Files\Microsoft Visual Studio\2022\Community\Common7\Tools\Launch-VsDevShell.ps1" -Arch amd64


// ── Release build ───────────────────────────────────────────────────────────

cd C:\path\to\qgroundcontrol

$env:QT_ROOT_DIR = "C:\Qt\6.8.3\msvc2022_64"
$env:Path = "$env:QT_ROOT_DIR\bin;$env:Path"

Remove-Item -Recurse -Force build-windows -ErrorAction SilentlyContinue

& "$env:QT_ROOT_DIR\bin\qt-cmake" `
  -S . `
  -B build-windows `
  -G Ninja `
  -DCMAKE_BUILD_TYPE=Release

cmake --build build-windows --config Release --parallel

// Run:
.\build-windows\Release\HelloFlight.exe

// Staged deploy folder (after install step):
//   build-windows\staging\


// ── Release installer (.exe) — requires NSIS ───────────────────────────────

cmake --install build-windows --config Release

// Output (typical):
//   build-windows\HelloFlight-installer-amd64-amd64.exe
//   (exact name may vary; check build-windows\ for *installer*.exe)


// ── Debug build ─────────────────────────────────────────────────────────────

cd C:\path\to\qgroundcontrol

$env:QT_ROOT_DIR = "C:\Qt\6.8.3\msvc2022_64"
$env:Path = "$env:QT_ROOT_DIR\bin;$env:Path"

& "$env:QT_ROOT_DIR\bin\qt-cmake" `
  -S . `
  -B build-windows `
  -G Ninja `
  -DCMAKE_BUILD_TYPE=Debug

cmake --build build-windows --config Debug --parallel

.\build-windows\Debug\HelloFlight.exe


// ── Qt Creator (alternative) ────────────────────────────────────────────────

// 1) Open CMakeLists.txt
// 2) Kit: Desktop Qt 6.8.3 MSVC2022 64bit
// 3) Build type: Release or Debug
// 4) Build (hammer) -> Run (play)


// ── Troubleshooting ─────────────────────────────────────────────────────────

// "Could not find GStreamer"
//   -> Re-run install-dependencies-windows.ps1, restart terminal, verify:
//      $env:GSTREAMER_1_0_ROOT_MSVC_X86_64 = C:\gstreamer\1.0\msvc_x86_64

// "Qt version mismatch" / find_package(Qt6) fails
//   -> Must use Qt 6.8.3 exactly (see CMakeLists.txt QGC_QT_MINIMUM/MAXIMUM_VERSION)

// Build very slow first time
//   -> Normal: downloads MAVLink, GStreamer deps, etc. via CMake CPM

// ARM64 Windows
//   -> GStreamer script skips ARM64; use -DQGC_ENABLE_GST_VIDEOSTREAMING=OFF or Qt video backend

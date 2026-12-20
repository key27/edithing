# edithing by RNF 🚀📝

> A high-performance, ultra-lightweight Notepad++ style text editor built with **Flutter** and **Rust FFI**.

---

### 1. **Ideas**
**edithing** lahir dari gagasan untuk menciptakan *text editor* desktop yang bersih, responsif, dan sangat efisien dalam penggunaan memori. Menggabungkan antarmuka estetis bergaya *macOS Sequoia / Liquid Glass* dengan performa tinggi dari bahasa **Rust**, aplikasi ini dirancang untuk menghadirkan fitur-fitur esensial tingkat lanjut—seperti manajemen *multi-tab*, deteksi *encoding* otomatis, dan **Code Analyzer, Typo Tracker, & Syntax Corrector** lokal—tanpa membebani RAM komputer Anda.

### 2. **Compatibility**
Saat ini, **edithing** dioptimalkan secara khusus untuk sistem operasi **Desktop Windows** (Windows 10/11) dengan performa *native* penuh. Integrasi langsung antara *Flutter Windows Engine* dan *Rust FFI shared library (`.dll`)* memastikan waktu muat yang instan dan penggunaan sumber daya yang jauh lebih hemat dibandingkan editor berbasis web/Electron.

### 3. **Kitchen** (Tech Stack & Architecture)
Di balik layar, dapur pacu **edithing** ditenagai oleh kombinasi teknologi modern terbaik:
* **Frontend (Flutter 3.x)**: Menyediakan antarmuka pengguna yang mulus, responsif, mendukung *Dark/Light mode*, serta manajemen state multi-tab yang dinamis.
* **Backend (Rust 2021 Edition)**: Menangani pemrosesan file berukuran besar secara aman dan cepat, serta menjalankan mesin pemindai diagnostik (*Typo & Syntax Checker*) berbasis *rule heuristic* yang mengonsumsi kurang dari 1 MB RAM tambahan.
* **Bridge (Flutter Rust Bridge v2)**: Menghubungkan komunikasi asinkron dan sinkron antara Dart dan Rust secara efisien.
* **Optimization**: Dikonfigurasi dengan profil kompilasi *Release* (`opt-level = "z"`, `lto = true`, `strip = true`) untuk memaksimalkan kecepatan dan meminimalkan ukuran biner.

---

## ✨ Fitur Utama
- 📑 **Multi-Tab Editing**: Buka, susun ulang (*reorder*), dan tutup banyak dokumen sekaligus dengan *middle-click*.
- 🔍 **Code Analyzer & Typo Tracker**: Deteksi otomatis kesalahan ketik (*teh* $\rightarrow$ *the*, *recieve* $\rightarrow$ *receive*), kurung tidak seimbang, dan peringatan sintaks secara *real-time*.
- 🔤 **Multi-Encoding Support**: UTF-8 (dengan/tanpa BOM), UTF-16 LE/BE, dan ANSI (Windows-1252).
- 🎨 **Dark & Light Mode**: Desain transparan bergaya *Liquid Glass* yang elegan.
- ⌨️ **Keyboard Shortcuts**: Pintasan standar (`Ctrl+T` tab baru, `Ctrl+O` buka file, `Ctrl+S` simpan, dll.).

---

## 🚀 Memulai (Getting Started)

### Prasyarat
Pastikan komputer Anda telah terinstal:
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (v3.16+)
- [Rust Toolchain](https://www.rust-lang.org/tools/install) (Cargo & rustc)
- [Flutter Rust Bridge Codegen](https://fzyzcjy.github.io/flutter_rust_bridge/)

### Menjalankan Aplikasi
1. Clone repository ini:
   ```bash
   git clone https://github.com/key27/edithing.git
   cd edithing
   ```
2. Jalankan dalam mode **Release** (untuk performa dan penggunaan memori optimal):
   ```bash
   flutter run --release
   ```
3. Atau *build* aplikasi menjadi file `.exe` mandiri:
   ```bash
   flutter build windows --release
   ```

---

## 📜 Lisensi
Distributed under the MIT License. See `LICENSE` for more information.

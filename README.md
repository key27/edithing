# edithing by RNF 🚀📝

> A high-performance, lightweight Notepad++ style text editor built with **Flutter** and **Rust FFI**.

---

## 📖 Penjelasan 5W1H (What, Who, Where, When, Why, How)

### 1. **What (Apa itu edithing?)**
**edithing** adalah aplikasi *text editor* modern desktop yang menggabungkan antarmuka estetis bergaya macOS Sequoia / Notepad++ dengan performa tinggi dari backend bahasa **Rust**. Aplikasi ini mendukung manajemen *multi-tab*, deteksi *encoding* otomatis (UTF-8, UTF-16 LE/BE, ANSI), penomoran baris (*line numbers gutter*), serta fitur cerdas **Code Analyzer, Typo Tracker, & Syntax Corrector** lokal.

### 2. **Who (Untuk siapa aplikasi ini dibuat?)**
Aplikasi ini dirancang untuk:
* **Developer & Programmer**: Yang membutuhkan editor cepat untuk skrip kecil, file konfigurasi, log, atau kode (Rust, Python, JavaScript, Dart, dll.) dengan analisis sintaks instan.
* **Penulis & Pengguna Umum**: Yang memerlukan pencatatan teks harian yang bersih, bebas gangguan, mendukung banyak *tab*, dan bebas dari beban memori yang berlebihan.

### 3. **Where (Di mana aplikasi ini berjalan?)**
Saat ini, **edithing** dioptimalkan untuk sistem operasi **Desktop Windows** dengan performa *native* berkat integrasi *Flutter Windows Engine* dan *Rust FFI shared library (`.dll`)*.

### 4. **When (Kapan aplikasi ini dikembangkan?)**
Dikembangkan menggunakan *stack* teknologi modern terkini:
* **Flutter 3.x** (UI Framework & Material 3 / Liquid Glass design)
* **Rust 2021 Edition** (Backend processing & FFI core)
* **Flutter Rust Bridge v2** (Penghubung komunikasi Dart-Rust berkecepatan tinggi)

### 5. **Why (Mengapa edithing diciptakan?)**
* **Efisiensi Memori & Performa**: Banyak aplikasi editor modern berbasis Electron menghabiskan ratusan megabita RAM. edithing dirancang dengan Rust FFI dan optimasi *release profile* (`opt-level = "z"`, `lto = true`) untuk mencapai efisiensi sumber daya maksimal.
* **Privasi & Keamanan Lokal**: Seluruh analisis teks, deteksi *typo*, dan pemeriksaan sintaks berjalan **100% secara *on-device*** tanpa mengirim data apa pun ke server eksternal.

### 6. **How (Bagaimana cara kerja & arsitekturnya?)**
* **Frontend (Flutter)**: Mengelola state *multi-tab*, *controller* teks bersinkronisasi, dan antarmuka *Liquid Glass* yang responsif.
* **Backend (Rust FFI)**: Menangani I/O file berukuran besar serta menjalankan mesin pemindai diagnostik (*Typo Tracker* & *Syntax Checker*) berbasis *regex & rule heuristic* yang sangat hemat memori (< 1 MB tambahan RAM).

---

## ✨ Fitur Utama
- 📑 **Multi-Tab Editing**: Buka, susun ulang (*reorder*), dan tutup banyak dokumen sekaligus dengan *middle-click*.
- 🔍 **Code Analyzer & Typo Tracker**: Deteksi otomatis kesalahan ketik (*teh* $\rightarrow$ *the*, *recieve* $\rightarrow$ *receive*), kurung tidak seimbang, dan peringatan sintaks.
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

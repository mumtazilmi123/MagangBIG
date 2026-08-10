# Veridoc — Sistem Audit Dokumen SKVT & Peta Batas Desa (BIG) v5.5

**Veridoc** adalah platform audit geospasial berbasis web yang dirancang khusus untuk memverifikasi dokumen **Surat Keterangan Verifikasi Teknis (SKVT)** dan **Peta Batas Desa/Kelurahan** sesuai standar **Badan Informasi Geospasial (BIG)** serta regulasi **Kementerian Dalam Negeri (Kemendagri)**.

Platform ini mengintegrasikan *Geodesy Transformation Engine*, *Computer Vision*, *Optical Character Recognition (OCR)*, *Database Spasial*, dan *Live API Kode Wilayah* dalam arsitektur terpadu satu port (*Single-Port Integrated Architecture*).

---

## 🌟 Fitur-Fitur Utama

### 🛡️ 1. Audit Dokumen SKVT (Program A)
- **15 Catatan Kritis SKVT Parametrik**:
  - **Rule 1 — Keseragaman Font & Tipografi**: Inspeksi karakter-level (`pdfplumber`) untuk memastikan font Naskah Utama Halaman 1 baku **Arial** dan Halaman 2+ baku **Cambria**.
  - **Rule 2 — Legenda Peta Lampiran**: Verifikasi blok legenda kartografis dan kelengkapan simbol layer spasial pada Halaman 3.
  - **Rule 3 — Notasi DMS & Desimal**: Validasi notasi arah Lintang (**LU/LS**) & Bujur (**BT/BB**), pencegahan bahasa campur (N/S/E/W), dan penyeragaman pemisah desimal detik.
  - **Rule 4 — Deklarasi Zona UTM & Datum**: Pengecekan eksplisit penulisan Zona UTM dan Ellipsoid Referensi (**WGS 84 / SRGI 2013**).
  - **Rule 5 — Predikat Wilayah Resmi**: Deteksi otomatis singkatan (`Kab.`, `Kt.`), predikat ganda (`Kabupaten/Kota`), huruf kecil (`kabupaten`), atau predikat yang hilang.
  - **Rule 6 — Format NIP Pejabat**: Validasi 18-digit NIP Kemenpan-RB penandatangan dokumen.
  - **Rule 9 — Kodifikasi Wilayah Kemendagri**: Verifikasi hirarki kode 10-digit bertitik (`XX.XX.XX.XXXX`) acuan 2025_Kepmen 300.2.2-2138 & 2430 Tahun 2025.
  - **Rule 14 — Validasi Spasial Kode TK**: Memverifikasi 2-digit kode provinsi pada ID Titik Kartometrik terhadap posisi geografis asli berbasis *Bounding Box 38 Provinsi*.
  - **Rule 15 — Nilai Wajib Verifikasi KUGI**: Evaluasi 8 item verifikasi wajib (**"Sesuai"** untuk Topologi/Atribut/Kesesuaian Data, **"Lengkap"** untuk Data Spasial KUGI & Peta Batas).
- **Evaluasi RMSE Geomatika**:
  - Transformasi koordinat otomatis via `pyproj` (WGS 84 ke UTM Zone 1N–60N / 1S–60S).
  - Penghitungan selisih koordinat $dX, dY$ (meter) dan *Root Mean Square Error* (RMSE) per titik batas TK.
- **Visualisasi Peta Interaktif**: Peta dasar interaktif Leaflet.js untuk menampilkan sebaran titik kartometrik ter-audit secara visual.
- **Ekspor GIS Multi-Format**: Ekspor hasil audit ke format **GeoJSON FeatureCollection** dan **KML** (Google Earth).
- **Audit Batch Multi-Dokumen**: Memproses se-folder PDF sekaligus dan menghasilkan **Laporan PDF Konsolidasi Batch**.

---

### 🗺️ 2. Pemeriksaan Peta Batas Desa (Program B)
- **Terintegrasi di URL `/peta`**: Menginspeksi kelengkapan 18 elemen kartografi wajib Peta Batas Desa sesuai Template Standar BIG.
- **Analisis Hybrid (Computer Vision + OCR)**:
  - Deteksi Arah Utara (*Windrose/Compass*), Skala Grafis (Batang), Inset Lokasi, Garis Batas Administrasi, dan Legenda Visual menggunakan OpenCV.
  - Ekstraksi teks dan pembacaan tabel Titik Kartometrik (TK) pada margin peta.
- **Dynamic Document Viewer**: Antarmuka preview peta dengan fitur *Zoom In/Out*, *Reset*, *Fit Screen*, dan *Pan Dragging*.

---

### 🏛️ 3. Validasi & API Live Kode Wilayah Kemendagri
- **API Live Explorer**: Menampilkan daftar seluruh Provinsi, Kabupaten/Kota, Kecamatan, hingga Desa/Kelurahan se-Indonesia secara live.
- **Pemeriksa Hierarki Real-Time**: Memvalidasi hubungan hierarki kode wilayah (Prov $\rightarrow$ Kab $\rightarrow$ Kec $\rightarrow$ Desa).
- **Caching Lintas Sesi**: Memanfaatkan cache offline (`kode_wilayah_cache.json`) agar performa tetap cepat.

---

### 💾 4. Persistence Database Spasial
- **DuckDB Geospatial Engine**: Menyimpan log hasil audit ke file `veridoc.duckdb` menggunakan tabel `audit_logs` dengan tipe data `GEOMETRY` dan `JSON`.
- **Pengolahan In-Memory**: File PDF pengguna diproses sepenuhnya di memori buffer untuk menjamin privasi dan keamanan data.

---

## 📐 Arsitektur Sistem

```
                         +-----------------------------------+
                         | PRESENTATION LAYER (FRONTEND)     |
                         | - UI Audit SKVT (Leaflet, JS)     |
                         | - UI Pemeriksaan Peta (/peta)     |
                         +-----------------+-----------------+
                                           | HTTP REST API
                         +-----------------v-----------------+
                         | API LAYER (FASTAPI PORT 8000)     |
                         | - main.py (Main App)              |
                         | - peta_router.py (Peta Adapter)   |
                         +-----------------+-----------------+
                                           | Function Calls
                         +-----------------v-----------------+
                         | BUSINESS LOGIC & CORE ENGINES     |
                         | - SKVT Audit Engine (15 Rules)    |
                         | - Peta Audit Engine (18 Items)    |
                         | - Geodesy & PROJ Engine (pyproj)  |
                         | - Report Generator (ReportLab)    |
                         +-----------------+-----------------+
                                           | Query & Storage
                         +-----------------v-----------------+
                         | DATA LAYER                        |
                         | - DuckDB Spatial (veridoc.duckdb) |
                         | - Live API Kode Wilayah Cache     |
                         +-----------------------------------+
```

---

## 🛠️ Spesifikasi & Teknologi

| Kategori | Teknologi / Library |
|---|---|
| **Backend Framework** | Python 3.10+, FastAPI 0.111.0, Uvicorn 0.30.1 |
| **Parsing PDF & Layout** | `pypdf`, `pdfplumber`, `reportlab` |
| **Geodesi & Spasial** | `pyproj`, `shapely`, `duckdb` (spatial extension) |
| **Vision & Image Processing** | `opencv-python`, `pillow`, `numpy`, `pytesseract` (Tesseract OCR 5.x) |
| **Fuzzy Matching** | `rapidfuzz` |
| **Frontend UI** | HTML5, Vanilla CSS3 (Glassmorphism), JavaScript ES6+, Leaflet.js, Select2, Font Awesome 6 |
| **Containerization** | Docker (`python:3.10-slim`) |

---

## 📁 Struktur Direktori

```
Magang Web (BACKUP/Clone)/
├── backend/
│   ├── main.py                     # Server utama FastAPI (Port 8000)
│   ├── audit_engine.py             # Engine utama Audit SKVT (3200+ baris)
│   ├── database.py                 # Kueri & inisialisasi DuckDB Spatial
│   ├── vector_engine.py            # Bounding box & lookup spasial 38 provinsi
│   ├── peta_router.py              # Router adapter pengintegrasi Program B
│   ├── sample_generator.py         # Generator file PDF SKVT sampel pengujian
│   ├── requirements.txt            # Dependensi Python
│   ├── modules/                    # Sub-modul geodesi, regulasi, & laporan PDF
│   └── peta_audit/                 # Core engine Pemeriksaan Peta Batas Desa
├── frontend/                       # UI Utama Audit SKVT
│   ├── index.html                  # Halaman web utama
│   ├── styles.css                  # Styling UI glassmorphism
│   ├── script.js                   # Logika interaktif & Leaflet Map
│   └── manifest.json               # Konfigurasi PWA
├── peta_batas_desa/                # UI Viewer Pemeriksaan Peta Batas Desa
│   ├── index.html                  # UI Viewer peta
│   ├── style.css                   # Styling viewer peta
│   └── script.js                   # Logika pan, zoom, & checklist
├── veridoc.duckdb                  # Database Spasial DuckDB
├── Buka_Aplikasi.bat               # Windows Launcher serbaguna
├── Buka_Veridoc.bat                # Launcher cepat Audit SKVT
├── Buka_PetaAudit.bat              # Launcher cepat Pemeriksaan Peta
├── Bagikan_Ke_Internet.bat         # Script pembagi aplikasi ke jaringan LAN
├── Buat_Shortcut_Desktop.bat       # Script pembuat shortcut Desktop Windows
└── Dockerfile                      # Konfigurasi containerization Docker
```

---

## 🚀 Panduan Eksekusi & Penggunaan

### 🔹 Cara 1: Menggunakan Script Windows Launcher (Paling Mudah)

Di sistem operasi Windows, cukup **klik ganda (double-click)** pada berkas `.bat` berikut:

1. **`Buka_Aplikasi.bat`**  
   Otomatis memeriksa environment Python, mengunduh dependensi jika belum ada, dan menjalankan server pada `http://localhost:8000`.
2. **`Buka_Veridoc.bat`**  
   Menjalankan server dan langsung membuka antarmuka **Audit Dokumen SKVT** di browser.
3. **`Buka_PetaAudit.bat`**  
   Menjalankan server dan langsung membuka antarmuka **Pemeriksaan Peta Batas Desa** (`http://localhost:8000/peta/`).
4. **`Bagikan_Ke_Internet.bat`**  
   Membuka akses server Uvicorn ke alamat IP Lokal / LAN agar aplikasi dapat dibuka oleh komputer lain dalam satu jaringan.

---

### 🔹 Cara 2: Menjalankan Secara Manual via Terminal

1. **Clone & Masuk ke Folder Proyek**:
   ```bash
   git clone <repository-url>
   cd "Magang Web (BACKUP/Clone)"
   ```

2. **Install Dependensi Python**:
   ```bash
   pip install -r requirements.txt
   ```

3. **Jalankan Backend Server**:
   ```bash
   cd backend
   python -m uvicorn main:app --host 0.0.0.0 --port 8000 --reload
   ```

4. **Buka Browser**:
   - **Audit SKVT**: `http://localhost:8000/`
   - **Pemeriksaan Peta**: `http://localhost:8000/peta/`
   - **Dokumentasi Swagger API**: `http://localhost:8000/docs`

---

### 🔹 Cara 3: Menjalankan via Docker

1. **Build Docker Image**:
   ```bash
   docker build -t veridoc-app .
   ```

2. **Jalankan Container**:
   ```bash
   docker run -d -p 8000:8000 --name veridoc-container veridoc-app
   ```

---

## 📖 Acuan Regulasi Geospasial Resmi

Sistem Veridoc dibangun berlandaskan acuan hukum & teknis berikut:
- **Permendagri No. 45 Tahun 2016**: Pedoman Utama Penetapan & Penegasan Batas Desa.
- **Peraturan BIG No. 15 Tahun 2019**: Metode Kartometrik Penegasan Batas Desa/Kelurahan.
- **Peraturan BIG No. 6 Tahun 2018**: Pedoman Teknis Ketelitian Peta Dasar & Peta Batas.
- **Peraturan BIG No. 3 Tahun 2016**: Spesifikasi Teknis Penyajian Peta Desa.
- **2025_Kepmen 300.2.2-2138 & 2430 Tahun 2025**: Kode & Data Wilayah Administrasi Pemerintahan.
- **Perka BIG No. 15 Tahun 2013 / SRGI 2013**: Sistem Referensi Geospasial Indonesia.

---

## ✍️ Tim Pengembang

Dikembangkan dalam rangka program magang pengembangan sistem informasi geospasial:
- **Naufal Mumtaz Ilmi**
- **Abidzar Al Ghifari**

---

*Badan Informasi Geospasial (BIG) & Kementerian Dalam Negeri Republik Indonesia (Kemendagri)*

# TaniSehat — Versi Deteksi Penyakit Cabai

Versi ini mengganti pilihan tanaman **Kedelai** menjadi **Cabai**, memasang model MobileNetV2 Cabai yang disediakan, menyesuaikan daftar kelas dan database SQLite, serta menjadikan Cabai sebagai pilihan awal pada halaman Scan.

## Isi fitur

- Scan daun melalui kamera HP atau upload foto dari galeri.
- Prediksi enam kelas model Cabai.
- Informasi nama kelas, gejala, dugaan penyebab, langkah penanganan awal, dan rekomendasi katalog dari SQLite.
- Riwayat prediksi, akun, katalog produk, keranjang, alamat, dan pesanan tetap menggunakan backend yang sudah ada.
- Tomat dan Jagung masih tersedia; Kedelai tidak lagi ditawarkan sebagai tanaman aktif.

## Enam kelas model Cabai

Urutan kelas harus sama persis dengan output Dense model:

1. `Bacterial_Spot`
2. `Cercospora_Leaf_Spot`
3. `Curl_Virus`
4. `Healthy_Leaf`
5. `Nutrition_Deficiency`
6. `Powdery_Mildew`

Model memiliki input `(160, 160, 3)` dan output 6 kelas. Model juga memiliki layer `Rescaling` internal (skala `1/127.5`, offset `-1`), sehingga backend mengirim citra RGB bernilai 0–255 tanpa normalisasi tambahan.

## A. Persiapan perangkat lunak

Pada Windows, siapkan:
- Python 3.10 atau 3.11 64-bit (direkomendasikan untuk kompatibilitas TensorFlow).
- Flutter dan Android Studio sesuai kebutuhan.
- Android SDK, perangkat Android/Emulator, dan kabel USB bila memakai HP fisik.
- Komputer dan HP pada jaringan Wi-Fi yang sama jika scan dilakukan dari HP fisik.

## B. Jalankan backend (PowerShell)

Buka PowerShell, masuk ke folder proyek:

```powershell
cd D:\Project\TaniSehat_Cabai\backend
py -3.11 -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install --upgrade pip
pip install -r requirements.txt
```

Jika PowerShell menolak aktivasi environment, jalankan perintah ini untuk sesi PowerShell saat ini, lalu ulangi aktivasi:

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
.\.venv\Scripts\Activate.ps1
```

Siapkan database:

```powershell
python database.py
```

Migrasi bersifat idempotent. Data riwayat Kedelai lama dipindahkan ke tabel `riwayat_prediksi_arsip` sebelum tanaman Kedelai dihapus dari data aktif. Buat salinan `backend\tani_sehat.db` sebelum menjalankan migrasi pada database produksi.

Jalankan API:

```powershell
$env:TANI_SEHAT_TOKEN_SECRET = [Convert]::ToHexString([Security.Cryptography.RandomNumberGenerator]::GetBytes(32))
uvicorn main:app --host 0.0.0.0 --port 8000 --reload
```

Biarkan terminal backend tetap terbuka. Tes melalui browser:
- API: http://127.0.0.1:8000/
- Dokumentasi endpoint: http://127.0.0.1:8000/docs
- Status database: http://127.0.0.1:8000/health/db
- Daftar penyakit Cabai: http://127.0.0.1:8000/diseases?plant=cabai

Pada `/health/db`, daftar tanaman harus memuat `tomat`, `jagung`, `cabai`. Jumlah kelas penyakit keseluruhan saat ini 20 (10 Tomat, 4 Jagung, 6 Cabai).

## C. Jalankan aplikasi Flutter

Buka terminal kedua:

```powershell
cd D:\Project\TaniSehat_Cabai
flutter doctor
flutter pub get
```

### Android Emulator

Backend Flutter otomatis menggunakan `http://10.0.2.2:8000` untuk Android Emulator:

```powershell
flutter run
```

### HP Android fisik

1. Sambungkan HP dan komputer ke Wi-Fi yang sama.
2. Cari IPv4 komputer dengan `ipconfig` (alamat Wi-Fi, misalnya `192.168.1.10`).
3. Pastikan Windows Firewall mengizinkan koneksi masuk TCP port 8000 untuk Python.
4. Jalankan:

```powershell
flutter run --dart-define=API_BASE_URL=http://192.168.1.10:8000
```

Ganti alamat contoh dengan IPv4 komputer Anda. Jangan gunakan `127.0.0.1` atau `10.0.2.2` untuk HP fisik.

### Flutter Web

Jalankan backend di terminal pertama, lalu:

```powershell
flutter run -d chrome
```

Web menggunakan `http://127.0.0.1:8000`. Jika browser menolak koneksi, cek backend, firewall, dan terminal backend.

## D. Cara menggunakan Scan Cabai

1. Buka aplikasi TaniSehat.
2. Pilih menu **Deteksi Penyakit** atau **Scan Tanaman**.
3. Pilihan awal sudah Cabai. Pastikan tanaman yang difoto memang cabai.
4. Ketuk area kamera untuk mengambil foto daun, atau tekan **Upload Foto** untuk memilih foto dari galeri.
5. Foto harus jelas, fokus pada daun, pencahayaan cukup, dan tidak terlalu jauh.
6. Tekan **Konfirmasi** untuk mengirim foto ke API.
7. Baca kelas prediksi, tingkat keyakinan, gejala, penyebab dugaan, dan langkah penanganan.

Fitur kamera saat ini membuka antarmuka kamera perangkat melalui `image_picker`, bukan menampilkan video kamera langsung di dalam aplikasi. Hasil scan memerlukan backend aktif dan koneksi jaringan ke komputer.

## E. Uji API tanpa aplikasi

Dokumentasi interaktif tersedia di `http://127.0.0.1:8000/docs`. Pilih `POST /predict`, isi:
- `plant`: `cabai`
- `image`: file JPG/PNG daun cabai

Respons harus berisi `success`, `predicted_class`, `disease_name`, `confidence`, `handling`, dan `recommended_products`.

## F. Catatan penting dan troubleshooting

- **Model belum ditemukan**: pastikan file `backend/models/cabai/mobilenetv2_cabai_finetuned.keras`, `config.json`, dan `kelas_cabai.json` tersedia.
- **Jumlah output dan kelas tidak sama**: model yang disertakan memiliki 6 output; jangan mengubah urutan kelas JSON.
- **Hasil prediksi selalu sama**: pastikan model Cabai yang baru dipakai, file kelas cocok, foto daun cabai jelas, dan preprocessing `raw_0_255` tidak diganti menjadi `/255`. Model sudah memiliki `Rescaling` internal.
- **Connection refused / gagal terhubung**: pastikan backend aktif di port 8000 dan URL API benar.
- **HP fisik tidak bisa terhubung**: gunakan IP LAN komputer, jaringan Wi-Fi yang sama, dan izinkan port 8000 di Firewall.
- **Kamera tidak terbuka**: izinkan akses kamera untuk aplikasi dan coba kembali.
- **TensorFlow gagal dipasang**: gunakan Python 3.10/3.11 64-bit pada Windows dan buat ulang `.venv` dengan versi tersebut.
- **Prediksi kurang yakin**: ambil ulang foto; hasil AI adalah skrining awal dan bukan pengganti pemeriksaan ahli/penyuluh.

## Batasan data

Enam nama kelas dan model berasal dari file yang disediakan. Uraian gejala dan penanganan di database merupakan panduan awal umum yang disusun untuk kelas tersebut, bukan hasil uji laboratorium. Data produk pada katalog proyek masih berupa data contoh/perlu verifikasi; jangan menggunakan dosis atau bahan aktif yang tidak tercantum pada label resmi produk terdaftar. Sebelum aplikasi dipakai secara nyata, verifikasi informasi penyakit dan produk dengan penyuluh pertanian serta lengkapi data produk yang benar.

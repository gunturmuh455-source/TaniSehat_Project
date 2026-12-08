# Database TaniSehat

Database menggunakan SQLite untuk sesaat (`tani_sehat.db`) dan dimigrasikan otomatis saat backend dimuat.

## Data aktif

- Tomat: 10 kelas model
- Jagung: 5 kelas model
- Cabai: 6 kelas model
- Total: 20 kelas penyakit/kondisi
- Katalog contoh: 7 produk (status perlu verifikasi)
- Tabel: tanaman, penyakit, penanganan, produk, penyakit_produk, pengguna, alamat, keranjang, pesanan, detail_pesanan, pembayaran, riwayat_prediksi.

Urutan kelas Cabai di database sama persis dengan `backend/models/cabai/kelas_cabai.json`. Nama kelas tidak boleh diterjemahkan atau diurutkan ulang karena dipakai untuk mencocokkan indeks output model.

## Riwayat Kedelai

Pada migrasi pertama setelah versi ini, data riwayat prediksi Kedelai dipindahkan ke `riwayat_prediksi_arsip` dengan alasan `Kedelai digantikan oleh Cabai`. Riwayat tersebut tidak dihapus permanen, tetapi tidak ditampilkan sebagai tanaman aktif. Salin file database sebelum migrasi.

## Backup dan migrasi (PowerShell)

```powershell
Copy-Item .\tani_sehat.db .\tani_sehat_backup.db
python database.py
```

Ringkasan yang diharapkan:

```text
plants: tomat, jagung, cabai
disease_classes: 20
products: 7
migrations: [1, 2]
```

## Endpoint data

- `GET /health/db` — ringkasan jumlah data
- `GET /plants` — tanaman aktif
- `GET /diseases?plant=cabai` — enam kelas Cabai
- `GET /diseases/{id}` — detail kondisi, penanganan, dan produk terkait
- `POST /predict` — prediksi foto

## Catatan

Informasi gejala dan langkah penanganan merupakan panduan awal berbasis kelas model, bukan diagnosis laboratorium. Produk katalog, harga, stok, dan hubungan rekomendasi merupakan data contoh yang perlu diverifikasi sebelum penggunaan nyata. Jangan menambahkan dosis pestisida perkiraan; selalu ikuti label resmi produk terdaftar dan saran penyuluh pertanian.

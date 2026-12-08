# Migrasi SQLite

Migrasi dijalankan oleh `database.py` dan dicatat dalam tabel `schema_migrations`.

- `1`: membuat/menjaga tabel inti tanaman, penyakit, penanganan, obat, relasi penyakit-obat, dan riwayat.
- `2`: menambah metadata penyakit; katalog produk dan relasi penyakit-produk; pengguna, alamat, keranjang, pesanan, detail pesanan, pembayaran; indeks; serta arsip riwayat tanaman yang tidak lagi didukung.

Seed dijalankan secara idempotent oleh `seed_data()` di `database.py`. Jangan menghapus `schema_migrations` pada database yang sudah digunakan.

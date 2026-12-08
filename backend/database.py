"""Database Tani Sehat: migrasi SQLite dan seed idempotent.

Jalankan: python database.py
Migrasi mempertahankan tabel dan riwayat lama. Tanaman yang didukung hanya
Tomat, Jagung, dan Cabai (20 kelas model).
"""
from __future__ import annotations

import sqlite3
from pathlib import Path
from typing import Iterable

DB_PATH = Path(__file__).resolve().parent / "tani_sehat.db"

PLANTS = {
    "tomat": ("Tomat", [
        "Tomato___Bacterial_spot", "Tomato___Early_blight", "Tomato___Late_blight",
        "Tomato___Leaf_Mold", "Tomato___Septoria_leaf_spot",
        "Tomato___Spider_mites Two-spotted_spider_mite", "Tomato___Target_Spot",
        "Tomato___Tomato_Yellow_Leaf_Curl_Virus", "Tomato___Tomato_mosaic_virus",
        "Tomato___healthy",
    ]),
    "jagung": ("Jagung", [
        "Corn_(maize)___Cercospora_leaf_spot Gray_leaf_spot",
        "Corn_(maize)___Common_rust_", "Corn_(maize)___Northern_Leaf_Blight",
        "Corn_(maize)___healthy",
    ]),
     "cabai": ("Cabai", [
        "Bacterial_Spot", "Cercospora_Leaf_Spot", "Curl_Virus",
        "Healthy_Leaf", "Nutrition_Deficiency", "Powdery_Mildew",
    ]),
}

# Nama awam terkurasi. Nama kelas model tetap disimpan persis agar indeks prediksi cocok.
FRIENDLY = {
    "Tomato___Bacterial_spot": ("Bercak Bakteri", "penyakit"),
    "Tomato___Early_blight": ("Bercak Kering Awal (Early Blight)", "penyakit"),
    "Tomato___Late_blight": ("Hawar Daun (Late Blight)", "penyakit"),
    "Tomato___Leaf_Mold": ("Kapang Daun", "penyakit"),
    "Tomato___Septoria_leaf_spot": ("Bercak Daun Septoria", "penyakit"),
    "Tomato___Spider_mites Two-spotted_spider_mite": ("Serangan Tungau (Two-spotted Spider Mite)", "penyakit"),
    "Tomato___Target_Spot": ("Bercak Target", "penyakit"),
    "Tomato___Tomato_Yellow_Leaf_Curl_Virus": ("Virus Keriting Kuning Daun Tomat", "penyakit"),
    "Tomato___Tomato_mosaic_virus": ("Virus Mosaik Tomat", "penyakit"),
    "Tomato___healthy": ("Sehat", "sehat"),
    "Corn_(maize)___Cercospora_leaf_spot Gray_leaf_spot": ("Bercak Daun Abu-abu (Gray Leaf Spot)", "penyakit"),
    "Corn_(maize)___Common_rust_": ("Karat Daun Jagung", "penyakit"),
    "Corn_(maize)___Northern_Leaf_Blight": ("Hawar Daun Utara", "penyakit"),
    "Corn_(maize)___healthy": ("Sehat", "sehat"),
    "Bacterial_Spot": ("Bercak Bakteri", "penyakit"),
    "Cercospora_Leaf_Spot": ("Bercak Daun Cercospora", "penyakit"),
    "Curl_Virus": ("Virus Keriting Daun", "penyakit"),
    "Healthy_Leaf": ("Daun Sehat", "sehat"),
    "Nutrition_Deficiency": ("Kekurangan Unsur Hara", "gangguan_hara"),
    "Powdery_Mildew": ("Embun Tepung", "penyakit"),
}

# Saran budidaya umum, bukan resep pestisida. Dosis/bahan aktif wajib mengikuti label
# produk terdaftar dan rekomendasi penyuluh setempat.
GENERAL_STEPS = {
    "sehat": ["Pertahankan pemupukan berimbang dan penyiraman sesuai kebutuhan.", "Pantau tanaman secara berkala untuk mendeteksi perubahan sejak dini."],
    "gangguan_hara": ["Periksa pH dan kondisi tanah serta lakukan uji tanah bila memungkinkan.", "Berikan pupuk sumber kalium sesuai hasil uji tanah dan rekomendasi setempat.", "Hindari pemupukan berlebihan; evaluasi respons tanaman."],
    "virus": ["Cabut dan musnahkan tanaman yang terinfeksi berat sesuai praktik sanitasi setempat.", "Kendalikan serangga vektor berdasarkan hasil pengamatan dan rekomendasi petugas pertanian.", "Gunakan benih sehat dan varietas yang sesuai/adaptif."],
    "bakteri": ["Pangkas bagian terinfeksi saat kondisi tanaman kering dan bersihkan alat setelah digunakan.", "Hindari penyiraman yang membasahi daun dan kurangi percikan air.", "Lakukan rotasi tanaman dan gunakan benih sehat."],
    "hama": ["Amati bagian bawah daun dan catat tingkat serangan.", "Kurangi gulma/inang alternatif dan jaga kebersihan lahan.", "Gunakan pengendalian terpadu; pilih pestisida hanya jika ambang kendali tercapai dan ikuti label."],
    "jamur": ["Buang sisa tanaman terinfeksi dan musnahkan sesuai aturan setempat.", "Atur jarak tanam dan sirkulasi udara; hindari daun terlalu lama basah.", "Lakukan rotasi tanaman dan gunakan varietas toleran bila tersedia.", "Jika fungisida diperlukan, gunakan produk terdaftar sesuai label dan saran penyuluh."],
}

PRODUCTS = [
    ("p1", "Fungisida Pembasmi Jamur 500ml", "Fungisida", "Obat semprot untuk pengendalian penyakit jamur. Periksa bahan aktif dan nomor registrasi pada kemasan sebelum digunakan.", 45000, 39000, 25),
    ("p2", "Fungisida Antrasol 250gr", "Fungisida", "Produk fungisida sesuai informasi pada label kemasan. Pastikan kesesuaian komoditas dan penyakit sasaran.", 52000, None, 12),
    ("p3", "Fungisida Tembaga Cair 500ml", "Fungisida", "Produk berbahan tembaga sebagaimana tercantum pada label. Gunakan hanya untuk sasaran dan tanaman yang terdaftar.", 38000, None, 0),
    ("p4", "Pestisida Hama 500ml", "Insektisida", "Produk pengendali hama. Identifikasi hama terlebih dahulu dan periksa label serta registrasi.", 50000, None, 30),
    ("p5", "Insektisida Ulat Daun 250ml", "Insektisida", "Produk pengendali ulat daun. Gunakan sesuai label resmi untuk komoditas dan hama sasaran.", 42000, None, 18),
    ("p6", "Pupuk NPK 1kg", "Pupuk", "Pupuk majemuk. Komposisi NPK harus diverifikasi dari kemasan sebelum menentukan dosis.", 35000, None, 40),
    ("p7", "Pupuk Organik Cair 1L", "Pupuk", "Pupuk organik cair. Ikuti konsentrasi dan cara aplikasi pada label produk.", 30000, 25000, 22),
]


def connect() -> sqlite3.Connection:
    conn = sqlite3.connect(DB_PATH)
    conn.row_factory = sqlite3.Row
    conn.execute("PRAGMA foreign_keys = ON")
    conn.execute("PRAGMA busy_timeout = 5000")
    return conn


def table_columns(conn: sqlite3.Connection, table: str) -> set[str]:
    return {r["name"] for r in conn.execute(f"PRAGMA table_info({table})")}


def add_column(conn: sqlite3.Connection, table: str, column: str, declaration: str) -> None:
    if column not in table_columns(conn, table):
        conn.execute(f"ALTER TABLE {table} ADD COLUMN {column} {declaration}")


def migration_1(conn: sqlite3.Connection) -> None:
    # Tabel inti lama tetap kompatibel.
    conn.executescript("""
    CREATE TABLE IF NOT EXISTS schema_migrations (
      version INTEGER PRIMARY KEY, applied_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
    );
    CREATE TABLE IF NOT EXISTS tanaman (
      id INTEGER PRIMARY KEY AUTOINCREMENT, kode TEXT UNIQUE NOT NULL, nama TEXT NOT NULL
    );
    CREATE TABLE IF NOT EXISTS penyakit (
      id INTEGER PRIMARY KEY AUTOINCREMENT, tanaman_id INTEGER NOT NULL,
      class_index INTEGER NOT NULL, class_name TEXT UNIQUE NOT NULL,
      nama_penyakit TEXT NOT NULL, kondisi TEXT NOT NULL,
      FOREIGN KEY (tanaman_id) REFERENCES tanaman(id), UNIQUE(tanaman_id, class_index)
    );
    CREATE TABLE IF NOT EXISTS penanganan (
      id INTEGER PRIMARY KEY AUTOINCREMENT, penyakit_id INTEGER NOT NULL,
      langkah TEXT NOT NULL, FOREIGN KEY (penyakit_id) REFERENCES penyakit(id) ON DELETE CASCADE
    );
    CREATE TABLE IF NOT EXISTS obat (
      id INTEGER PRIMARY KEY AUTOINCREMENT, nama_obat TEXT NOT NULL,
      bahan_aktif TEXT, deskripsi TEXT
    );
    CREATE TABLE IF NOT EXISTS penyakit_obat (
      penyakit_id INTEGER NOT NULL, obat_id INTEGER NOT NULL, catatan TEXT,
      PRIMARY KEY (penyakit_id, obat_id),
      FOREIGN KEY (penyakit_id) REFERENCES penyakit(id) ON DELETE CASCADE,
      FOREIGN KEY (obat_id) REFERENCES obat(id) ON DELETE CASCADE
    );
    CREATE TABLE IF NOT EXISTS riwayat_prediksi (
      id INTEGER PRIMARY KEY AUTOINCREMENT, tanaman_id INTEGER NOT NULL,
      penyakit_id INTEGER, nama_gambar TEXT, confidence REAL,
      waktu DATETIME DEFAULT CURRENT_TIMESTAMP,
      FOREIGN KEY (tanaman_id) REFERENCES tanaman(id),
      FOREIGN KEY (penyakit_id) REFERENCES penyakit(id)
    );
    """)
    conn.execute("INSERT OR IGNORE INTO schema_migrations(version) VALUES (1)")


def migration_2(conn: sqlite3.Connection) -> None:
    add_column(conn, "penyakit", "gejala", "TEXT NOT NULL DEFAULT ''")
    add_column(conn, "penyakit", "penyebab", "TEXT NOT NULL DEFAULT ''")
    add_column(conn, "penyakit", "deskripsi", "TEXT NOT NULL DEFAULT ''")
    add_column(conn, "penanganan", "urutan", "INTEGER NOT NULL DEFAULT 1")
    add_column(conn, "riwayat_prediksi", "pengguna_id", "INTEGER REFERENCES pengguna(id)")

    conn.executescript("""
    CREATE TABLE IF NOT EXISTS produk (
      kode TEXT PRIMARY KEY, nama TEXT NOT NULL, kategori TEXT NOT NULL,
      deskripsi TEXT NOT NULL DEFAULT '', harga INTEGER NOT NULL CHECK(harga >= 0),
      harga_promo INTEGER CHECK(harga_promo IS NULL OR harga_promo >= 0),
      stok INTEGER NOT NULL DEFAULT 0 CHECK(stok >= 0), aktif INTEGER NOT NULL DEFAULT 1,
      status_verifikasi TEXT NOT NULL DEFAULT 'perlu_verifikasi',
      dibuat_pada TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
      diperbarui_pada TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
    );
    CREATE TABLE IF NOT EXISTS penyakit_produk (
      penyakit_id INTEGER NOT NULL, produk_kode TEXT NOT NULL, catatan TEXT,
      PRIMARY KEY(penyakit_id, produk_kode),
      FOREIGN KEY(penyakit_id) REFERENCES penyakit(id) ON DELETE CASCADE,
      FOREIGN KEY(produk_kode) REFERENCES produk(kode) ON DELETE CASCADE
    );
    CREATE TABLE IF NOT EXISTS pengguna (
      id INTEGER PRIMARY KEY AUTOINCREMENT, nama TEXT NOT NULL,
      email TEXT NOT NULL COLLATE NOCASE UNIQUE, password_hash TEXT NOT NULL,
      aktif INTEGER NOT NULL DEFAULT 1, dibuat_pada TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
    );
    CREATE TABLE IF NOT EXISTS alamat (
      id INTEGER PRIMARY KEY AUTOINCREMENT, pengguna_id INTEGER NOT NULL,
      nama_penerima TEXT NOT NULL, telepon TEXT NOT NULL, alamat_lengkap TEXT NOT NULL,
      utama INTEGER NOT NULL DEFAULT 0, dibuat_pada TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
      FOREIGN KEY(pengguna_id) REFERENCES pengguna(id) ON DELETE CASCADE
    );
    CREATE TABLE IF NOT EXISTS keranjang (
      id INTEGER PRIMARY KEY AUTOINCREMENT, pengguna_id INTEGER NOT NULL UNIQUE,
      diperbarui_pada TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
      FOREIGN KEY(pengguna_id) REFERENCES pengguna(id) ON DELETE CASCADE
    );
    CREATE TABLE IF NOT EXISTS keranjang_item (
      id INTEGER PRIMARY KEY AUTOINCREMENT, keranjang_id INTEGER NOT NULL,
      produk_kode TEXT NOT NULL, jumlah INTEGER NOT NULL CHECK(jumlah > 0),
      UNIQUE(keranjang_id, produk_kode),
      FOREIGN KEY(keranjang_id) REFERENCES keranjang(id) ON DELETE CASCADE,
      FOREIGN KEY(produk_kode) REFERENCES produk(kode)
    );
    CREATE TABLE IF NOT EXISTS pesanan (
      id INTEGER PRIMARY KEY AUTOINCREMENT, nomor TEXT NOT NULL UNIQUE,
      pengguna_id INTEGER NOT NULL, status TEXT NOT NULL DEFAULT 'Menunggu Pembayaran',
      metode_pembayaran TEXT NOT NULL, alamat_snapshot TEXT NOT NULL,
      subtotal INTEGER NOT NULL CHECK(subtotal >= 0), ongkir INTEGER NOT NULL DEFAULT 12000,
      total INTEGER NOT NULL CHECK(total >= 0), dibuat_pada TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
      diperbarui_pada TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
      FOREIGN KEY(pengguna_id) REFERENCES pengguna(id)
    );
    CREATE TABLE IF NOT EXISTS detail_pesanan (
      id INTEGER PRIMARY KEY AUTOINCREMENT, pesanan_id INTEGER NOT NULL,
      produk_kode TEXT NOT NULL, nama_produk TEXT NOT NULL,
      harga_satuan INTEGER NOT NULL, jumlah INTEGER NOT NULL CHECK(jumlah > 0),
      subtotal INTEGER NOT NULL,
      FOREIGN KEY(pesanan_id) REFERENCES pesanan(id) ON DELETE CASCADE,
      FOREIGN KEY(produk_kode) REFERENCES produk(kode)
    );
    CREATE TABLE IF NOT EXISTS pembayaran (
      id INTEGER PRIMARY KEY AUTOINCREMENT, pesanan_id INTEGER NOT NULL,
      metode TEXT NOT NULL, status TEXT NOT NULL DEFAULT 'Menunggu',
      referensi TEXT, bukti_file TEXT, dibayar_pada TEXT,
      FOREIGN KEY(pesanan_id) REFERENCES pesanan(id) ON DELETE CASCADE
    );
    CREATE INDEX IF NOT EXISTS idx_penyakit_tanaman ON penyakit(tanaman_id, class_index);
    CREATE INDEX IF NOT EXISTS idx_history_waktu ON riwayat_prediksi(waktu DESC);
    CREATE INDEX IF NOT EXISTS idx_pesanan_user ON pesanan(pengguna_id, dibuat_pada DESC);
    CREATE INDEX IF NOT EXISTS idx_produk_kategori ON produk(kategori, aktif);
    """)
    add_column(conn, "produk", "status_verifikasi", "TEXT NOT NULL DEFAULT 'perlu_verifikasi'")
    conn.execute("INSERT OR IGNORE INTO schema_migrations(version) VALUES (2)")


def _class_content(class_name: str, condition: str) -> tuple[str, str, str, list[str]]:
    # Panduan khusus kelas model Cabai. Panduan awal, bukan diagnosis laboratorium.
    chili_content = {
        "Bacterial_Spot": (
            "Bercak kecil tampak basah atau berminyak pada daun; bercak dapat membesar dan menggelap.",
            "Kelas model mengarah pada bercak bakteri. Gejala serupa dapat disebabkan gangguan lain sehingga perlu pemeriksaan langsung.",
            "Bercak bakteri dapat berkembang saat kondisi lembap dan percikan air membantu penyebaran. Hasil AI tidak memastikan spesies bakteri.",
            ["Gunakan benih/bibit sehat.", "Hindari penyiraman dari atas yang membasahi daun.", "Buang sisa tanaman terinfeksi dan bersihkan alat.", "Lakukan rotasi dengan tanaman bukan inang dan konsultasikan bila serangan meluas."]),
        "Cercospora_Leaf_Spot": (
            "Bercak kecil bulat hingga tidak beraturan pada daun; bagian tengah dapat lebih pucat dengan tepi lebih gelap.",
            "Diduga berkaitan dengan infeksi jamur Cercospora; identifikasi patogen perlu dikonfirmasi berdasarkan gejala dan kondisi kebun.",
            "Penyakit bercak daun dapat berkembang pada kelembapan tinggi dan daun yang lama basah.",
            ["Buang daun dengan gejala berat.", "Atur jarak tanam agar sirkulasi udara baik.", "Siram pada pangkal tanaman dan hindari daun basah berkepanjangan.", "Gunakan fungisida terdaftar hanya sesuai label serta saran penyuluh."]),
        "Curl_Virus": (
            "Daun dapat menggulung/keriting, mengecil, menguning, dan pertumbuhan tanaman terhambat.",
            "Kelas model mengarah pada gejala virus keriting. Identitas virus tidak dapat dipastikan dari kelas ini.",
            "Infeksi virus dapat menyebar melalui bahan tanam terinfeksi dan serangga vektor.",
            ["Cabut tanaman dengan gejala berat sesuai arahan petugas pertanian.", "Pantau dan kendalikan serangga vektor dengan pendekatan pengendalian hama terpadu.", "Gunakan bibit sehat dan bersihkan gulma inang.", "Jangan mengandalkan fungisida untuk mengatasi infeksi virus."]),
        "Nutrition_Deficiency": (
            "Daun dapat menguning, pertumbuhan terhambat, atau muncul perubahan warna; pola spesifik bergantung unsur hara yang kurang.",
            "Model hanya mengelompokkan citra sebagai dugaan kekurangan unsur hara dan tidak menentukan unsur yang kurang.",
            "Dapat berkaitan dengan ketersediaan unsur hara, pH tanah, kondisi akar, atau gangguan penyerapan air dan nutrisi.",
            ["Periksa pH, drainase, dan kondisi akar; lakukan uji tanah/daun bila tersedia.", "Tentukan jenis dan dosis pupuk berdasarkan hasil uji serta rekomendasi penyuluh.", "Hindari pemupukan berlebihan tanpa mengetahui unsur yang kurang.", "Amati respons pertumbuhan setelah perbaikan pemupukan."]),
        "Powdery_Mildew": (
            "Dapat tampak lapisan putih seperti tepung pada permukaan daun; daun dapat menguning atau mengering.",
            "Kelas model mengarah pada embun tepung yang umumnya berkaitan dengan jamur penyebab powdery mildew; perlu verifikasi lapangan.",
            "Perkembangan penyakit dipengaruhi kondisi lingkungan, sirkulasi udara, dan sumber inokulum.",
            ["Buang daun yang terinfeksi berat dan bersihkan sisa tanaman.", "Atur jarak tanam untuk memperbaiki sirkulasi udara.", "Pantau tanaman secara berkala.", "Jika fungisida diperlukan, pilih produk terdaftar untuk cabai dan sasaran tersebut; ikuti label."]),
    }
    if class_name in chili_content:
        return chili_content[class_name]
    if condition == "sehat":
        return ("Tidak terlihat gejala penyakit pada kelas hasil model.",
                "Tidak teridentifikasi gangguan pada citra yang dianalisis.",
                "Hasil model mengelompokkan tanaman sebagai sehat. Tetap lakukan pemantauan rutin.",
                GENERAL_STEPS["sehat"])
    low = class_name.lower()
    if "bacterial" in low:
        kind = "bakteri"
        cause = "Diduga berkaitan dengan infeksi bakteri; konfirmasi lapangan diperlukan karena gejala dapat menyerupai gangguan lain."
        symptoms = "Bercak atau nekrosis pada jaringan daun; bentuk dan pola gejala dapat berbeda menurut tanaman."
    elif "virus" in low or "curl" in low or "mosaic" in low:
        kind = "virus"
        cause = "Infeksi virus tanaman; beberapa virus dapat ditularkan oleh serangga vektor atau bahan tanam terinfeksi."
        symptoms = "Dapat terlihat perubahan warna, mosaik, keriting, kerdil, atau perubahan bentuk daun."
    elif "spider" in low or "mite" in low:
        kind = "hama"
        cause = "Serangan tungau; periksa bagian bawah daun untuk memastikan keberadaan hama."
        symptoms = "Daun dapat berbintik pucat, menguning, mengering, atau menunjukkan jaring halus."
    elif "potassium" in low:
        kind = "gangguan_hara"
        cause = "Kemungkinan ketersediaan kalium tidak mencukupi atau penyerapan terganggu; perlu verifikasi kondisi tanah."
        symptoms = "Gejala dapat berupa klorosis atau nekrosis pada tepi daun dan pertumbuhan kurang optimal."
    else:
        kind = "jamur"
        cause = "Diduga disebabkan patogen jamur/oomycete sesuai kelas model; kelembapan dan sisa tanaman terinfeksi dapat berperan."
        symptoms = "Dapat muncul bercak, pustula, lapisan seperti kapang, atau hawar pada daun sesuai jenis patogen."
    return (symptoms, cause,
            "Keterangan ini merupakan panduan awal berbasis kelas model, bukan diagnosis laboratorium. Periksa gejala langsung dan konsultasikan dengan penyuluh bila serangan meluas.",
            GENERAL_STEPS[kind])


def seed_data(conn: sqlite3.Connection) -> None:
    # Tanaman kentang tidak lagi aktif. Riwayat lamanya dipindahkan ke tabel arsip
    # agar tidak hilang, lalu dihapus dari tabel operasional yang ditampilkan aplikasi.
    conn.execute("""CREATE TABLE IF NOT EXISTS riwayat_prediksi_arsip (
      id INTEGER PRIMARY KEY, tanaman_kode TEXT, nama_tanaman TEXT,
      class_name TEXT, nama_penyakit TEXT, nama_gambar TEXT,
      confidence REAL, waktu TEXT, alasan_arsip TEXT NOT NULL DEFAULT 'Tanaman tidak lagi didukung'
    )""")
    # Migrasi penggantian tanaman Kedelai menjadi Cabai. Riwayat lama
    # dipindahkan ke arsip sebelum data operasional kedelai dihapus.
    conn.execute("""CREATE TABLE IF NOT EXISTS riwayat_prediksi_arsip (
      id INTEGER PRIMARY KEY, tanaman_kode TEXT, nama_tanaman TEXT,
      class_name TEXT, nama_penyakit TEXT, nama_gambar TEXT,
      confidence REAL, waktu TEXT, alasan_arsip TEXT NOT NULL DEFAULT 'Tanaman tidak lagi didukung'
    )""")
    kedelai = conn.execute("SELECT id,nama FROM tanaman WHERE kode='kedelai'").fetchone()
    if kedelai:
        conn.execute("""INSERT OR IGNORE INTO riwayat_prediksi_arsip
          (id,tanaman_kode,nama_tanaman,class_name,nama_penyakit,nama_gambar,confidence,waktu,alasan_arsip)
          SELECT r.id,'kedelai',?,p.class_name,p.nama_penyakit,r.nama_gambar,r.confidence,r.waktu,
                 'Kedelai digantikan oleh Cabai'
          FROM riwayat_prediksi r LEFT JOIN penyakit p ON p.id=r.penyakit_id
          WHERE r.tanaman_id=?""", (kedelai["nama"], kedelai["id"]))
        conn.execute("DELETE FROM riwayat_prediksi WHERE tanaman_id=?", (kedelai["id"],))
        old_disease_ids = [r["id"] for r in conn.execute(
            "SELECT id FROM penyakit WHERE tanaman_id=?", (kedelai["id"],))]
        if old_disease_ids:
            placeholders = ",".join("?" for _ in old_disease_ids)
            conn.execute(f"DELETE FROM penyakit_produk WHERE penyakit_id IN ({placeholders})", old_disease_ids)
            conn.execute(f"DELETE FROM penyakit_obat WHERE penyakit_id IN ({placeholders})", old_disease_ids)
            conn.execute(f"DELETE FROM penanganan WHERE penyakit_id IN ({placeholders})", old_disease_ids)
        conn.execute("DELETE FROM penyakit WHERE tanaman_id=?", (kedelai["id"],))
        conn.execute("DELETE FROM tanaman WHERE id=?", (kedelai["id"],))

    kentang = conn.execute("SELECT id,nama FROM tanaman WHERE kode='kentang'").fetchone()
    if kentang:
        conn.execute("""INSERT OR IGNORE INTO riwayat_prediksi_arsip
          (id,tanaman_kode,nama_tanaman,class_name,nama_penyakit,nama_gambar,confidence,waktu)
          SELECT r.id,'kentang',?,p.class_name,p.nama_penyakit,r.nama_gambar,r.confidence,r.waktu
          FROM riwayat_prediksi r LEFT JOIN penyakit p ON p.id=r.penyakit_id
          WHERE r.tanaman_id=?""", (kentang["nama"], kentang["id"]))
        conn.execute("DELETE FROM riwayat_prediksi WHERE tanaman_id=?", (kentang["id"],))
        conn.execute("DELETE FROM penyakit WHERE tanaman_id=?", (kentang["id"],))
        conn.execute("DELETE FROM tanaman WHERE id=?", (kentang["id"],))

    for code, (name, classes) in PLANTS.items():
        conn.execute("INSERT INTO tanaman(kode,nama) VALUES(?,?) ON CONFLICT(kode) DO UPDATE SET nama=excluded.nama", (code, name))
        plant_id = conn.execute("SELECT id FROM tanaman WHERE kode=?", (code,)).fetchone()["id"]
        for index, class_name in enumerate(classes):
            label, condition = FRIENDLY[class_name]
            conn.execute("""INSERT INTO penyakit(tanaman_id,class_index,class_name,nama_penyakit,kondisi)
              VALUES(?,?,?,?,?) ON CONFLICT(class_name) DO UPDATE SET
              tanaman_id=excluded.tanaman_id,class_index=excluded.class_index,
              nama_penyakit=excluded.nama_penyakit,kondisi=excluded.kondisi""",
              (plant_id, index, class_name, label, condition))
            disease_id = conn.execute("SELECT id FROM penyakit WHERE class_name=?", (class_name,)).fetchone()["id"]
            symptoms, cause, description, steps = _class_content(class_name, condition)
            conn.execute("UPDATE penyakit SET gejala=?,penyebab=?,deskripsi=? WHERE id=?", (symptoms, cause, description, disease_id))
            # Seed penanganan idempotent: isi hanya bila belum ada.
            if not conn.execute("SELECT 1 FROM penanganan WHERE penyakit_id=? LIMIT 1", (disease_id,)).fetchone():
                for order, step in enumerate(steps, 1):
                    conn.execute("INSERT INTO penanganan(penyakit_id,langkah,urutan) VALUES(?,?,?)", (disease_id, step, order))

    for p in PRODUCTS:
        conn.execute("""INSERT INTO produk(kode,nama,kategori,deskripsi,harga,harga_promo,stok)
          VALUES(?,?,?,?,?,?,?) ON CONFLICT(kode) DO UPDATE SET
          nama=excluded.nama,kategori=excluded.kategori,deskripsi=excluded.deskripsi,
          harga=excluded.harga,harga_promo=excluded.harga_promo""", p)
    # Rekomendasi awal hanya kategori umum, bukan klaim bahwa produk tertentu menyembuhkan.
    # Stok tidak ditimpa pada database yang sudah ada.
    recommendations = {
        "fungisida": ["p1", "p2", "p3"],
        "insektisida": ["p4", "p5"],
        "pupuk": ["p6", "p7"],
    }
    for row in conn.execute("""SELECT p.id,p.class_name,p.kondisi FROM penyakit p
                              JOIN tanaman t ON t.id=p.tanaman_id WHERE t.kode='cabai'"""):
        if row["class_name"] == "Nutrition_Deficiency":
            conn.execute("DELETE FROM penyakit_produk WHERE penyakit_id=?", (row["id"],))

    for row in conn.execute("SELECT id,class_name,kondisi FROM penyakit"):
        if row["kondisi"] == "sehat":
            continue
        low = row["class_name"].lower()
        # Jangan merekomendasikan fungisida untuk virus/bakteri. Data produk
        # katalog juga berstatus perlu_verifikasi sebelum benar-benar dijual.
        if "potassium" in low or "nutrition" in low:
            keys = ["pupuk"]
        elif "spider" in low or "mite" in low:
            keys = ["insektisida"]
        elif any(term in low for term in ["virus", "bacterial"]):
            keys = []
        else:
            keys = ["fungisida"]
        for key in keys:
            for product_code in recommendations[key]:
                conn.execute("INSERT OR IGNORE INTO penyakit_produk(penyakit_id,produk_kode,catatan) VALUES(?,?,?)",
                             (row["id"], product_code, "Rekomendasi kategori awal. Verifikasi komoditas, sasaran, registrasi, bahan aktif, dan label sebelum penggunaan."))


def migrate() -> None:
    conn = connect()
    try:
        conn.execute("BEGIN")
        migration_1(conn)
        migration_2(conn)
        seed_data(conn)
        conn.commit()
    except Exception:
        conn.rollback()
        raise
    finally:
        conn.close()


def database_summary() -> dict:
    conn = connect()
    try:
        return {
            "plants": [dict(r) for r in conn.execute("SELECT kode,nama FROM tanaman ORDER BY id")],
            "disease_classes": conn.execute("SELECT COUNT(*) FROM penyakit").fetchone()[0],
            "products": conn.execute("SELECT COUNT(*) FROM produk WHERE aktif=1").fetchone()[0],
            "handling_steps": conn.execute("SELECT COUNT(*) FROM penanganan").fetchone()[0],
            "history": conn.execute("SELECT COUNT(*) FROM riwayat_prediksi").fetchone()[0],
            "migrations": [r[0] for r in conn.execute("SELECT version FROM schema_migrations ORDER BY version")],
        }
    finally:
        conn.close()


if __name__ == "__main__":
    migrate()
    print("Database Tani Sehat berhasil dimigrasikan.")
    print(database_summary())

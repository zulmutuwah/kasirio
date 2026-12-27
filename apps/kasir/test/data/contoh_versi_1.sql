-- Data karangan yang dibuat oleh aplikasi versi tabel 1.
-- Jangan diubah: dipakai untuk menguji pembaruan data lama.
CREATE TABLE "usaha" ("id" TEXT NOT NULL, "dibuat_pada" INTEGER NOT NULL, "diubah_pada" INTEGER NOT NULL, "dihapus_pada" INTEGER NULL, "nama" TEXT NOT NULL, "jenis" TEXT NULL, PRIMARY KEY ("id")) STRICT;
CREATE TABLE "toko" ("id" TEXT NOT NULL, "dibuat_pada" INTEGER NOT NULL, "diubah_pada" INTEGER NOT NULL, "dihapus_pada" INTEGER NULL, "usaha_id" TEXT NOT NULL REFERENCES usaha (id), "nama" TEXT NOT NULL, "telepon" TEXT NULL, "alamat" TEXT NULL, "kota" TEXT NULL, "motto" TEXT NULL, "penanggung_jawab" TEXT NULL, PRIMARY KEY ("id")) STRICT;
CREATE TABLE "perangkat" ("id" TEXT NOT NULL, "dibuat_pada" INTEGER NOT NULL, "diubah_pada" INTEGER NOT NULL, "dihapus_pada" INTEGER NULL, "usaha_id" TEXT NOT NULL REFERENCES usaha (id), "toko_id" TEXT NOT NULL REFERENCES toko (id), "kode" TEXT NOT NULL, "nama" TEXT NOT NULL, "terakhir_terhubung" INTEGER NULL, PRIMARY KEY ("id"), UNIQUE ("toko_id", "kode")) STRICT;
CREATE TABLE "staf" ("id" TEXT NOT NULL, "dibuat_pada" INTEGER NOT NULL, "diubah_pada" INTEGER NOT NULL, "dihapus_pada" INTEGER NULL, "usaha_id" TEXT NOT NULL REFERENCES usaha (id), "nama" TEXT NOT NULL, "peran" TEXT NOT NULL, "aktif" INTEGER NOT NULL DEFAULT 1 CHECK ("aktif" IN (0, 1)), "pin_hash" TEXT NULL, "kode_pemulihan_hash" TEXT NULL, "kode_pemulihan_dipastikan" INTEGER NOT NULL DEFAULT 0 CHECK ("kode_pemulihan_dipastikan" IN (0, 1)), PRIMARY KEY ("id")) STRICT;
CREATE TABLE "aktivitas" ("id" TEXT NOT NULL, "usaha_id" TEXT NOT NULL REFERENCES usaha (id), "toko_id" TEXT NOT NULL REFERENCES toko (id), "perangkat_id" TEXT NOT NULL REFERENCES perangkat (id), "staf_id" TEXT NOT NULL REFERENCES staf (id), "disetujui_oleh" TEXT NULL REFERENCES staf (id), "tindakan" TEXT NOT NULL, "keterangan" TEXT NULL, "dibuat_pada" INTEGER NOT NULL, PRIMARY KEY ("id")) STRICT;
CREATE TABLE "percobaan_pin" ("staf_id" TEXT NOT NULL REFERENCES staf (id), "salah" INTEGER NOT NULL, "tunggu_sampai" INTEGER NULL, PRIMARY KEY ("staf_id")) STRICT;
CREATE INDEX staf_usaha ON staf (usaha_id);
CREATE INDEX aktivitas_waktu ON aktivitas (usaha_id, dibuat_pada);
CREATE TABLE "perangkat_ini" ("id" INTEGER NOT NULL CHECK("id" = 1), "perangkat_id" TEXT NOT NULL REFERENCES perangkat (id), "staf_id" TEXT NULL REFERENCES staf (id), PRIMARY KEY ("id")) STRICT;
CREATE INDEX toko_usaha ON toko (usaha_id);
CREATE TABLE "pengaturan" ("id" TEXT NOT NULL, "dibuat_pada" INTEGER NOT NULL, "diubah_pada" INTEGER NOT NULL, "dihapus_pada" INTEGER NULL, "usaha_id" TEXT NOT NULL REFERENCES usaha (id), "lingkup" TEXT NOT NULL, "pemilik_id" TEXT NOT NULL, "kunci" TEXT NOT NULL, "nilai" TEXT NOT NULL, PRIMARY KEY ("id"), UNIQUE ("pemilik_id", "kunci")) STRICT;
INSERT INTO "usaha" VALUES ('01a2b585-1e09-7d4e-964c-5eeb52931929', 1798272001000, 1798272001000, NULL, 'Toko Kenanga', 'kelontong');
INSERT INTO "toko" VALUES ('01a2b585-1e0b-72b3-9ead-f4077fc0067c', 1798272001000, 1798272001000, NULL, '01a2b585-1e09-7d4e-964c-5eeb52931929', 'Toko Kenanga', '0812-0000-0001', 'Jl. Contoh No. 1, dekat ''pasar''', NULL, NULL, NULL);
INSERT INTO "perangkat" VALUES ('01a2b585-1e0b-745e-aff6-57a240d47ee2', 1798272001000, 1798272001000, NULL, '01a2b585-1e09-7d4e-964c-5eeb52931929', '01a2b585-1e0b-72b3-9ead-f4077fc0067c', 'A1', 'Perangkat A1', NULL);
INSERT INTO "staf" VALUES ('01a2b585-1e0b-7b36-af57-be86a94acd9b', 1798272001000, 1798272001000, NULL, '01a2b585-1e09-7d4e-964c-5eeb52931929', 'Kasir Utama', 'pemilik', 1, 'argon2id$19456$2$Z2FyYW0=$cGlu', 'argon2id$19456$2$Z2FyYW0=$a29kZQ==', 1);
INSERT INTO "staf" VALUES ('01a2b585-1e46-72dd-ba8a-9fb4e84d9d41', 1798272003000, 1798272003000, NULL, '01a2b585-1e09-7d4e-964c-5eeb52931929', 'Sari', 'kasir', 1, 'argon2id$19456$2$Z2FyYW0=$c2FyaQ==', NULL, 0);
INSERT INTO "aktivitas" VALUES ('01a2b585-1e33-745e-92e8-257505785f91', '01a2b585-1e09-7d4e-964c-5eeb52931929', '01a2b585-1e0b-72b3-9ead-f4077fc0067c', '01a2b585-1e0b-745e-aff6-57a240d47ee2', '01a2b585-1e0b-7b36-af57-be86a94acd9b', NULL, 'toko_dibuat', 'Toko Kenanga', 1798272002000);
INSERT INTO "aktivitas" VALUES ('01a2b585-1e54-7f0a-a931-bd88cb8828e4', '01a2b585-1e09-7d4e-964c-5eeb52931929', '01a2b585-1e0b-72b3-9ead-f4077fc0067c', '01a2b585-1e0b-745e-aff6-57a240d47ee2', '01a2b585-1e0b-7b36-af57-be86a94acd9b', NULL, 'pengaturan_diubah', 'contoh: true', 1798272005000);
INSERT INTO "percobaan_pin" VALUES ('01a2b585-1e0b-7b36-af57-be86a94acd9b', 2, NULL);
INSERT INTO "perangkat_ini" VALUES (1, '01a2b585-1e0b-745e-aff6-57a240d47ee2', '01a2b585-1e0b-7b36-af57-be86a94acd9b');
INSERT INTO "pengaturan" VALUES ('01a2b585-1e51-73a1-82a3-406478cc78d3', 1798272004000, 1798272004000, NULL, '01a2b585-1e09-7d4e-964c-5eeb52931929', 'toko', '01a2b585-1e0b-72b3-9ead-f4077fc0067c', 'contoh', 'true');
CREATE TRIGGER aktivitas_tidak_diubah BEFORE UPDATE ON aktivitas BEGIN SELECT RAISE (ABORT, 'aktivitas tidak boleh diubah'); END;
CREATE TRIGGER aktivitas_tidak_dihapus BEFORE DELETE ON aktivitas BEGIN SELECT RAISE (ABORT, 'aktivitas tidak boleh dihapus'); END;
PRAGMA user_version = 1;

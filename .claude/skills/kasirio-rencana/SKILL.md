---
name: kasirio-rencana
description: Wajib dipakai sebelum mengubah apa pun di repo Kasirio (kode, data, dokumen aturan, atau paket). Berisi langkah memeriksa posisi kerja, format rencana, dan pertanyaan persetujuan.
---

# Rencana kerja Kasirio

## Sebelum menulis rencana

1. `git fetch origin` dan `gh pr list`. Kalau pekerjaannya sudah punya branch atau PR, tanyakan pemilik.
2. Cari pekerjaannya di `docs/RENCANA.md`. Kalau tidak ada, sebutkan itu di rencana.
3. Baca bagian terkait di `docs/ATURAN-BISNIS.md` dan `docs/KEPUTUSAN.md`.
4. Kalau bagiannya bertanda **[?]**, tanyakan dulu. Jangan memilih sendiri.

## Isi rencana

- **Tujuan:** satu kalimat, dari sisi pemakai.
- **Yang dibuat** dan **yang tidak dibuat**.
- **Aturan yang dipakai:** judul bagian di ATURAN-BISNIS.md.
- **Layar:** kode layar di PETA-LAYAR.md.
- **Dampak ke data:** tabel baru, kolom baru, atau perubahan data lama.
- **Paket baru:** nama dan alasannya, atau "tidak ada".
- **Cara menguji.**
- **Yang belum pasti.**

Akhiri dengan: *"Apakah hasil review ini disetujui atau ditolak/ada revisi?"* Lalu tunggu jawaban pemilik.

## Setelah disetujui

- Buat branch dari `main`. Satu PR untuk satu tujuan.
- Kalau pekerjaannya membesar, berhenti dan minta persetujuan lagi.
- Perbarui dokumen yang terpengaruh dan centang RENCANA.md di PR yang sama.
- Jangan menggabungkan PR tanpa persetujuan pemilik.

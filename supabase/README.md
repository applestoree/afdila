# Supabase Backend

Folder ini mengikuti struktur dasar local development Supabase CLI.

## Struktur

```text
supabase/
├── config.toml
├── README.md
├── migrations/
│   ├── .gitkeep
│   └── 20261205220000_create_afdila_whatsapp_schema.sql
├── functions/
│   └── .gitkeep
└── tests/
    └── database/
```

## Database migration

Migration awal untuk MVP WhatsApp tersedia di:

`migrations/20261205220000_create_afdila_whatsapp_schema.sql`

Migration tersebut mendefinisikan:

- `afdila_contacts` — kontak WhatsApp berdasarkan `wa_id`.
- `afdila_conversations` — satu percakapan permanen untuk setiap kontak.
- `afdila_messages` — pesan teks masuk/keluar dan status pesan.
- `afdila_webhook_events` — catatan event webhook untuk idempotensi, retry, dan audit pemrosesan.

Migration juga menambahkan foreign key, unique/check constraints, index, trigger `updated_at`, RLS, serta pencabutan akses langsung dari role browser `anon` dan `authenticated`. Akses database ditujukan melalui trusted Edge Functions dengan `service_role`.

**Penting:** file migration sudah disimpan di GitHub, tetapi belum dijalankan pada database lokal maupun remote. Jangan menjalankan `supabase db push` ke project remote tanpa approval deployment terpisah.

## Penempatan komponen

- **Database:** definisi schema PostgreSQL (tabel, relasi, constraint, index) ditulis melalui SQL migration.
- **SQL:** simpan setiap perubahan database sebagai file berurutan di `migrations/`.
- **RLS Policies:** definisikan bersama tabel terkait di migration SQL; aktifkan RLS pada setiap tabel di exposed schema dan tambahkan policy sesuai model akses.
- **Edge Functions:** satu folder per function di `functions/`, dengan entry point `index.ts`. Gunakan nama function ber-hyphen dan prefix proyek `afdila-`.
- **Tests:** letakkan pengujian database di `tests/database/`.
- **Seed:** `seed.sql` bersifat opsional dan hanya untuk data development/test; jangan masukkan data produksi atau rahasia.

## Aturan proyek

- Ikuti baseline di `../docs/REQUIREMENTS.md`.
- Prefix tabel/database: `afdila_`.
- Prefix Edge Function: `afdila-`.
- Supabase Auth tidak digunakan pada baseline v1.0.
- Jangan memberikan akses anon CRUD tanpa batas ke data kontak, percakapan, atau pesan privat.
- Jangan menyimpan secret atau file `.env` ke Git.
- Jangan deploy atau mengubah project Supabase remote tanpa approval terpisah.

## Catatan keamanan dan Realtime

- Tidak ada policy RLS untuk role browser pada migration awal; akses browser langsung ditolak.
- `service_role` hanya boleh digunakan di lingkungan server/Edge Function dan tidak boleh dikirim ke client.
- Supabase Channels belum dimasukkan ke publication pada migration ini. Otorisasi private channel untuk sesi berbasis PIN harus diverifikasi terlebih dahulu; nama channel atau PIN UI saja bukan mekanisme otorisasi.
- Validasi signature webhook Meta dan deduplikasi event dilakukan di Edge Function, bukan dengan mempercayai payload client.

## Status

Scaffold Supabase sudah tersedia. Migration schema awal sudah ditulis dan di-commit ke branch `main`, tetapi belum diaplikasikan atau diuji terhadap database.

# Supabase Backend

Folder ini mengikuti struktur dasar local development Supabase CLI.

## Struktur

```text
supabase/
├── config.toml
├── README.md
├── migrations/
│   └── [timestamp]_[description].sql
├── functions/
│   └── [function-name]/
│       └── index.ts
├── tests/
│   └── database/
└── seed.sql                 # opsional, untuk data development/test
```

## Penempatan komponen

- **Database:** definisi schema PostgreSQL (tabel, relasi, constraint, index) ditulis melalui SQL migration.
- **SQL:** simpan setiap perubahan database sebagai file berurutan di `migrations/`.
- **RLS Policies:** definisikan bersama tabel terkait di migration SQL yang sama; aktifkan RLS pada setiap tabel di exposed schema dan tambahkan policy sesuai model akses.
- **Edge Functions:** satu folder per function di `functions/`, dengan entry point `index.ts`. Gunakan nama function ber-hyphen dan prefix proyek `afdila-`.
- **Tests:** letakkan pengujian database di `tests/database/`. Pengujian Edge Function dapat diletakkan dekat function atau mengikuti pola test yang ditetapkan kemudian.
- **Seed:** `seed.sql` bersifat opsional dan hanya untuk data development/test; jangan masukkan data produksi atau rahasia.

## Aturan proyek

- Ikuti baseline di `../docs/REQUIREMENTS.md`.
- Prefix tabel/database: `afdila_`.
- Prefix Edge Function: `afdila-`.
- Supabase Auth tidak digunakan pada baseline v1.0.
- Jangan memberikan akses anon CRUD tanpa batas ke data kontak, percakapan, atau pesan privat.
- Jangan menyimpan secret atau file `.env` ke Git.
- Jangan membuat schema, migration SQL, Edge Function, atau RLS policy implementatif sebelum desain dan scope implementasi mendapat approval.
- Jangan deploy atau mengubah project Supabase remote tanpa approval terpisah.

## Catatan

Database schema dan RLS bukan dua sistem folder terpisah dalam alur migration standar Supabase. Keduanya dikelola sebagai perubahan SQL yang terversi di `migrations/`. Folder ini saat ini hanya scaffold; belum ada schema atau backend yang diimplementasikan.

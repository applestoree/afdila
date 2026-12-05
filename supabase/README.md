# Supabase Backend

Folder ini menjadi root untuk konfigurasi dan pengembangan backend Supabase proyek Afdila.

## Status

Struktur dasar saja. Belum ada schema database, migration, Edge Function, policy RLS, seed, atau konfigurasi deployment.

## Struktur

- `config.toml` — konfigurasi dasar Supabase CLI.
- `migrations/` — disiapkan untuk migration SQL.
- `functions/` — disiapkan untuk Supabase Edge Functions.

## Aturan

- Ikuti baseline requirement di `../docs/REQUIREMENTS.md`.
- Prefix tabel/database: `afdila_`.
- Prefix Edge Function: `afdila-`.
- Jangan menambahkan tabel, function, policy, secrets, atau konfigurasi production tanpa requirement dan approval.
- Jangan menyimpan secret atau file `.env` ke Git.

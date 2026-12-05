# AI Agent Supabase WhatsApp — Requirement v1.0

**Status:** Baseline approved for documentation and design. Implementation approval remains separate.

## 1. Tujuan

Membangun backend WhatsApp Business berbasis Supabase untuk satu bisnis dan satu nomor WhatsApp Business, dengan cakupan MVP pesan teks.

## 2. Scope wajib

- Satu bisnis.
- Satu WhatsApp Business number.
- Satu phone_number_id.
- WhatsApp Cloud API resmi dari Meta.
- Pesan teks masuk dan keluar.
- Penerimaan webhook pesan dan status pesan.
- Penyimpanan data percakapan/pesan yang diperlukan untuk MVP.
- Supabase Edge Functions untuk operasi server-side.
- Supabase Channels sebagai pilihan teknologi Realtime.
- Global PIN 6 digit untuk mengunci seluruh aplikasi.
- Dokumentasi, audit keamanan, pengujian, dan verifikasi sebelum rilis.

## 3. Keputusan arsitektur

| Area | Keputusan |
|---|---|
| Backend | Supabase |
| Provider messaging | Meta WhatsApp Cloud API |
| Account model | Single business |
| WhatsApp number | Single number / single phone_number_id |
| Authentication | Supabase Auth tidak digunakan |
| App gate | Global secret PIN 6 digit |
| Session | Temporary server-verified session/token |
| Realtime | Supabase Channels |
| MVP | Text Only |
| Database prefix | afdila_ |
| Edge Function prefix | afdila- |

## 4. PIN dan sesi aplikasi

1. PIN 6 digit melindungi seluruh aplikasi, bukan hanya halaman Settings.
2. PIN diverifikasi melalui Supabase Edge Function.
3. PIN plaintext tidak boleh disimpan atau dicatat di log.
4. Simpan verifier/hash yang sesuai untuk secret berentropi rendah; gunakan salt dan pendekatan derivasi yang tahan brute-force, bukan hash cepat tanpa proteksi.
5. Batasi percobaan, terapkan jeda/lockout, dan catat metadata keamanan secukupnya tanpa mencatat PIN.
6. Setelah validasi berhasil, server menerbitkan sesi sementara yang memiliki masa berlaku.
7. Semua operasi privat harus memvalidasi sesi di sisi server.
8. Aplikasi otomatis terkunci saat sesi kedaluwarsa atau kondisi auto-lock yang ditetapkan.
9. PIN UI gate saja bukan kontrol keamanan backend.

## 5. Security constraints

- Jangan membuka anon CRUD tanpa batas untuk kontak, percakapan, atau pesan privat.
- Jangan menaruh Meta access token, App Secret, Supabase service role key, atau secret lain di browser/client.
- Webhook yang dapat dijangkau publik tidak berarti database boleh diakses publik.
- Verifikasi keaslian webhook Meta menggunakan mekanisme dan format signature terkini yang didokumentasikan Meta.
- Jangan mempercayai nilai user ID, session, atau authorization yang hanya dikirim oleh client tanpa validasi server.
- Jangan menganggap Supabase Channels aman untuk data privat sebelum authorization dan pembatasan akses dibuktikan.
- Gunakan prinsip least privilege, RLS, validasi input, dan error handling yang tidak membocorkan secret.

## 6. Realtime — GAP yang wajib ditutup

Supabase Channels dipilih, tetapi mekanisme otorisasi aman tanpa Supabase Auth belum diputuskan/terverifikasi. Sebelum implementasi channel privat, lakukan riset terhadap dokumentasi Supabase terkini dan buktikan bagaimana temporary session dari PIN diverifikasi untuk join, subscribe, broadcast, dan menerima event. Jangan menganggap client-only PIN atau channel name rahasia sebagai authorization. Jika tidak ada pola yang didukung dan aman, ajukan alternatif untuk keputusan pengguna; jangan mengganti pilihan secara diam-diam.

## 7. Idempotensi dan status pesan

- Gunakan identifier provider yang stabil untuk mencegah pemrosesan webhook duplikat.
- Simpan status pesan dari webhook status sebagai sumber status delivery/read/failed sesuai payload Meta.
- Penerimaan HTTP/API dari Meta bukan bukti pesan sudah terkirim atau diterima.
- Tangani retry, event duplikat, event tidak berurutan, dan payload tidak dikenal secara aman.

## 8. Naming

- Nama tabel/database menggunakan prefix afdila_.
- Nama Edge Function menggunakan prefix afdila-.
- Jangan mengubah nama tabel, kolom, endpoint, route, atau identifier yang sudah disetujui tanpa requirement change.

## 9. Di luar scope MVP

- Media (gambar, audio, video, dokumen).
- Template message.
- Campaign, broadcast, bulk messaging.
- WhatsApp Flows.
- Multi-tenant atau multi-business.
- Multi-number.
- Supabase Auth, user registration, dan user management.
- Fitur lain yang belum disetujui sebagai requirement baru.

## 10. Workflow dan approval

Audit → Diskusi → GAP → Rekomendasi → Final Requirement → Approval → Implementation → Audit/Test → Commit → Pull Request → Merge.

- Persetujuan dokumentasi ini bukan persetujuan implementasi backend.
- Persetujuan implementasi bukan persetujuan deployment production.
- Pengiriman pesan uji memerlukan persetujuan terpisah yang menyebut penerima dan isi pesan secara tepat.
- Perubahan destructive, perubahan security policy, perubahan production, dan deployment memerlukan persetujuan eksplisit.
- Utamakan migration additive dan pertahankan identifier yang ada.

## 11. Definition of Done untuk desain

- Semua requirement wajib terdokumentasi.
- GAP authorization Realtime ditandai secara eksplisit dan tidak ditutupi asumsi.
- Seluruh secrets server-side.
- Rencana RLS dan session validation terdokumentasi.
- Webhook authenticity, idempotency, dan status lifecycle tercakup.
- Tidak ada fitur di luar scope yang diimplementasikan.

## 12. Sumber resmi

- Supabase Edge Functions: https://supabase.com/docs/guides/functions
- Supabase Database Security: https://supabase.com/docs/guides/database/secure-data
- Supabase Realtime: https://supabase.com/docs/guides/realtime
- Meta WhatsApp Cloud API: https://developers.facebook.com/docs/whatsapp/cloud-api/
- Meta Webhooks: https://developers.facebook.com/docs/graph-api/webhooks/

Dokumentasi resmi harus diperiksa ulang pada saat implementasi. Catat tanggal pemeriksaan, versi API, serta bagian dokumentasi yang digunakan.

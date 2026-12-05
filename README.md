# AI Agent Supabase WhatsApp

Dokumentasi dan Skills untuk merancang, mengaudit, mengimplementasikan, menguji, dan mengamankan backend WhatsApp Cloud API berbasis Supabase.

## Baseline v1.0

- Satu bisnis dan satu nomor WhatsApp Business.
- Satu phone_number_id.
- MVP Text Only: pesan teks masuk/keluar dan status pesan.
- Supabase Auth tidak digunakan.
- Akses aplikasi dilindungi PIN global 6 digit dengan sesi sementara yang diverifikasi server-side.
- Supabase Channels dipilih untuk Realtime; mekanisme otorisasi channel yang aman tanpa Supabase Auth masih menjadi GAP teknis yang wajib diselesaikan sebelum implementasi Realtime privat.
- Prefix tabel/database: afdila_.
- Prefix Edge Function: afdila-.
- Tidak ada implementasi atau perubahan production tanpa approval eksplisit.

## Struktur

- plugin.json — manifest plugin skills-only.
- docs/REQUIREMENTS.md — sumber requirement dan keputusan v1.0.
- skills/supabase-whatsapp/SKILL.md — master orchestrator.
- skills/database-architect/SKILL.md — desain database dan RLS.
- skills/edge-functions/SKILL.md — Supabase Edge Functions.
- skills/whatsapp-cloud-api/SKILL.md — integrasi Meta Cloud API.
- skills/webhook-engineer/SKILL.md — webhook, verifikasi, idempotensi.
- skills/realtime-engineer/SKILL.md — Supabase Channels dan authorization.
- skills/security-auditor/SKILL.md — audit keamanan menyeluruh.

## Workflow

Audit → Requirements/GAP → Rekomendasi → Final Requirement → Approval → Implementation → Audit/Test → Commit/PR/Merge.

Persetujuan untuk satu tahap tidak otomatis menjadi persetujuan untuk tahap berikutnya, production deployment, pengiriman pesan WhatsApp, atau perubahan destructive.

## Sumber resmi

- Supabase Functions: https://supabase.com/docs/guides/functions
- Supabase Database Security: https://supabase.com/docs/guides/database/secure-data
- Supabase Realtime: https://supabase.com/docs/guides/realtime
- Meta WhatsApp Cloud API: https://developers.facebook.com/docs/whatsapp/cloud-api/
- Meta Webhooks: https://developers.facebook.com/docs/graph-api/webhooks/

Dokumentasi resmi terkini wajib diperiksa sebelum menulis kode deployable karena versi API, payload, header, dan perilaku platform dapat berubah.

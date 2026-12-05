# Realtime Authorization — Technical Audit & Design Proposal

**Status:** Research completed; design proposal only. No database, project setting, secret, or production configuration has been changed.
**Reviewed:** 2026-12-05
**Baseline:** AI Agent Supabase WhatsApp Requirement v1.0
**Scope:** Single business, one WhatsApp number, Text Only, no Supabase Auth user/login flow, global six-digit PIN, Supabase Channels.

## 1. Executive finding

Supabase Realtime supports channel authorization using JWT claims and Row Level Security policies on `realtime.messages`. The client can provide the access token used for channel authorization with `supabase.realtime.setAuth(token)`. Private channel enforcement requires setting the channel to `private: true` and disabling the project's **Allow public access** setting.

A token is not trusted merely because the application generated it. Supabase must be able to validate its signature and claims. The supported third-party-auth integration requires an HTTPS OIDC issuer, asymmetric JWT signatures, a `kid` header, and a `role` claim. Symmetric HS256 tokens are not supported for this third-party-auth integration.

Supabase's documentation also says Supabase Auth cannot currently be disabled when using third-party auth. This does not require building a Supabase Auth login/user-management experience, but it means the platform Auth service and third-party provider integration remain part of the trust path. If the requirement means that the Supabase Auth service itself must be disabled, this approach is incompatible and a different Realtime authorization architecture must be selected.

## 2. Verified platform behavior

1. Realtime Authorization uses RLS policies on `realtime.messages` to control Broadcast and Presence operations.
2. Authorization is evaluated when a client joins a channel, using RLS, JWT claims, request headers, and the requested topic.
3. The client must create a private channel with `config: { private: true }`.
4. The project's Realtime **Allow public access** setting must be disabled to enforce private channels.
5. The JavaScript client reference documents `realtime.setAuth(token)` as setting the JWT used for channel subscription authorization and Realtime RLS. An access-token callback is called on connect and heartbeat; the token must remain valid past the next callback.
6. Third-party auth requires an HTTPS OIDC discovery endpoint, asymmetric signing, a `kid` header, and a `role` claim. HS256 is not accepted for this integration.
7. Supabase documents that its Auth service cannot currently be disabled when third-party auth is used.

## 3. Recommended candidate architecture

**Candidate: Global PIN → server-verified session → custom OIDC issuer → short-lived asymmetric JWT → Supabase Realtime private channel.**

1. The client submits the six-digit PIN to a rate-limited Edge Function over HTTPS.
2. The Edge Function verifies the PIN against a salted, deliberately expensive verifier. The plaintext PIN is never stored or logged.
3. On success, the server creates a random session identifier and stores its hash/state, expiry, and revocation state in a private server-side table.
4. A trusted issuer signs a short-lived asymmetric JWT. The token includes the OIDC issuer, stable subject for the single operator, audience, issued-at/expiry, `role: authenticated`, a unique token ID, and the session identifier claim. The signing private key remains server-side.
5. Supabase is configured to trust the issuer through its Third-Party Auth / Custom OIDC integration. The issuer exposes HTTPS discovery metadata and a JWKS containing only the public signing key(s).
6. The client supplies the token using `supabase.realtime.setAuth(token)` and joins a channel with `private: true`.
7. RLS policies on `realtime.messages` allow only the expected topic, expected role/issuer, and a currently valid session. Public channel access is disabled.
8. Broadcast payloads contain only minimal change notifications (for example, event type and message identifier), not message body or secrets. The client fetches message content through a private Edge Function that independently validates the session.
9. The server rotates signing keys with a planned overlap and short token lifetimes. Expiry, revocation, socket behavior, and token refresh must be tested rather than assumed.

This is a design candidate, not an implemented or proven integration. In particular, the OIDC issuer hosting, exact claims accepted by the target project, RLS session-check implementation, and revocation behavior must be validated in an isolated non-production project.

## 4. Security constraints

- Never sign user/session tokens with a Supabase service-role key or expose any signing key in the client.
- Never use a `service_role` JWT as the client Realtime identity.
- Never make private message tables publicly readable to make Realtime work.
- Never treat channel-name secrecy, client-side PIN state, or an unsigned client session ID as authorization.
- Keep all message reads/writes behind Edge Functions that validate the session, unless a separately reviewed RLS design proves direct client access safe.
- Store only the minimum session state needed for expiry and revocation; do not store plaintext PINs or raw bearer tokens.
- RLS must reject missing, malformed, expired, revoked, wrong-issuer, wrong-role, and wrong-topic credentials.
- Keep Broadcast and Presence permissions separate and least-privilege. Do not grant client broadcast writes unless the product requires them.
- Define what happens to an already-open WebSocket after session revocation. Do not claim instantaneous revocation without a test proving it.

## 5. Required proof-of-concept test matrix

| Test | Expected result |
|---|---|
| No JWT / malformed JWT | Channel join denied |
| Invalid signature / unknown `kid` | Denied |
| Wrong issuer, audience, or role | Denied |
| Expired token | Denied; active socket behavior recorded |
| Valid token and active session | Private channel join succeeds |
| Revoked session | New join and protected API calls denied |
| Expired/revoked session on an open socket | Behavior measured; no unverified claim of immediate disconnect |
| Public channel attempt | Denied after public access is disabled |
| Wrong topic / guessed topic | Denied |
| Unauthorized Broadcast publish | Denied |
| Unauthorized Broadcast receive | Denied |
| Presence publish/read | Denied unless explicitly permitted |
| Message content requested directly from browser | Denied without server-validated session |
| Token refresh/heartbeat | Valid token accepted; expired token closes or rejects connection as documented |
| Key rotation | Current and overlap keys work; retired key is rejected after overlap |

## 6. Remaining GAPs

- **GAP-R1 — Requirement interpretation:** Confirm whether “Supabase Auth is not used” means no Supabase Auth user/login experience (compatible with a third-party OIDC provider), or the Supabase Auth service must be disabled (not compatible with Supabase's current third-party-auth integration).
- **GAP-R2 — Project identity:** The connected Supabase account currently exposes projects named `Applestoremalaysia` and `apple-trx`; neither is confirmed as the Afdila backend. No project was modified.
- **GAP-R3 — OIDC issuer:** Select and host the issuer endpoints; prove discovery/JWKS and key rotation against the intended Supabase project.
- **GAP-R4 — Claims and RLS:** Prove the exact claims, role mapping, and session validation policy in a disposable/non-production project.
- **GAP-R5 — Revocation:** Establish and test how an already-open Realtime connection is terminated or constrained after session revocation.
- **GAP-R6 — Broadcast delivery model:** Confirm whether Broadcast notifications are sufficient for the MVP UI and keep message bodies on the authenticated Edge Function path.

## 7. Recommendation and decision gate

Proceed with a non-production proof of concept for the custom OIDC issuer and private Broadcast channel only if the intended interpretation of the no-Supabase-Auth requirement permits the Supabase Auth service to validate a third-party OIDC provider.

If the Supabase Auth service must be disabled, do not attempt to mint a custom JWT and assume Realtime will accept it. Keep message data behind server-validated Edge Functions and evaluate a server-mediated realtime delivery option or request approval to revise the authentication constraint.

No production setting, database schema, secret, Edge Function, or WhatsApp integration has been changed by this audit.

## 8. Official references

- Realtime Authorization: https://supabase.com/docs/guides/realtime/authorization
- Realtime Broadcast: https://supabase.com/docs/guides/realtime/broadcast
- JavaScript `realtime.setAuth`: https://supabase.com/docs/reference/javascript/setauth
- Third-party Auth limitations: https://supabase.com/docs/guides/auth/third-party/overview
- Custom OIDC provider: https://supabase.com/docs/guides/auth/third-party/custom-oidc
- JWT signing keys: https://supabase.com/docs/guides/auth/signing-keys
- Supabase Edge Function authorization headers: https://supabase.com/docs/guides/functions/auth-headers

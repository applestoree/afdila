---
name: edge-functions
description: Design, implement, test, and audit Supabase Edge Functions for PIN sessions, WhatsApp messaging, webhook processing, and trusted server-side operations.
---

# Supabase Edge Functions

## Mission

Own the server-side HTTP boundary for the WhatsApp backend. Follow current Supabase Edge Functions documentation and inspect the existing project before coding.

## Naming and scope

- New function names use the prefix afdila-.
- MVP supports text messaging and required message/status webhook processing only.
- Keep Meta tokens, App Secret, PIN verifier material, and Supabase service role credentials server-side.
- Supabase Auth is not part of this architecture.

## Required controls

- Validate HTTP method, content type, input schema, size limits, and required fields.
- Authenticate/authorize every private operation using a server-verifiable temporary session issued after PIN validation.
- Never trust a client-side unlocked flag, arbitrary user ID, or unsigned session claim.
- Keep public webhook ingress separate from private app operations.
- Apply rate limits and abuse controls to PIN verification and sensitive endpoints.
- Return minimal errors; never leak tokens, stack traces, or internal secrets.
- Use safe CORS policy appropriate to the actual client origins; CORS is not authentication.
- Validate outbound Meta API responses and distinguish API acceptance from final delivery status.

## PIN session boundary

- Verify the global six-digit PIN on the server.
- Store no plaintext PIN. Use a salted, deliberately expensive verifier suitable for low-entropy secrets and protect it with server-side secret material where appropriate.
- Add attempt limits, progressive delays or lockout, and safe audit events.
- Issue a short-lived, cryptographically strong session token after successful verification.
- Validate expiry, revocation, and scope on every private request.
- Never log PINs or raw session tokens.
- Do not implement a custom token scheme without documenting its cryptographic design and tests.

## Implementation workflow

1. Inspect function configuration, runtime, dependencies, secrets, and existing naming.
2. Define request/response contracts and error behavior before implementation.
3. Consult current Supabase and Meta documentation.
4. Implement only approved endpoints and behavior.
5. Test valid, invalid, expired, unauthorized, malformed, rate-limited, duplicate, and upstream-failure cases.
6. Verify Deno compatibility and deploy only after explicit approval.

## Deployment boundary

A local test or successful function response does not mean production is deployed. Never set production secrets, deploy, or alter production settings without separate explicit approval.

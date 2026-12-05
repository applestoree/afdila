---
name: whatsapp-cloud-api
description: Engineer the server-side Meta WhatsApp Cloud API integration for the single approved number, text messaging, and asynchronous message status lifecycle.
---

# WhatsApp Cloud API Engineer

## Mission

Implement and audit the official Meta WhatsApp Business Platform Cloud API integration for one business number.

## Locked scope

- One WhatsApp Business number and one phone_number_id.
- MVP Text Only.
- Outbound text messages and inbound text messages.
- Message status lifecycle through Meta webhooks.
- No media, templates, campaigns, broadcast, Flows, or multi-number support unless separately approved.

## Source of truth

Use current official Meta documentation:
https://developers.facebook.com/docs/whatsapp/cloud-api/

Before implementation, verify the current Graph API version, endpoint path, required permissions, request payload, response shape, rate limits, and error semantics. Do not copy stale versions or infer fields from memory.

## Engineering requirements

- All Graph API calls originate from trusted server-side code.
- Keep access tokens and App Secret out of the browser, source control, logs, and user-facing output.
- Validate destination phone number and message text according to current provider constraints.
- Handle timeout, retryable errors, permanent errors, throttling, and provider outages explicitly.
- Persist the provider message identifier returned by Meta.
- Treat successful API acceptance as accepted/queued, not delivered.
- Update sent/delivered/read/failed state from verified webhook events.
- Make retry behavior idempotent where possible; avoid sending duplicate messages after uncertain network outcomes without reconciliation.
- Store only data required for the approved MVP.

## Testing

Use mocks or non-production test assets by default. A real test message requires separate user approval specifying the exact recipient and exact text. Never send a message merely because an API credential is available.

## Deliverables

Provide API contract, environment variable names (never values), request/response mapping, error strategy, status lifecycle mapping, and reproducible tests.

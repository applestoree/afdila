-- Afdila WhatsApp MVP schema
-- Scope: one business, one WhatsApp number, text messages only.
-- Client roles receive no direct table access. Trusted Edge Functions use service_role.
-- Realtime publication is intentionally not configured until private-channel authorization
-- for the PIN-based session model has been validated.

begin;

create table public.afdila_contacts (
  id uuid primary key default gen_random_uuid(),
  wa_id text not null unique,
  name text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint afdila_contacts_wa_id_not_blank check (length(btrim(wa_id)) > 0)
);

create table public.afdila_conversations (
  id uuid primary key default gen_random_uuid(),
  contact_id uuid not null unique
    references public.afdila_contacts(id) on delete restrict,
  last_message_at timestamptz,
  last_inbound_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint afdila_conversations_last_inbound_check
    check (last_inbound_at is null or last_message_at is null or last_inbound_at <= last_message_at)
);

create table public.afdila_messages (
  id uuid primary key default gen_random_uuid(),
  conversation_id uuid not null
    references public.afdila_conversations(id) on delete restrict,
  wamid text unique,
  direction text not null,
  message_type text not null default 'text',
  text_body text not null,
  status text not null,
  meta_timestamp timestamptz,
  error_data jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint afdila_messages_direction_check
    check (direction in ('inbound', 'outbound')),
  constraint afdila_messages_type_check
    check (message_type = 'text'),
  constraint afdila_messages_body_not_blank
    check (length(btrim(text_body)) > 0),
  constraint afdila_messages_status_check
    check (
      (direction = 'inbound' and status = 'received')
      or
      (direction = 'outbound' and status in ('pending', 'sent', 'delivered', 'read', 'failed'))
    )
);

create table public.afdila_webhook_events (
  id uuid primary key default gen_random_uuid(),
  event_key text not null unique,
  event_type text not null,
  wamid text,
  payload jsonb not null,
  processing_status text not null default 'received',
  attempt_count integer not null default 0,
  error_message text,
  received_at timestamptz not null default now(),
  processed_at timestamptz,
  constraint afdila_webhook_events_key_not_blank
    check (length(btrim(event_key)) > 0),
  constraint afdila_webhook_events_type_not_blank
    check (length(btrim(event_type)) > 0),
  constraint afdila_webhook_events_processing_status_check
    check (processing_status in ('received', 'processing', 'processed', 'failed')),
  constraint afdila_webhook_events_attempt_count_check
    check (attempt_count >= 0),
  constraint afdila_webhook_events_processed_at_check
    check (processing_status <> 'processed' or processed_at is not null)
);

create index afdila_conversations_last_message_at_idx
  on public.afdila_conversations (last_message_at desc nulls last);

create index afdila_messages_conversation_created_at_idx
  on public.afdila_messages (conversation_id, created_at desc);

create index afdila_messages_created_at_idx
  on public.afdila_messages (created_at desc);

create index afdila_webhook_events_processing_received_idx
  on public.afdila_webhook_events (processing_status, received_at);

create index afdila_webhook_events_wamid_idx
  on public.afdila_webhook_events (wamid)
  where wamid is not null;

create or replace function public.afdila_set_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.updated_at := pg_catalog.now();
  return new;
end;
$$;

create trigger afdila_contacts_set_updated_at
before update on public.afdila_contacts
for each row execute function public.afdila_set_updated_at();

create trigger afdila_conversations_set_updated_at
before update on public.afdila_conversations
for each row execute function public.afdila_set_updated_at();

create trigger afdila_messages_set_updated_at
before update on public.afdila_messages
for each row execute function public.afdila_set_updated_at();

-- Deny direct access from browser roles. RLS is enabled as defense in depth.
alter table public.afdila_contacts enable row level security;
alter table public.afdila_conversations enable row level security;
alter table public.afdila_messages enable row level security;
alter table public.afdila_webhook_events enable row level security;

revoke all on table
  public.afdila_contacts,
  public.afdila_conversations,
  public.afdila_messages,
  public.afdila_webhook_events
from anon, authenticated;

grant all on table
  public.afdila_contacts,
  public.afdila_conversations,
  public.afdila_messages,
  public.afdila_webhook_events
to service_role;

revoke all on function public.afdila_set_updated_at() from public, anon, authenticated;

commit;

# Samansa Subscription API

Subscription management system for a video streaming service.
Handles provisional activation from the client and state
management via Apple App Store webhooks.

---

## Architecture Overview

### Two-phase activation

Subscription flow is split into two phases:

1. **Provisional start** — client sends payment info immediately
   after Apple in-app purchase. Subscription is created with
   `pending` status. User cannot stream yet.

2. **Webhook activation** — Apple sends a PURCHASE webhook
   confirming the transaction. Status updates to `active` and
   expires_at is set. User can now stream.

This prevents access in the window between client payment
and Apple confirmation.

---

### Idempotency

Both endpoints are idempotent by design:

- **Provision endpoint**: duplicate `transaction_id` returns
  the existing subscription without error. Safe to retry.
- **Webhook endpoint**: `notification_uuid` has a unique DB
  index. Duplicate notifications are detected and skipped before
  any processing. Safe for Apple to retry delivery.

---

### Immutable event log

Every Apple webhook notification is recorded in
`subscription_events` regardless of outcome. This provides:

- Full audit trail per subscription lifecycle
- Revenue analytics (amount/currency per billing period)
- Debugging data for payment disputes
- Foundation for future event replay or analytics pipelines

---

### Cancellation behaviour

On CANCEL webhook, `expires_at` is preserved from Apple's
`expires_date`. The `has_active_access?` method returns true
for cancelled subscriptions where `expires_at` is still in
the future. Users retain access until their paid period ends.

---

### Scalability considerations

- `transaction_id` unique index — fast lookup, prevents duplicates
- `notification_uuid` unique index — idempotency at DB level,
  handles concurrent webhook delivery safely
- `[user_id, status]` composite index — efficient access checks
- Service objects are stateless — easy to move heavy processing
  to background jobs (Sidekiq) as scale increases
- API versioned under `/api/v1/` — future changes won't break
  existing clients
- Plans table decouples product_id from subscription logic —
  adding new subscription tiers requires no code changes

---

### Assumptions

- `user_id` is trusted as per spec — no authentication layer
- Signature verification skipped as per spec
- `product_id` maps to a `plans` table for future extensibility
- `amount` stored as decimal(10,2) for financial precision
- Unknown webhook types raise an error for visibility

---

## API Endpoints

### POST /api/v1/subscriptions/provision

Called by client immediately after Apple payment.

**Request**
```json
{
  "subscription": {
    "user_id": "user_123",
    "transaction_id": "txn_abc",
    "product_id": "com.samansa.subscription.monthly"
  }
}
```

**Response 201**
```json
{
  "subscription_id": 1,
  "status": "pending"
}
```

---

### POST /api/v1/webhooks/apple

Called by Apple for PURCHASE, RENEW, and CANCEL events.

**Request**
```json
{
  "notification_uuid": "uuid_123",
  "type": "PURCHASE",
  "transaction_id": "txn_abc",
  "product_id": "com.samansa.subscription.monthly",
  "amount": "3.9",
  "currency": "USD",
  "purchase_date": "2025-10-01T12:00:00Z",
  "expires_date": "2025-11-01T12:00:00Z"
}
```

**Response 200**
```json
{}
```

---

## Setup

### Requirements
- Ruby 3.x
- PostgreSQL

### Installation

```bash
# Clone the repository
git clone https://github.com/Metegultekin98/video_subscription_api.git
cd video_subscription_api

# Install dependencies
bundle install

# Create and migrate database
rails db:create db:migrate

# Start the server
rails server
```

### Notes
- Development uses your local PostgreSQL default role
- No credentials needed for local development
- Make sure PostgreSQL is running before starting the server

---

## Design decisions worth noting

**Why service objects instead of fat controllers?**
Business logic in controllers becomes hard to test and reuse.
Service objects keep controllers thin and make unit testing
straightforward.

**Why record all events including RENEW?**
RENEW events contain billing amounts. Recording them enables
revenue tracking per subscription over time without joining
multiple tables.

**Why not update status on RENEW?**
A RENEW notification means the subscription continues — status
stays `active`. Only the expiry date changes. Treating RENEW
as a status change would add unnecessary complexity.
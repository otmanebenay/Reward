# Reward

Reward is an Android-first rewards app concept for Morocco. Users will be able to earn points through eligible activities and request mobile top-ups for Maroc Telecom, Orange Maroc, and inwi.

## Current status

This repository currently contains the first Flutter UI prototype:
- Arabic home screen
- Purple Reward visual identity
- Points balance placeholder
- Earning-task cards
- Mobile top-up entry point
- Bottom navigation preview

**Important:** This is only a front-end prototype. Points, accounts, advertisements, referrals, and real mobile top-ups are not connected yet. No real rewards can be earned or redeemed in this version.

## Run locally

Install Flutter, then run:

```bash
flutter pub get
flutter run
```

## Planned next steps

1. Build and verify the Android app.
2. Add Arabic/French language switching.
3. Design account registration and phone verification.
4. Implement a secure points ledger and wallet backend.
5. Add admin-reviewed manual top-up requests.
6. Integrate eligible reward activities only after checking advertising-network policies.


## Backend foundation (new)

The `supabase/` folder now contains a first database schema for:
- Profiles and phone-authenticated accounts
- Wallets and an append-only points ledger
- Tasks and task review
- Manual top-up requests for Maroc Telecom, Orange Maroc, and inwi
- Referrals, support tickets, admin roles, and notifications
- Row-level security policies

See [supabase/README.md](supabase/README.md) before applying the schema.

**This is backend preparation, not a live service.** The current Android app still stores prototype data on the device. Supabase project creation, SMS provider configuration, server-side functions, admin dashboard connection, and production security testing are still required. No real top-up or cash-equivalent reward is enabled.

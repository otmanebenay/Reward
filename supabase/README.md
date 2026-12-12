# Reward backend setup

This folder contains the first database foundation for the real Reward service.

## Included in schema.sql

- User profiles linked to Supabase phone authentication.
- One wallet per account and an append-only points ledger.
- Tasks and task-completion review records.
- Manual mobile top-up requests for Maroc Telecom, Orange, and inwi.
- Referral records with qualification states.
- Support tickets, admin roles, and in-app notifications.
- Row-level security so a signed-in user can read only their own private records.

## Important limits

The Android app is not connected to this database yet. Applying this SQL does not activate login, SMS, real rewards, or mobile top-ups by itself. Existing prototype points on a phone are local test data and must not be imported as real balances.

## Setup when the owner is ready

1. Create a Supabase project and enable Phone authentication with an approved SMS provider.
2. Open the SQL Editor and run `schema.sql`.
3. Configure the Android app with the project's public URL and anon key only.
4. Keep the service-role key on a trusted server/Edge Function; never put it in the Android app.
5. Implement server-side functions for task verification, awarding points, reserving/refunding points, approving referrals, and processing manual top-ups.
6. Add the first owner to `admin_roles` through the trusted SQL editor.
7. Test with test accounts before accepting real users.

## Security rules

- The app must never directly write wallet balances or ledger entries.
- A task reward must be granted only after server-side verification.
- Top-up point cost must be calculated on the server from an approved conversion table; never trust a client-supplied amount.
- A top-up stays pending until the operator recharge is completed manually and an admin records the result.
- Do not activate rewarded ads until the selected ad network confirms that this reward/redemption model is permitted.
- Add rate limits, fraud review, backups, privacy terms, and account deletion handling before public launch.

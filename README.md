# Reward

Reward is an Android-first rewards application being developed for the Moroccan market. The app is built with Flutter and uses Supabase for account and application data.

The planned user journey is to discover eligible tasks and offers, complete them, receive verified points, and request mobile top-ups. The app currently supports a limited set of connected account and wallet features; it is not yet a production rewards service.

## Current development status

### Implemented in the Flutter app

- Arabic-first application interface and Reward visual identity.
- Supabase initialization using the app's public client configuration.
- Email and password account flows, including email-confirmation checks and password recovery.
- Profile loading and profile editing.
- Cloud wallet balance and transaction-history loading.
- Active-task listing and task-completion submission through the `submit_task_completion` database function.
- Referral-code display/sharing and referral-statistics loading.
- Mobile top-up request administration interface for authorized administrators.
- Android build workflow that produces a release APK through GitHub Actions.

### Backend foundation

The `supabase/` directory contains the database schema and setup notes for the Reward backend, including:

- User profiles and wallets.
- Wallet transaction ledger.
- Tasks and task-completion records.
- Mobile top-up requests for Maroc Telecom, Orange Maroc, and inwi.
- Referrals, support tickets, notifications, and administrator roles.
- Row-level security policies and database functions/triggers defined in the schema.

The Flutter app calls Supabase for selected account, wallet, referral, and task operations. The existence of a schema or an app screen does not by itself mean that every workflow is fully configured or production-ready. Review the live Supabase project and its deployed functions/policies before enabling a feature for real users.

## Not yet ready for public launch

- No external CPI or Offerwall provider is currently integrated.
- No verified third-party offer callback flow is active.
- Rewards must not be granted merely because a client reports task completion; server-side verification and fraud controls are required.
- Mobile top-ups are not automatically fulfilled by telecom operators. The current administrator flow is intended for manual review and processing.
- The separate Reward Admin application is not yet complete.
- Production readiness still requires end-to-end testing, security review, privacy/legal review, operational monitoring, backups, and support procedures.

**Do not advertise real earning or redemption availability until the complete provider, verification, ledger, and fulfilment flows have been tested.** Prototype or test balances must not be treated as cash or guaranteed rewards.

## Run locally

Requirements:

- Flutter SDK (stable channel).
- Android development environment for Android builds.

Commands:

```bash
flutter pub get
flutter run
```

## Build Android APK

The workflow at `.github/workflows/android-build.yml` builds a release APK when code is pushed to `main`, and can also be started manually from the GitHub Actions tab.

To retrieve the APK:

1. Open the repository's **Actions** tab.
2. Select the latest successful **Build Android APK** run.
3. Download the `reward-android-apk` artifact.

## Supabase and security

See [supabase/README.md](supabase/README.md) and [supabase/schema.sql](supabase/schema.sql).

Security requirements:

- Only use the Supabase publishable/anon client key in the mobile app. Never include the service-role key, database password, or other server secrets in Flutter code or an APK.
- Enforce authorization with Row Level Security and trusted server-side functions.
- Do not let the client directly set wallet balances or create arbitrary ledger credits.
- Verify provider callbacks and task completion on the server before awarding points.
- Calculate point costs and reserve/refund points on trusted server-side code.
- Test with dedicated test accounts before enabling real users or rewards.

## Product scope

Reward currently targets Morocco. The initial planned redemption method is mobile top-up. Additional reward types and expansion to other countries are future plans only and should not be presented as currently available services or active partnerships.

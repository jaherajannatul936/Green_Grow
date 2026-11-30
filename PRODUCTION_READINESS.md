# GreenGrow readiness report (updated)

## Included fixes
- Configured the new Supabase project URL and client publishable key in `lib/supabase_config.dart`.
- Login validates and normalizes email, preserves password whitespace, distinguishes email-confirmation/authentication errors, and navigates after a successful Supabase Auth session.
- Added the server-side `ensure_my_profile()` security-definer RPC. It repairs the signed-in user's `public.users` and `public.profiles` rows without allowing the client to select or change a role.
- Profile repair errors are now reported as database setup warnings, not misleading invalid-password/login failures.
- Added password reset request UI.
- Signup email validation and minimum 8-character password policy.
- Startup restores an existing Auth session to the user home screen.
- Existing Auth users are backfilled to `public.users` and `public.profiles` by `database.sql` or `SUPABASE_AUTH_FIX.sql`; the latter is safe to rerun and repairs missing Auth triggers.
- Profile avatar preview uses in-memory image bytes on Flutter Web instead of `FileImage`.
- Removed unused Flutter counter-template page and replaced the stale counter widget test with a Supabase config test.
- SQL remains transaction-based, uses Auth-linked IDs, RLS, storage policies, auth triggers, indexes, and the leaderboard RPC.

## Not verified here
Flutter/Dart SDK and a live Supabase database are unavailable in this environment. The project has not been compiled or run through a real authentication/database test here. On your PC run `flutter analyze`, `flutter test`, then the manual demo checklist in `TEACHER_DEMO_READINESS.md`. Treat this as a patched test-ready package, not a certified production release.

## Remaining feature scope
- Reminders are currently local device notifications, not synced to the Supabase reminders table.
- Botanist Q&A screen/database flow needs a real submission/answer implementation.
- Admin contribution statistics and all dashboards should be tested with actual seeded data.
- Configure email confirmation and redirect URLs in Supabase Auth for production.


## Required Supabase action before testing
- On a brand-new Supabase database, run `database.sql`, then `SUPABASE_AUTH_FIX.sql` in the Dashboard SQL Editor.
- If `database.sql` was already installed, run only `SUPABASE_AUTH_FIX.sql`.
- Confirm the account's email if Auth → Providers → Email → Confirm email is enabled.
- The project could not be tested against the live Supabase database from this environment.

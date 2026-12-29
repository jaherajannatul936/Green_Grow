# GreenGrow – Fresh Supabase Setup (Production-oriented)

This version keeps the existing GreenGrow screens and functionality, but replaces the old Supabase project credentials and unsafe admin login/database practices.

## 1. Create the new Supabase project yourself

No project is created by this package. In your Supabase dashboard, create the project, then copy its Project URL from **Project Settings → API**.

## 2. Run the database SQL

1. Open **SQL Editor** in the new project.
2. Create a new query.
3. Paste the complete `database.sql` file from this project.
4. Run it once and check for success.
5. Run `SUPABASE_AUTH_FIX.sql` in the same SQL Editor. This installs the secure account-repair RPC, recreates the Auth triggers, backfills existing Auth users and verified-tree contributions, and repairs the Add Tree Storage policies.

`database.sql` is designed for a fresh project, is wrapped in a transaction, and contains no `DROP TABLE` or demo account inserts. It creates the core GreenGrow tables, auth synchronization triggers, RLS policies, indexes, leaderboard RPC, verified-tree contribution tracking, three Storage buckets and Realtime table publication entries. If you already installed the base schema, do not rerun it; run only `SUPABASE_AUTH_FIX.sql`.

## 3. Configure the Flutter app

The publishable key supplied by the project owner is set as the default in `lib/supabase_config.dart`. This is a client-safe key; security depends on RLS and Auth policies, not hiding this key.

The project is configured with the current project URL as a default in `lib/supabase_config.dart`. You can run directly:

```powershell
flutter run -d edge
```

If you need to override the URL or publishable key at build time:

```powershell
flutter run -d edge --dart-define=SUPABASE_URL=https://YOUR_PROJECT_ID.supabase.co --dart-define=SUPABASE_PUBLISHABLE_KEY=YOUR_PUBLISHABLE_KEY
```

For a release build, the current default project URL is embedded. Override it with `--dart-define` when building for a different Supabase project.

Do not put a Supabase secret/service-role key in Flutter. The configured publishable key is intended for client apps; the database must be protected by the RLS policies in `database.sql`.

## 4. Auth settings

In **Authentication → Providers → Email**, make sure Email is enabled.

- When **Confirm email** is enabled, Supabase creates the Auth user but does not return a session at signup. The user must open the confirmation email before password login will work.
- For a quick classroom demo only, you may temporarily turn **Confirm email** off. Then a newly registered user can log in immediately.
- For a real deployment, keep confirmation enabled and configure **Authentication → URL Configuration** with the correct Site URL and redirect URLs.

The app now displays a clear confirmation message. It does not attempt to create application users or assign roles directly from Flutter.

Set your Site URL and allowed redirect URLs under **Authentication → URL Configuration**. For a browser demo, after clicking the confirmation link you can return to the GreenGrow tab and sign in; for a mobile release, configure the app's deep-link redirect as well.

## 5. Create the first administrator

1. Register the administrator through GreenGrow's signup or Supabase Auth → Users.
2. Verify/confirm the email as required.
3. In SQL Editor, run this with the administrator's exact email:

```sql
update public.users
set role = 'admin'
where lower(email) = lower('YOUR_ADMIN_EMAIL');
```

Confirm the result:

```sql
select id, name, email, role
from public.users
where lower(email) = lower('YOUR_ADMIN_EMAIL');
```

Admin login now uses Supabase Auth and checks the role in `public.users`. It no longer accepts hard-coded credentials, compares plaintext passwords in a table, or creates an admin account automatically.

## 6. Storage buckets

The SQL creates:

- `tree_images` – public viewing; authenticated users may upload into a folder named with their own Auth UID.
- `user_assets` – public viewing; authenticated users may upload into their own UID folder.
- `growth_updates` – private bucket; only owner/admin access via authenticated policies and signed URLs.

The profile avatar path has been changed to `UID/avatar.jpg` to align with the storage policy.

## 7. Test before release

- New signup and profile auto-creation
- Run `SUPABASE_AUTH_FIX.sql` after the base schema and verify the RPC is available
- Email confirmation (if enabled)
- Login and logout
- Admin login (regular account must be denied)
- Tree submission and photo upload
- Admin tree verification
- Profile edit and avatar upload
- Leaderboard (counts verified trees)
- Growth update read paths
- RLS: try reading/updating another user's profile and records from a second account

## Important current-feature notes

- The app's reminder feature currently schedules notifications locally on the device; the SQL table is available but reminder persistence/sync has not yet been implemented in the Flutter screens.
- Botanist Q&A schema is included, but the current UI is a verification center using tree submissions; Q&A submit/answer flows still need implementation to use the Q&A table.
- Contributions are currently calculated in parts of the admin UI from tree records; the contributions table exists for future/explicit contribution events.
- The code has not been compiled in this environment because the Flutter SDK is not available. Review/run `flutter analyze` and device tests after configuring the URL.


## Existing Auth users and login repair
If `database.sql` was already installed, run `SUPABASE_AUTH_FIX.sql` once in the Supabase SQL Editor. It repairs/recreates the Auth triggers, backfills `public.users` and `public.profiles`, and adds `public.ensure_my_profile()` for safe per-user repair at login. The Flutter login code calls this RPC after successful authentication. `SUPABASE_REPAIR_EXISTING_ACCOUNTS.sql` contains the same repair for compatibility with the earlier guide.

To check existing accounts, run the verification query at the bottom of `SUPABASE_AUTH_FIX.sql`. Each Auth user should have matching rows in `public.users` and `public.profiles`. For an account that still cannot sign in, check `email_confirmed_at` in `auth.users` and inspect the exact Auth error shown by the login screen.

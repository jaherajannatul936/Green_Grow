# GreenGrow – teacher demonstration build

This is the original Flutter GreenGrow app with Supabase connection, account/profile repair, login feedback, password reset, and a web-safe avatar preview fix. Original screens and styling are retained.

## Supabase project configured

- Project URL: `https://psilxzyprefqdaiylpks.supabase.co`
- Client key: Supabase publishable key (public/client key; never use a service-role key in Flutter).

Configuration is in `lib/supabase_config.dart`. To override at build time, use:

```powershell
flutter run -d edge --dart-define=SUPABASE_URL=https://psilxzyprefqdaiylpks.supabase.co --dart-define=SUPABASE_PUBLISHABLE_KEY=YOUR_PUBLISHABLE_KEY
```

## Database setup

1. Supabase Dashboard → SQL Editor.
2. For a fresh database, run the complete `database.sql` file.
3. Run `SUPABASE_AUTH_FIX.sql` after the base schema. It installs the safe profile-repair RPC, repairs the Auth triggers, and backfills existing Auth users. The `SUPABASE_REPAIR_EXISTING_ACCOUNTS.sql` file is a compatibility copy of the same script.
4. Confirm `public.users` and `public.profiles` rows exist for each Auth UID.
5. With **Confirm email** enabled, test accounts must click the Supabase verification email before password login. For a classroom-only demo, you can temporarily disable confirmation under Authentication → Providers → Email.
6. Create the first admin user through Supabase Auth, then assign the role in SQL Editor using a specific email: `UPDATE public.users SET role='admin' WHERE email='YOUR_ADMIN_EMAIL';` Confirm one row was updated. Do not allow client code to set role.

## Run locally

```powershell
flutter clean
flutter pub get
flutter run -d edge
```

## Teacher demo checklist

- [ ] Email account is confirmed (unless email confirmation is intentionally disabled for the classroom demo).
- [ ] Login works and opens user dashboard; the app calls `ensure_my_profile()` after authentication.
- [ ] Registration creates an Auth user and database user/profile rows.
- [ ] Add Tree: image upload and pending submission.
- [ ] Profile name/avatar update.
- [ ] Leaderboard loads.
- [ ] Reminder screen.
- [ ] Growth update screen.
- [ ] Admin login using the account assigned the `admin` role.
- [ ] Admin can verify/reject submissions.
- [ ] Test logout and reopen the app.

## Verification limitations

This package was reviewed and patched in this environment, but Flutter/Dart SDK and a live Supabase test environment were not available here. Run `flutter analyze`, `flutter test`, and the above manual checklist on your PC before presenting. No claim of a fully passing build or live database test is made.

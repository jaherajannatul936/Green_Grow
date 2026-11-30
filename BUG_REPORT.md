# GreenGrow QA and release-readiness report

Date: 26 November 2026

## Summary

The latest run log supplied with this project reports that `flutter analyze` completed with no issues, `flutter test` passed, and the web app launched. It also records repeated Flutter framework assertions on the profile screen. The current workspace changes address the startup API mismatch reported in the earlier log, that profile-screen assertion, an avatar-save failure case, and unsafe Android release signing.

This review is not a production certification. No live Supabase account, test users, Android device, or Play Console is connected here. The full feature and RLS behavior therefore cannot be confirmed end to end.

## Findings and disposition

| ID | Severity | Finding | Disposition |
| --- | --- | --- | --- |
| GG-001 | Blocker | App startup used `publishableKey`, which is not a parameter in the locked `supabase_flutter 2.12.0` API. The earlier supplied log shows this prevented compilation. | Fixed in `lib/main.dart`: pass the configured public key through the SDK's `anonKey` parameter. The later supplied run log confirms the app starts after this correction. |
| GG-002 | Medium | Tapping Edit Profile caused Flutter's “ListTile background color or ink splashes may be invisible” assertion because the tile was inside a decorated card without its own Material surface. | Fixed in `lib/user/profile.dart` by adding a clipped transparent `Material` surface around the tile. Needs a rerun of the interactive profile flow. |
| GG-003 | High | If avatar upload failed, the helper returned `null` and the profile save could overwrite the existing avatar URL with null while reporting success. | Fixed in `lib/user/edit_profile.dart`: upload failures now reach the save error handler, and the profile row is not written after a failed upload. Needs a Supabase Storage test. |
| GG-004 | Blocker | Android release builds were signed with the debug key, which is not suitable for Play Store release. | Fixed in `android/app/build.gradle.kts`: release builds now require `android/key.properties` with a private upload key; key files are ignored by Git. Create and safeguard the key before release. |
| GG-005 | Medium | The Android build applied Firebase Analytics from a bundled Firebase project even though no Firebase API is used by the app. | Removed the Firebase Gradle plugin/dependency and its project configuration. Supabase remains the app backend. |
| GG-006 | Blocker | Android `applicationId` is still `com.example.green_grow`, a template identity that must be changed to the permanent unique Play Store package name before publishing. | Open: choose the package name, then update `applicationId` and `namespace` consistently. This must happen before the first Play Console release; it cannot be inferred safely from the current project. |

## Feature and security coverage

The supplied log shows a passing unit/widget test run (one existing test) and a clean analyzer run before the latest UI and Android changes. Those checks do not exercise sign-up, email confirmation, password reset, role-gated admin access, database policies, Storage uploads, Realtime updates, or Android notifications.

The repository's setup notes identify these known feature gaps:

- Reminders are stored in the current screen's in-memory list and scheduled as local notifications; they are not synchronized to the Supabase `reminders` table. Restart persistence and Android permission behavior need device testing.
- The Botanist question and answer flow is not implemented; the screen currently serves as a tree verification center.
- Admin statistics and dashboard totals need verification against seeded production-like records.

The SQL scripts define RLS and Storage policies, but policy behavior has not been tested against two separate accounts or the live project. Do not treat SQL review alone as proof that the deployed database has those policies: apply the documented scripts and verify the live project settings.

## Required pre-release checks

1. Set a permanent unique Android package ID and confirm the project URL and publishable key belong to the intended Supabase project.
2. Apply `database.sql` and `SUPABASE_AUTH_FIX.sql` as directed in `SUPABASE_SETUP.md`; confirm email redirects and confirmation settings.
3. Create `android/key.properties` locally with `storeFile`, `storePassword`, `keyAlias`, and `keyPassword`. Keep the upload key and passwords outside source control and retain a secure backup.
4. On the developer workstation, run `flutter analyze`, `flutter test`, `flutter build appbundle --release`, and `flutter build apk --release` after setting the package ID and signing key.
5. On Android devices, exercise registration, email confirmation, sign-in/out, password reset, regular-user denial from admin screens, tree/photo submission, verification, avatar update/failure, growth updates, leaderboard, reminders, and offline/error states.
6. With two accounts, verify each account cannot read or alter the other's profile, growth updates, reminders, or private Storage objects, and cannot promote itself or approve a tree.
7. Complete Play Console privacy, Data safety, target API, store listing, app icon/screenshots, and internal testing-track review.

## Verification status for this change set

- Latest supplied baseline: `flutter analyze` passed; `flutter test` passed; web app launched; profile-screen assertions appeared at runtime.
- Current edits: not re-run through Flutter or Android build tools in this session because the local Flutter/Dart commands did not return output. The fixes above therefore still need local verification.
- Live Supabase checks and Android device checks: not run.
- Play Store publication readiness: blocked by the unresolved permanent application ID, upload-key setup, and the required checks above.

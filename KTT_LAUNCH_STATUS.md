# KTT Version 1 — Launch Status Audit

**Audit date:** July 8, 2026  
**Method:** Code inspection of runtime wiring (`lib/main.dart` DI, services, screens). Not inferred from filenames.  
**Platforms:** Android uses Firebase + live HTTP APIs. Linux uses in-memory `Local*` services and sample data.

## Classification Key

| # | Label | Meaning |
|---|--------|---------|
| **1** | Fully functional (Firebase / live data) | Works on Android with real Auth, Firestore, or external APIs |
| **2** | Linux sample data only | Works on Linux dev builds; not backed by Firebase on Android |
| **3** | UI placeholder only | Screen or widget renders but shows static / “coming soon” content |
| **4** | Broken or incomplete | Partially wired; fails, misleads, or stores non-real data on the Firebase path |
| **5** | Not implemented | No meaningful code path exists |

---

## Feature Status

### Authentication & Session

| Feature | Android | Linux | Notes |
|---------|---------|-------|-------|
| Splash screen | **1** | **2** | 2s animation → `restoreSession()` (Firebase) or local session check → MainShell or Login |
| Login (email/password) | **1** | **2** | `FirebaseAuthService.signIn` + Firestore profile load; errors surfaced via SnackBar |
| Sign up / onboarding | **1** | **2** | 3-step flow creates Firebase Auth user + `users/{uid}` Firestore doc |
| Logout | **1** | **2** | Drawer + Settings; `signOut()` clears session and navigates to Login |
| Forgot password | **5** | **5** | SnackBar: “Password reset is coming soon” — no `sendPasswordResetEmail` |
| Session restore | **1** | **2** | Firebase persists auth; splash calls `restoreSession()` |

### User Profile & Home Waters

| Feature | Android | Linux | Notes |
|---------|---------|-------|-------|
| Profile tab (read-only summary) | **1** | **2** | From `authService.currentUser` |
| Edit name / species / fishing type (Settings) | **1** | **2** | `saveUserProfile` → Firestore merge |
| Edit Home Waters / radius (Settings) | **1** | **2** | Uses static `LocationService` picker (10 Treasure Coast cities), saved to Firestore |
| “Use Current Location” (onboarding) | **4** | **4** | `LocationService.getCurrentLocation()` always returns Fort Pierce after delay — not GPS |
| Profile photo | **3** | **3** | Color-key placeholders (`ProfilePhotoPlaceholder`); no Storage upload |
| Saved Spots | **5** | **5** | SnackBar “coming in a future update” |
| Catch Log | **5** | **5** | SnackBar “coming in a future update” |
| Public profile (from feed) | **1** | **2** | `FirebaseUserProfileService` reads Firestore + post count |
| Email change | **5** | **5** | Email shown read-only in Settings |

### Home Dashboard

| Feature | Android | Linux | Notes |
|---------|---------|-------|-------|
| Greeting / Home Waters header | **1** | **2** | From live user profile |
| Moon & Bite card | **1** | **2** | Live Open-Meteo + NOAA + astronomy via `FishingScoreService` |
| Weather card | **1** | **2** | `OpenMeteoWeatherService` (no API key) |
| Tide card | **1** | **2** | `NoaaTideService`; unmatched areas fall back to Fort Pierce station |
| Official Reports shortcut | **1** | **2** | Navigation only; content depends on Firestore seed data |
| Tournament highlight card | **3** | **3** | `HomeDashboardService` stub: `"{city} Kingfish Classic"`, hardcoded date/location — **not** Firestore |
| Map shortcut | **3** | **3** | Opens placeholder Map tab |
| 7-Day Forecast (premium gate) | **3** | **3** | Hardcoded string: `Mon 82° · Tue 84° · …` — not from weather API |
| Smart Alerts card (premium gate) | **3** | **3** | Static copy: “next check at 6:00 AM” — no scheduler |
| Saved Home Waters (premium) | **3** | **3** | Hardcoded “Stuart, FL · Vero Beach, FL” list when premium |

### Fishing Feed

| Feature | Android | Linux | Notes |
|---------|---------|-------|-------|
| Feed list (stream) | **1** | **2** | `FirebaseFeedService.watchFeedPosts()` realtime; filters hidden/deleted |
| Publish text post | **1** | **2** | Writes to `fishing_feed_posts` |
| Photos on posts | **4** | **2** | Android: `FirebaseFeedMediaService` delegates to local placeholder URIs (`ktt-local://…`); colored blocks, not camera/gallery. No `image_picker`, no Storage |
| Likes | **1** | **2** | Firestore transaction on `likedByUserIds` / `likeCount` |
| Comments | **1** | **2** | `comments` collection + bottom sheet |
| Save post | **1** | **2** | `saved_posts` collection |
| Share | **1** | **2** | Copies text to clipboard |
| Report post (user-facing) | **5** | **5** | Admin moderation reads `reportCount` but no UI to report |
| Feed filters (inshore/offshore/freshwater) | **1** | **2** | Client-side filter on stream |

### Official Fishing Reports & Admin Editor

| Feature | Android | Linux | Notes |
|---------|---------|-------|-------|
| Read published reports | **1** | **2** | Firestore query by `areaName` + `publishStatus`; empty state if no docs |
| Area picker | **1** | **2** | 4 areas on Firebase; sample Fort Pierce report on Linux |
| Premium outlook section | **1** | **2** | Gated via `PremiumGate`; content from Firestore when published |
| Admin report list | **1** | **2** | Requires `isAdmin == true` |
| Admin report editor (CRUD) | **1** | **2** | Full form → `FirebaseOfficialReportsService` |
| Publish / draft workflow | **1** | **2** | `publishStatus` field enforced in queries |

### Weather

| Feature | Android | Linux | Notes |
|---------|---------|-------|-------|
| Current conditions (Home) | **1** | **2** | Open-Meteo live on Android; `LocalWeatherService` sample on Linux |
| Dedicated Weather screen | **5** | **5** | No standalone screen; weather only on Home + alert matching |
| 7-day extended forecast | **3** | **3** | Placeholder text behind premium gate (not API-driven) |

### Tides

| Feature | Android | Linux | Notes |
|---------|---------|-------|-------|
| Tides screen (next high/low) | **1** | **2** | NOAA CO-OPS live on Android |
| Station mapping | **1** | **2** | 4 Treasure Coast stations; fuzzy city match; unknown areas → Fort Pierce |
| Premium extended chart | **3** | **3** | `_TideChartPlaceholder` — “full chart coming soon” |

### Moon & Fishing Score

| Feature | Android | Linux | Notes |
|---------|---------|-------|-------|
| Moon & Bite screen | **1** | **2** | `AstronomyMoonService` + composite score from live weather/tides |
| Home Moon & Bite card | **1** | **2** | Same live pipeline |
| Smart alert condition matching | **1** | **2** | `ConditionMatchingService` uses live weather/tide/moon/score |

### Map

| Feature | Android | Linux | Notes |
|---------|---------|-------|-------|
| Map tab | **3** | **3** | Static shell; “Interactive map coming in a future update”; filter chips non-functional |

### Tournaments & Results

| Feature | Android | Linux | Notes |
|---------|---------|-------|-------|
| Upcoming / Results tabs | **1** | **2** | `FirebaseTournamentService.watchTournaments()` — empty if Firestore empty |
| Distance filter | **1** | **2** | Client-side from profile lat/lng |
| Tournament details + external links | **1** | **2** | `url_launcher` for registration/results URLs |
| Home dashboard tournament card | **3** | **3** | Not connected to Firestore tournaments |

### Premium Gates

| Feature | Android | Linux | Notes |
|---------|---------|-------|-------|
| `PremiumGate` widget | **1** | **1** | Locks/unlocks UI correctly from `hasPremiumAccess` |
| Premium source (Android) | **1** | — | `UserProfile.isPremium` from Firestore only |
| Dev premium preview toggle | **5** | **2** | Linux only via `LocalAuthService.setPremiumPreview` |
| Premium screen / subscribe | **3** | **3** | Feature list renders; “Billing — Coming Soon” / “Subscribe — Coming Soon” |
| Play Billing / IAP | **5** | **5** | Not in `pubspec.yaml` |

### Smart Alerts

| Feature | Android | Linux | Notes |
|---------|---------|-------|-------|
| Premium: CRUD alerts | **1** | **2** | `fishing_condition_alerts` Firestore collection |
| Premium: live match evaluation | **1** | **2** | On screen open; marks triggered in Firestore |
| Premium: push / background notify | **5** | **5** | `FirebaseNotificationService` is no-op on Android |
| Premium: in-app match notification | **5** | **2** | Linux `LocalNotificationService` SnackBar only |
| Free user preview | **2** | **2** | Hardcoded `previewSamples()` alerts; live matching runs; cannot save |

### Settings

| Feature | Android | Linux | Notes |
|---------|---------|-------|-------|
| Account / preferences sections | **1** | **2** | Full settings UI wired to `saveUserProfile` |
| Change password | **1** | **2** | Firebase reauth + `updatePassword` |
| Delete account | **1** | **2** | Deletes Firestore user doc + Firebase Auth user |
| Notifications / privacy copy | **3** | **3** | Static informational text |
| Sign out | **1** | **2** | Confirmed dialog → callback |

### Admin Dashboard

| Feature | Android | Linux | Notes |
|---------|---------|-------|-------|
| Access control | **1** | **2** | Drawer link only if `isAdmin`; screen self-guards |
| Analytics counts | **1** | **2** | Firestore collection scans |
| Feed moderation | **1** | **2** | Hide/delete/restore posts |
| User management (premium/admin flags) | **1** | **2** | `FirebaseAdminService.updateUserRoles` |
| Tournament manager | **1** | **2** | Full CRUD |
| Report editor (from admin) | **1** | **2** | Linked from admin reports list |
| Dev seed tools | **5** | **2** | `supportsDevTools == false` on Firebase; local admin has seed actions |

### Firebase Authentication

| Item | Status | Notes |
|------|--------|-------|
| Email/password sign-up | **1** | `createUserWithEmailAndPassword` |
| Email/password sign-in | **1** | With profile existence check |
| Sign-out | **1** | |
| Session persistence | **1** | Firebase Auth default |
| Password reset email | **5** | Not implemented |
| Email verification | **5** | Not implemented |
| First admin bootstrap | **4** | No in-app path; must set `isAdmin: true` manually in Firestore |
| `google-services.json` | Present | `android/app/google-services.json` |
| Application ID | **4** | Still `com.example.king_tide` (placeholder) |

### Firestore Reads / Writes

| Collection | Status | Notes |
|------------|--------|-------|
| `users` | **1** | Profile CRUD; admin role updates |
| `fishing_feed_posts` | **1** | Stream, publish, like, moderation fields |
| `comments` | **1** | Per-post comments |
| `saved_posts` | **1** | Toggle save |
| `official_fishing_reports` | **1** | Query needs composite index (see blockers) |
| `tournaments` | **1** | Stream + admin CRUD |
| `fishing_condition_alerts` | **1** | User-scoped CRUD; composite index likely needed |
| Security rules file | **4** | `firestore.rules` exists in repo; **must be deployed** to project |
| Composite indexes | **4** | Not defined in repo; queries with multi-field `where` + `orderBy` fail until created in console |

### Firebase Storage

| Item | Status | Notes |
|------|--------|-------|
| `firebase_storage` dependency | **5** | Not in `pubspec.yaml` |
| Feed photo upload | **4** | Stub writes `ktt-local://` placeholder URIs |
| Profile photo upload | **5** | Placeholder keys only |
| Storage rules | **5** | Not present |

### Android Permissions

| Permission | Release manifest | Debug/Profile | Notes |
|------------|------------------|---------------|-------|
| `INTERNET` | **Missing** | Present | **Launch blocker** for release APK/AAB — Firebase, NOAA, Open-Meteo all require network |
| Location | Not declared | — | Consistent with fake `LocationService` (no GPS) |
| Camera / storage | Not declared | — | Consistent with no real photo picker |

### Navigation & Error Handling

| Item | Status | Notes |
|------|--------|-------|
| Navigation pattern | **1** | Imperative `MaterialPageRoute`; service injection through widget tree |
| Null-user guard | **1** | `MainShellScreen` redirects to Login if `currentUser == null` |
| Loading states | **1** | Shared `AppLoadingView` / shimmer cards |
| Error states | **1** | Shared `AppErrorState` + retry on feed, reports, tournaments, tides, moon |
| Error message mapping | **1** | `ErrorMessages` for network/Firestore |
| Deep linking / go_router | **5** | Not used |

---

## Launch-Blocking Problems

1. **`INTERNET` permission absent from `android/app/src/main/AndroidManifest.xml`** — release builds will not have network access (debug/profile manifests add it only for those variants).
2. **Firestore security rules not verified deployed** — rules file exists locally; without deployment, Auth/Firestore calls may be denied in production project config.
3. **Missing Firestore composite indexes** — at minimum:
   - `official_fishing_reports`: `areaName` + `publishStatus` + `reportDate` (desc)
   - `fishing_condition_alerts`: `userId` + `createdAt` (desc)
4. **No Firebase admin bootstrap** — first admin must be created manually in Firestore (`isAdmin: true`); no seed on Android.
5. **Empty Firestore content** — official reports and tournaments show empty states until admin seeds data via dashboard or console.
6. **Release signing uses debug keys** (`android/app/build.gradle.kts`) — acceptable for closed sideload beta, not for Play Store production.

---

## Placeholder Data Still Displayed (Android)

| Location | What users see |
|----------|----------------|
| Home → 7-Day Forecast (premium) | Hardcoded `Mon 82° · Tue 84° · …` |
| Home → Upcoming Tournament | `"{City} Kingfish Classic"`, `Jul 19, 2026`, fabricated marina |
| Home → Smart Alerts card | “next check at 6:00 AM” (no scheduler) |
| Home → Saved Home Waters (premium) | Hardcoded multi-area string |
| Map tab | “Interactive map coming in a future update” |
| Tides → premium chart | Placeholder chart graphic |
| Feed photos | Colored placeholder tiles (`ktt-local://` URIs), not real images |
| Profile / settings photos | Preset color avatars |
| Premium screen | “Billing — Coming Soon” |
| Smart Alerts (free) | Sample alerts from `previewSamples()`, not user data |
| Login | “Password reset is coming soon” |

---

## Paid / External Services Still Needed

| Service | Required for beta? | Status |
|---------|-------------------|--------|
| Firebase (Auth + Firestore) | Yes | Configured (`ktt-fishing`); Spark likely sufficient for small beta |
| Firebase Storage | No (for current V1) | Not integrated; needed before real photos |
| Firebase Cloud Messaging | No (for current V1) | Not integrated; needed for push alerts |
| Open-Meteo | No cost | Live — no API key |
| NOAA CO-OPS Tides | No cost | Live — no API key |
| Google Play Console | For Play internal testing | $25 one-time; not needed for sideload APK |
| Google Play Billing | No | Not implemented |
| Map SDK (Google Maps / Mapbox) | No | Map is placeholder |
| Email provider (password reset) | Recommended | Firebase Auth built-in — just needs UI wiring |

---

## Shortest Path to an Android Beta

Assumes **honest “V1 beta”** scope: core auth, feed (text), live conditions, admin content entry — with known placeholders documented.

1. **Add `<uses-permission android:name="android.permission.INTERNET"/>` to main `AndroidManifest.xml`.**
2. **Deploy Firestore rules:** `firebase deploy --only firestore:rules`
3. **Create composite indexes** when Firestore error links appear on device, or pre-create in Firebase console.
4. **Seed production Firestore:**
   - Set `isAdmin: true` on at least one user after first signup
   - Publish one official report per area via Admin Report Editor
   - Add 2–3 upcoming tournaments via Admin Tournament Manager
5. **Build and distribute debug or release APK:**
   ```bash
   flutter build apk --debug   # fastest internal test
   # or
   flutter build apk --release # after INTERNET fix + signing config
   ```
6. **Smoke-test on physical device:** signup → home (weather/tides load) → post to feed → like/comment → admin publish report → free vs premium gates (toggle `isPremium` in admin).
7. **Ship beta notes** listing: no real photos, no push alerts, map placeholder, fake GPS location picker, no password reset, no IAP.

**Estimated effort to shippable closed beta:** 1–2 days ops/config + device QA (no new features required if placeholders are acceptable).

---

## Priority Checklist

1. Add `INTERNET` permission to main Android manifest (release network access).
2. Deploy `firestore.rules` to `ktt-fishing` project.
3. Create required Firestore composite indexes.
4. Manually bootstrap first admin user (`isAdmin: true` in Firestore).
5. Seed official fishing reports and tournaments via Admin Dashboard.
6. Run full Android device smoke test (auth, feed, conditions, admin CRUD).
7. Change application ID from `com.example.king_tide` before Play Store.
8. Configure release signing (keystore) before Play internal track.
9. Wire Firebase password reset (`sendPasswordResetEmail`) — users will lock themselves out otherwise.
10. Document beta limitations for testers (placeholders listed above).
11. Integrate Firebase Storage + `image_picker` for real feed photos (post-beta if acceptable).
12. Integrate FCM for smart alert push notifications (post-beta).
13. Replace `HomeDashboardService` tournament stub with Firestore query.
14. Replace hardcoded 7-day forecast with Open-Meteo daily data.
15. Implement real GPS location (`geolocator`) or remove “Use Current Location” label.
16. Implement Google Play Billing or manual premium provisioning strategy.
17. Replace map placeholder with map SDK.
18. Add user-facing “Report post” action for moderation pipeline.

---

## Build Health

```
flutter analyze — No issues found! (July 8, 2026)
```

No compilation errors to fix at audit time.

---

## Summary

KTT V1 is a **functional Android prototype** with real Firebase Auth, Firestore-backed social feed (text + interactions), live weather/tides/scoring, and a working admin CMS — but it is **not production-complete**. Critical gaps for a public launch include release networking permission, undeployed Firestore rules/indexes, placeholder photos/map/forecast/tournament card, no billing, no push notifications, and no password reset. A **closed sideload beta** is achievable in ~1–2 days of Firebase/Android ops work if testers accept documented placeholders.

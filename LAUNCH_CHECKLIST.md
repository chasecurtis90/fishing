# KTT Fishing App — Launch Checklist (V1)

Last updated: July 2026

This document summarizes Version 1 launch readiness for the KTT Fishing App (Treasure Coast fishing hub).

---

## Completed Features

### Core app shell
- [x] Splash screen with session restore (Firebase)
- [x] Email/password login and multi-step signup onboarding
- [x] Bottom navigation: Home, Feed, Map, Tournaments, Profile
- [x] Drawer navigation with Fishing Reports, Premium, Settings, Sign Out
- [x] Dark navy + gold KTT theme across screens
- [x] Linux local fallback when Firebase is not configured
- [x] Firebase Auth + Firestore on Android, iOS, Windows, macOS

### Home dashboard
- [x] Live weather card (Open-Meteo / local stub)
- [x] Live tide card (NOAA / local stub) with tap-through to Tides
- [x] Moon & Bite score card with tap-through
- [x] Official fishing reports shortcut
- [x] Tournament highlight card
- [x] Premium-gated 7-day forecast placeholder
- [x] Premium-gated Smart Condition Alerts entry
- [x] Premium Saved Home Waters placeholder

### Fishing Feed
- [x] Real-time feed stream (Firestore / in-memory Linux)
- [x] Species, bait, location, notes posts
- [x] Multi-photo attachments (local placeholder URIs; Storage-ready)
- [x] Like, comment, share, save actions
- [x] Public angler profiles
- [x] Full-screen photo viewer
- [x] Filter by fishing type

### Official Fishing Reports
- [x] Firestore `official_fishing_reports` collection
- [x] Area-based published reports
- [x] Local Fort Pierce fallback
- [x] Admin Report Editor (draft / publish) for admin users

### Tides & Moon
- [x] Tides screen with NOAA/local data
- [x] Moon & Bite screen with fishing score
- [x] Premium advanced tide forecast placeholder

### Tournaments
- [x] Upcoming / Results tabs
- [x] Distance filters from home waters
- [x] Tournament details with registration links
- [x] Firestore + local Florida samples

### Premium (V1 shell)
- [x] `PremiumGate` widget across Home, Tides, Reports
- [x] Premium screen with feature list and $4.99/month placeholder
- [x] Developer Premium Preview toggle (Linux only)
- [x] No real billing connected

### Smart Condition Alerts
- [x] Alert CRUD (premium users)
- [x] Preview mode for free users
- [x] Condition matching service (weather, tide, moon, score)
- [x] Firestore `fishing_condition_alerts` + Linux samples
- [x] In-app test notifications on Linux (no push yet)

### User profiles
- [x] Profile screen with home waters, species, premium badge
- [x] Public profile pages from feed
- [x] Onboarding location persisted to Firestore / local profile

### Settings
- [x] Settings screen (app info, home waters, coming-soon preferences)

---

## Features Still Using Placeholders

| Area | Status |
|------|--------|
| Interactive fishing map | Static preview UI only |
| 7-day weather forecast (premium) | Hardcoded sample text |
| Advanced tide chart | Placeholder chart on Tides screen |
| Saved Home Waters (premium) | Hardcoded multi-area display |
| Saved Spots / Catch Log (profile) | Coming soon snackbar |
| Password reset | Coming soon message |
| Feed photo upload (Firebase) | Local URI placeholders until Storage wired |
| Home tournament card | Stub data via `HomeDashboardService` |
| Push notifications | Interface only; Linux in-app SnackBar test |
| Premium billing | Subscribe button disabled |
| Water temperature in alerts | Uses air/conditions temp as proxy |

---

## Paid Services Still Needed

| Service | Purpose | V1 Status |
|---------|---------|-----------|
| Firebase (Spark/Blaze) | Auth, Firestore | Configured in `firebase_options.dart` |
| Firebase Storage | Feed photo uploads | Not integrated |
| Firebase Cloud Messaging | Push alerts | Not integrated |
| NOAA CO-OPS API | Tide data | Used (free public API) |
| Open-Meteo API | Weather data | Used (free public API) |
| App Store / Google Play | Distribution | Not submitted |
| Stripe / RevenueCat / IAP | Premium billing | Not integrated |
| Map provider (Google/Mapbox) | Interactive map | Not integrated |

---

## Android Testing Checklist

- [ ] `flutter build apk` / `flutter build appbundle` succeeds
- [ ] Firebase Auth: sign up, login, logout, session restore
- [ ] Firestore: feed posts, reports, tournaments, alerts persist
- [ ] NOAA tides load for Treasure Coast areas
- [ ] Open-Meteo weather loads
- [ ] Bottom nav and drawer: all items navigate correctly
- [ ] Back button returns from pushed screens
- [ ] Premium gates show locked state for free accounts
- [ ] Admin user can publish official reports (if admin doc set)
- [ ] No overflow on small phones (360×640) and tablets
- [ ] Offline / airplane mode shows friendly errors

---

## iOS Testing Checklist

- [ ] `flutter build ios` succeeds
- [ ] Firebase Auth and Firestore (same as Android)
- [ ] URL launcher opens tournament registration links
- [ ] Safe area / notch layouts correct
- [ ] Back swipe and navigation stack behave correctly
- [ ] Premium preview and gates work on device
- [ ] TestFlight build uploaded (when ready)

---

## Firebase Checklist

- [ ] `google-services.json` (Android) and `GoogleService-Info.plist` (iOS) present
- [ ] Firestore security rules deployed for:
  - `users`
  - `fishing_feed_posts`
  - `comments`
  - `saved_posts`
  - `official_fishing_reports`
  - `tournaments`
  - `fishing_condition_alerts`
- [ ] Firestore indexes for compound queries (comments by postId + createdAt, alerts by userId + createdAt)
- [ ] Firebase Storage bucket rules (when photos enabled)
- [ ] Admin users: `isAdmin: true` on `users/{uid}` doc
- [ ] Production vs dev project separation documented

---

## Play Store Checklist

- [ ] App signing key configured
- [ ] Package name finalized
- [ ] Store listing: title, description, screenshots
- [ ] Privacy policy URL
- [ ] Content rating questionnaire
- [ ] Target API level meets Google requirements
- [ ] Internal testing track upload
- [ ] Premium billing / subscriptions (future — not in V1)

---

## App Store Checklist

- [ ] Apple Developer account active
- [ ] Bundle ID and provisioning profiles
- [ ] App Store Connect listing
- [ ] Privacy nutrition labels
- [ ] Screenshot set for required device sizes
- [ ] TestFlight internal testing
- [ ] In-App Purchase configuration (future — not in V1)

---

## Known Limitations (V1)

1. **Linux dev mode** uses in-memory services; data does not persist across app restarts (except seeded samples).
2. **Firebase session restore** works on mobile/desktop Firebase builds; local Linux always requires login.
3. **Legacy Firebase users** created before onboarding persistence fix may still have default Fort Pierce until a profile edit flow ships.
4. **Map tab** is a visual preview only — no GPS map tiles or spot database.
5. **Premium content** behind gates is largely placeholder UI until live data sources are connected.
6. **No push notifications** — smart alerts evaluate in-app only.
7. **Feed photos** on Firebase builds use placeholder URIs until Storage upload is implemented.
8. **Password reset** not implemented — users see a coming-soon message.
9. **Firestore security rules** must be configured before public launch (not in app repo by default).
10. **Single home waters** per user — multi saved areas is premium placeholder only.

---

## Code Quality (V1 Audit)

- [x] `flutter analyze lib` passes with no issues
- [x] Removed unused `home_card.dart` widget
- [x] Auth: onboarding profile fields persisted
- [x] Auth: session restore on splash (Firebase)
- [x] Navigation: Settings screen wired from drawer and profile
- [x] Navigation: dead profile tiles show coming-soon feedback
- [x] Login: sign-in password requires non-empty only (not min length)
- [x] Error handling: generic catch on login/onboarding

---

## Quick Smoke Test (Linux)

```bash
flutter run -d linux
# Login: admin@ktt.com / admin123
# Verify: Home cards, Feed, Tournaments, Profile → Notifications → Smart Alerts
# Enable Developer Premium Preview → verify gated Home cards unlock
```

---

## Quick Smoke Test (Firebase device)

```bash
flutter run
# Create account via onboarding with chosen home waters
# Kill app and relaunch — should restore session to Home
# Post to feed, browse reports, create smart alert (premium)
```

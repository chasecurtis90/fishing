# KTT Fishing App — TODO After Launch

Post-launch priorities for Version 1.1 and beyond. No new V1 features — track follow-up work here.

---

## Critical (first 2 weeks)

- [ ] **Deploy Firestore rules** — Run `firebase deploy --only firestore:rules` and verify admin, feed, and user writes in production
- [ ] **Enable Firebase Storage** — Connect `firebase_feed_media_service.dart` for real photo uploads; remove local placeholder URIs on mobile
- [ ] **App Store / Play Store listings** — Screenshots, descriptions, privacy policy URLs
- [ ] **Production Firebase project audit** — Confirm Auth email templates, authorized domains, and API key restrictions
- [ ] **Set admin users in Firestore** — Manually set `isAdmin: true` on trusted `users/{uid}` documents

---

## High priority

- [ ] **Push notifications** — FCM integration for smart alerts, tournament reminders, and official reports
- [ ] **Premium billing** — RevenueCat, Stripe, or native store subscriptions; wire `isPremium` to purchase state
- [ ] **Password reset** — Firebase `sendPasswordResetEmail` flow from login screen
- [ ] **Email change** — Firebase re-authentication + update email in settings
- [ ] **Map screen** — Replace placeholder with real map (Google Maps / Mapbox) and saved spots
- [ ] **7-day forecast** — Replace home dashboard placeholder with live Open-Meteo multi-day data

---

## Medium priority

- [ ] **Report post / flag content** — User-facing report button on feed posts (admin moderation queue exists)
- [ ] **Offline caching** — Persist last-known tide, weather, and reports for poor connectivity
- [ ] **Deep linking** — Share links to feed posts, tournaments, and reports
- [ ] **Analytics** — Firebase Analytics events for key flows (signup, post, premium view)
- [ ] **Crash reporting** — Firebase Crashlytics or Sentry
- [ ] **Saved Spots & Catch Log** — Profile tiles currently show coming-soon

---

## Admin & content

- [ ] **Seed production tournaments** — Migrate Florida sample data or ingestion pipeline
- [ ] **Official reports schedule** — Daily publish workflow and push notification on new report
- [ ] **Feed moderation reports** — Connect user report action to `reportCount` field
- [ ] **Admin audit log** — Track admin actions (hide post, grant premium, publish report)

---

## Technical debt

- [ ] **Dependency injection** — Consider Provider/Riverpod if service wiring becomes unwieldy
- [ ] **Named routes / go_router** — Replace imperative `MaterialPageRoute` pushes
- [ ] **Settings screen split** — Break ~1500-line file into sub-screens folder
- [ ] **Integration tests** — Auth, onboarding, feed publish, admin report publish
- [ ] **CI pipeline** — `flutter analyze`, `flutter test`, and build on every PR

---

## Legal & compliance

- [ ] **Privacy Policy** — Publish full text at kttfishing.com/privacy
- [ ] **Terms of Service** — Publish full text at kttfishing.com/terms
- [ ] **GDPR / CCPA** — Data export and deletion verification beyond account delete
- [ ] **App privacy labels** — Apple App Privacy Details and Google Data Safety form

---

## Nice to have

- [ ] Dark/light theme toggle (settings currently follows system read-only)
- [ ] Widget / home screen shortcut for today's tide
- [ ] Apple Sign-In and Google Sign-In
- [ ] Tournament registration in-app (webview or deep link improvements)
- [ ] Expand species and location coverage beyond Treasure Coast

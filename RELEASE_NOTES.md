# KTT Fishing App — Release Notes

**Version:** 1.0.0  
**Release date:** July 2026  
**Platform:** Android, iOS, Windows, macOS, Linux (dev fallback)

---

## Overview

KTT Fishing App is the Treasure Coast fishing hub for tides, weather, official reports, tournaments, community feed, and premium condition tools. Version 1.0.0 is the first production release focused on St. Lucie and Martin counties.

---

## What's Included

### Core experience
- Email/password authentication with multi-step onboarding
- Home dashboard with live weather, tides, moon & bite score, and quick links
- Bottom navigation: Home, Feed, Map, Tournaments, Profile
- Drawer navigation with Fishing Reports, Premium, Settings, and Sign Out
- Dark navy + gold KTT theme throughout

### Fishing Feed
- Real-time community catch posts with species, bait, location, and notes
- Multi-photo posts with full-screen viewer
- Like, comment, save, and share actions
- Public angler profiles
- Filter by inshore, offshore, and freshwater

### Official Fishing Reports
- Area-based KTT admin reports (inshore, offshore, surf)
- Premium detailed outlook sections
- Admin draft/publish workflow

### Tides & Conditions
- NOAA tide data with local Linux fallback
- Open-Meteo weather integration
- Moon phase and fishing score outlook
- Tides screen with premium advanced forecast placeholder

### Tournaments
- Upcoming and completed Florida tournament listings
- Distance filters from home waters
- Registration links and results

### KTT Premium (V1 shell)
- Gated 7-day forecast, smart alerts, saved home waters, advanced tides
- Premium screen with feature overview
- Developer premium preview on Linux

### Smart Condition Alerts
- Create custom alerts for tide, wind, moon, and fishing score thresholds
- In-app notification placeholder on Linux
- Premium-gated with free preview mode

### Settings & Preferences
- Profile, home waters, species, units, and notification preferences
- Account management including sign out and delete account

### Admin Dashboard (admin users only)
- Official report management
- Feed moderation queue
- Tournament manager
- User management and analytics
- Linux development tools for sample data

---

## Production polish (1.0.0)

- Shared loading, empty, and error states with retry actions
- Friendly network, Firestore, and authentication error messages
- Optimized feed and tournament list rendering
- Shimmer placeholders on home dashboard cards
- Consistent button themes (elevated, filled, outlined, FAB)
- Semantic labels and improved touch targets
- Firestore security rules included (`firestore.rules`)
- Zero debug print statements in release code

---

## Known limitations

- Firebase Storage not connected — feed photos use local placeholder URIs on Linux; production uploads pending
- Push notifications not implemented — in-app alerts only on Linux dev
- Premium billing not connected — subscription is UI-only
- Password reset flow shows coming-soon message
- Map screen is a placeholder shell
- 7-day forecast on home uses static placeholder text for premium users

---

## Linux development

When Firebase is not configured, the app uses in-memory local services. Sign in with `admin@ktt.com` / `admin123` to test admin features.

---

## Upgrade notes

First public release — no prior version migration required.

---

## Support

Contact: support@kttfishing.com

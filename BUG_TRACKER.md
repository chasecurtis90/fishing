# KTT Fishing App — Bug Tracker

Track known issues, regressions, and production bugs. Update status as fixes ship.

**Legend:** `Open` · `In Progress` · `Fixed` · `Won't Fix`

---

## Open — Pre-launch known issues

| ID | Severity | Area | Description | Status |
|----|----------|------|-------------|--------|
| BUG-001 | Medium | Feed | Firebase Storage not connected — photos use placeholders until Storage upload ships | Open |
| BUG-002 | Medium | Notifications | No push notifications — smart alerts only show in-app on Linux dev | Open |
| BUG-003 | Low | Login | Forgot password shows coming-soon SnackBar instead of reset flow | Open |
| BUG-004 | Low | Map | Map tab is placeholder — no interactive map or spots | Open |
| BUG-005 | Low | Home | Premium 7-day forecast card shows static placeholder text | Open |
| BUG-006 | Low | Profile | Saved Spots and Catch Log tiles are coming-soon stubs | Open |
| BUG-007 | Medium | Security | Firestore rules must be deployed to production project before launch | Open |
| BUG-008 | Low | Settings | Email address change not implemented (read-only) | Open |

---

## Open — Edge cases

| ID | Severity | Area | Description | Status |
|----|----------|------|-------------|--------|
| EDGE-001 | Low | Auth | Firebase delete account may require recent login re-authentication | Open |
| EDGE-002 | Low | Feed | Pull-to-refresh re-subscribes stream rather than forcing network fetch | Open |
| EDGE-003 | Low | Tournaments | Empty state when all sample tournaments cleared via dev tools | Open |
| EDGE-004 | Low | Admin | Premium grant on Firebase available in user management (not dev-only label) | Open |

---

## Fixed — V1 production polish (July 2026)

| ID | Area | Description | Fixed in |
|----|------|-------------|----------|
| FIX-001 | UX | Inconsistent error messages showing raw exception text | 1.0.0 polish |
| FIX-002 | UX | Feed used eager ListView for all posts | 1.0.0 — SliverList.builder |
| FIX-003 | UX | No retry button on stream errors | 1.0.0 — AppErrorState |
| FIX-004 | UX | Inconsistent loading indicators across screens | 1.0.0 — AppLoadingView / AppShimmerCard |
| FIX-005 | Theme | OutlinedButton and FAB styles not in theme | 1.0.0 — app_theme.dart |
| FIX-006 | Security | No firestore.rules in repository | 1.0.0 — firestore.rules added |
| FIX-007 | Performance | Tournament upcoming tab used eager ListView | 1.0.0 — ListView.builder |
| FIX-008 | A11y | Missing semantic labels on loading states | 1.0.0 — Semantics on state widgets |

---

## Regression watchlist

Monitor these areas after each release:

- [ ] Sign up onboarding → home waters saved correctly
- [ ] Firebase session restore on app restart
- [ ] Admin dashboard hidden for non-admin users
- [ ] Premium gates block free users consistently
- [ ] Linux local fallback works without Firebase
- [ ] Feed hidden/deleted posts excluded from public feed
- [ ] Official report publish appears in consumer Fishing Reports screen

---

## How to report new bugs

1. Note device, OS, app version, and steps to reproduce
2. Include expected vs actual behavior
3. Attach screenshots or logs if available
4. Assign severity: **Critical** (crash/data loss), **High** (blocked flow), **Medium** (workaround exists), **Low** (cosmetic)

---

## Template for new entries

```markdown
| BUG-XXX | Severity | Area | Description | Open |
```

Replace `BUG-XXX` with the next ID and update status when fixed.

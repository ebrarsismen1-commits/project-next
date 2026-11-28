# App Store review notes: draft (T-8, Governance + Brand)

**Status:** this is a draft for governance to complete. It is linked from T-8 in RELEASE_READINESS.

- **Placeholders:** items in **[TBD]** depend on F-1, F-4 and F-5 and on E2's review-demo setup, so they can't be filled yet. The text below the line is what goes into App Store Connect → App Review Information → Notes, which allows about 4,000 characters; keep it under 3,500.
- **Language:** reviewer notes are in English.
- **Placeholder fields:** `{app_name}` waits for F-2.

**Open items for governance and E2 before this can be pasted:**
1. **Review demo access.** Sign-in is Apple or Google only (D-054), so App Review signs in with their own Apple ID. To see Arena and Crews without other users, we need a **pre-seeded review crew with an invite code** on the production server, with 5 demo members and activity. E2 has to build it (suggested as part of T-2 or T-5).
2. **A backend URL that is reachable during review** (F-4).
3. **Contact:** the Founder's name and phone number in the App Review contact fields (F-1). I don't put them here.

---

{app_name} is a free fitness app (Private Beta, no purchases) for small, invite-only groups ("Crews"). Each person gets a personal weekly target called "par", set from their own recent activity, so people who do different sports can take part in the same challenge.

**Signing in**
- Sign in with Apple or Google. There is no email/password account.
- After sign-in, the app asks for region and date of birth (age gate: 16+), then the consent choices. Every consent is optional.
- **To see Crews and Arena:** go to Arena → Crews → "Join with code" and enter **[TBD review invite code]**. That joins a demo crew with sample members and an active challenge.
- **Language:** the app follows the device language (English or Turkish).

**Apple Health (HealthKit)**
- **Read-only.** With the user's permission, we read steps, workouts and walking/running/cycling distance, to count activity toward the user's own target and challenges.
- We never write to Apple Health.
- A primer screen explains this before the system prompt, and the user can skip it and log activity manually.
- **Health data is never used for advertising or marketing, never sold, and never shared with third parties.** Crew members see only progress percentages and ranks.

**Location (live recording)**
- Requested as **"When In Use" only**, and only when the user starts a live recording of a run, walk or ride (Track → + → Record live).
- Location measures distance and draws the route. Background location updates continue **only during that user-started recording**, with the system location indicator, so the recording works with the screen locked. They stop when the recording is paused or finished.
- We never request "Always".
- Routes are visible only to their owner and are never shown to crews. For users aged 16–17, routes are not stored at all.

**Minors policy (16–17)**
- The minimum age is 16 (age gate at sign-up; under-16 creates no account).
- For 16–17-year-olds:
  - no calorie targets or nutrition rewards;
  - limited weekly targets;
  - other members see only percentage, rank and outcome;
  - routes are not stored.
- A guardian notice is shown where required.

**Nutrition ("Fuel")**
- A private food log. It is never shown to other users and never part of any challenge.
- No medical or weight-loss claims.

**Data and accounts**
- We do not sell personal data and show no ads.
- **Account deletion is in the app:** Profile → Delete account.
  - There is a 30-day recovery window, after which the data is erased.
  - Sign in with Apple tokens are revoked on deletion.
- Data export is available in Profile.

**Not a medical device.** The app gives no medical advice.

**Test tips**
- Apple Health data on a review device may be empty. Use Track → + → Add manually to log an activity and see the target update.
- Live recording needs the device to move. On a stationary device it records time and shows a "weak GPS" notice, which is expected.
- [TBD: build number, backend status page if any.]

# Phase 4 screen review (Arena and Crews)

- **Against:** [ARENA_CREWS_V1_2.md](ARENA_CREWS_V1_2.md) §9.
- **Captures:** `docs/engineering/screenshots/phase4/`.

## Round 1 (2026-11-27): dark TR first pass

**Passes:**
- Board: volt only on your row; every bar ends in an amber tick (glow), never passed; ranks are plain numbers; no red.
- Hero: mega %, progress, today's cap.
- Arena home: sections, crest, mini bar with tick, rank "1/5", neutral finished outcome.

**Engineering's questions, answered:**
1. **`LvLockedRow` (P1): yes, build it.** Lock icon + title + "Hesabında kullanılamıyor", not interactive, announced as "unavailable". A disabled toggle reads as "off by choice" and is announced as a switch, which is misleading for minors.
2. **Share link (P1 before beta):** the clipboard fallback is fine for the demo. Show the snackbar `crewLinkCopied` ("Davet bağlantısı kopyalandı"). Before beta, add a free share plugin (e.g. `share_plus`, BSD) so it opens the system share sheet. No spend.
3. **Captures still needed:** light, ar and AX5 for S-200, S-220, S-225, S-251 and S-252; the minor projection of the board (another user's view of a minor's row); an **ACTIVE** Crew Goal board (seed one); join 3/5 and 4/5 on the Par path (unit + planned days with the live daily-cap note).
4. **`inviteFrom(name)`:** it should be the **inviter's display name**. For invitations created at publish (R-INV-1), that's the challenge creator. Fall back to `inviteFromCrew(crew)` ("{crew} ekibinden davet") only when no person is available.

**P2:**
- Hero: add the `label` "Par hedefin" above the %. In dark the % sign is 40 px volt, as on Home.
- Board secondary line: unit · par ("Dakika · haftada 197 dk"), not the par alone.
- The board label carries the participant count ("Sıralama · 5").

## Round 2 (2026-11-27): R1 fixes, light / AX5 / ar, minor row, active Crew Goal

**Passes:**
- `LvLockedRow` (label "title, Hesabında kullanılamıyor").
- `crewLinkCopied`.
- `inviteFrom` uses the inviter's name, with the crew fallback.
- Hero label and volt % sign; "Sıralama · n"; "Aktif dakika · haftada 197 dk". The full metric names are fine; no new "Dakika" key needed.
- AX5 fixes: clamped titles, stacked rows and pills, scrolling invite sheet.
- ar mirroring correct; the punctuation reorders only because of the English fallback.
- Minor row projection: %, rank and markers only.
- Active Crew Goal: ink meter, statuses, no ranking.

**P1: Crew Goal amounts (R2-1)**
- Opted-in members show "%34" and your line shows "payın %31". The spec uses **amounts in the goal's unit**, not percentages: percentages invite comparison and "payın %31" is ambiguous.
- Fix: other opted-in members show the amount only ("120 dk"). Your line is `crewGoalYours(mine, share)` with both as amounts: "Senin katkın: 140 dk · payın 450 dk".

**P2:**
- **R2-2:** show `crewGoalCapNote` only when your counted contribution has reached 1.5× your share, not always.
- **R2-3:** the ar copy is a fallback, so the "?How is this scored" order isn't a defect. Keep the RTL isolates so it renders correctly once the Arabic copy lands.

**Still open:**
- The join steps on a starter-par account (a seed without history).
- The minor's own locked-row screen (sign in as the minor seed).
- The AX5 result screen.

These don't block the demo; capture them before beta.

## Round 3 (2026-11-27): closure
- **R2-1 ✅** Amounts are in the unit ("Senin katkın: 140 dk · payın 300 dk"; opted-in members "155 dk"). The API no longer sends a per-member percentage.
- **R2-2 ✅** The cap note appears only once you reach your cap (1.5×; 1.25× for minors per R-MIN-3).
- **R2-3 ✅** Isolates kept.

**Brand sign-off: Arena and Crews (Phase 4 UI) for the Founder demo.** No P0 or P1 is open. Before beta (in HANDOVER): starter-par join captures, the minor's own locked-row capture, the AX5 result, `share_plus`, the Arabic copy, and the counsel-approved legal texts.

## Round 4 (2026-11-27): before-beta captures
- Starter-path join (Hafif 60 / Orta 120 / Yoğun 180 dk → days step), the minor's own locked sharing step, the AX5 result (headline clamp, no mid-word break) and the share_plus system sheet: accepted as reported by Engineering 2.
- New key `joinCrewSeesListMinor` for the minor's S-245 ("İlerleme yüzdesi, sıralama, sonuç, işaretler"; pause count dropped to match R-MIN-2 strictly): par and unit are omitted for others (R-MIN-2).
- All before-beta design items are closed except the Arabic copy and the legal texts (Founder).
- Update: `joinCrewSeesListMinor` restored to include the pause count, because the server sends `paused_days_count` for a minor's row. The copy follows the actual projection. Flagged to governance and Challenge: R-MIN-2's text ("only %, rank, outcome") is stricter than the API projection. If they decide to omit the pause count, drop it from this string.
- **D-069:** R-MIN-2 wins. The server stops sending a minor's `paused_days_count` to others. `joinCrewSeesListMinor` is final: "İlerleme yüzdesi, sıralama, sonuç, işaretler" / "Progress %, rank, outcome, markers". The `PAUSED` marker chip must also be hidden on a minor's row for other viewers.
- D-069 follow-up: a minor's LATE_JOIN marker, seen by others, shows `markerLateJoinNoDay` ("Sonradan katıldı" / "Joined later") with no day number. The marker stays, because it explains the shorter window (R-LATE-4) without exposing data.

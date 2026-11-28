# Store listing draft v2: App Store (text and screenshot plan, unpublished)

> **D-071: v1 is iOS only.** The Play lines are kept for a later Android release only.
> **D-079: launch markets are Turkey and the USA** (this corrects D-078; EU localisation comes later). The TR listing serves Turkey. The EN listing is **US English** for the US storefront, with English (U.S.) as the primary localisation. ar stays hidden.
> **v2 (2026-11-29, T-7)** replaces v1. Following MARKET_SCAN_2026-11-29, it **leads with cross-sport par and Crews**: Motion and MoveTogether already claim "fair through personal goals", so "fair" is now a supporting point, not the headline. It adds live GPS recording (D-076).

- **Status:** **Draft. Not to be published or submitted.**
  - `{app_name}` is a placeholder until trademark clearance (D-032 / F-2).
  - Claims are limited to what v1 does. No health or weight-loss claims (R-SAFE).
- **Limits:** subtitle 30, promotional text 170, keywords 100. All fields below are counted.

## English

**Subtitle (22/30):** Every sport. One crew.

**Promotional text (148/170):** Run, walk, ride, lift or swim: it all counts toward your own par. Take on your crew and see who reaches their own goal, not who simply did the most.

**Description:**
Every sport counts. Take on your crew, whatever each of you does.

• One par, any sport. Your weekly par comes from your own recent activity: steps, active minutes or distance. A runner, a walker and someone at the gym can be in the same challenge.
• Crews, invite-only. Make a crew with the people you know. No public profiles, no chat with strangers.
• Three ways to play. Par Challenge, Consistency Challenge and Crew Goal, a shared target where nobody has to overdo it.
• Record live. Track a run, walk or ride with GPS, see time, distance and pace, and save it to your par. Only you see your route.
• Or connect Apple Health. Steps, workouts and distance are read automatically (read-only), or you can log them yourself.
• Built to stay fair. Daily limits stop one huge day from deciding a challenge, and everyone who reaches their par shares the top spot.
• Fuel, private. Log meals just for yourself. Food never appears in challenges or to your crew.
• Rest counts too. Pause days shrink your goal. No streaks to break.

Your data is never sold or used for ads. Delete your account in the app at any time.
For people aged 16 and over. Not a medical device and not medical advice.

**Keywords (89/100):** multisport,fitness challenge,crew,friends,steps,running,cycling,walking,workout,gps,habit

## Türkçe

**Alt başlık (19/30):** Her spor. Tek ekip.

**Tanıtım metni (158/170):** Koş, yürü, pedal çevir, ağırlık kaldır ya da yüz: hepsi kendi par hedefine sayılır. Ekibinle mücadele et; en çok yapan değil, kendi hedefine ulaşan öne çıkar.

**Açıklama:**
Her spor sayılır. Ekibinle, herkes ne yaparsa yapsın mücadele et.

• Tek par, her spor. Haftalık par hedefin kendi son aktivitenden belirlenir: adım, aktif dakika ya da mesafe. Koşan, yürüyen ve salona giden biri aynı mücadelede olabilir.
• Yalnızca davetle ekipler. Tanıdığın insanlarla ekip kur. Herkese açık profil yok, yabancılarla sohbet yok.
• Üç mod. Par Mücadelesi, Süreklilik Mücadelesi ve kimsenin abartmasına gerek olmayan ortak bir Ekip Hedefi.
• Canlı kaydet. Koşunu, yürüyüşünü ya da bisiklet turunu GPS ile kaydet; süre, mesafe ve tempoyu gör, par hedefine ekle. Rotanı yalnızca sen görürsün.
• Ya da Apple Health'i bağla. Adım, antrenman ve mesafe otomatik okunur (yalnızca okuma), ya da kendin kaydedersin.
• Adil kalmak için tasarlandı. Günlük sınırlar tek bir dev günün mücadeleyi belirlemesini engeller; par hedefine ulaşan herkes zirveyi paylaşır.
• Beslenme sana özel. Öğünlerini yalnızca kendin için kaydet; yiyecekler hiçbir zaman mücadelelerde ya da ekibinde görünmez.
• Dinlenmek de sayılır. Mola günleri hedefini küçültür. Kırılacak seri yok.

Verilerin satılmaz, reklam için kullanılmaz. Hesabını istediğin zaman uygulama içinden silebilirsin.
16 yaş ve üzeri içindir. Tıbbi bir cihaz değildir ve tıbbi tavsiye vermez.

**Anahtar kelimeler (86/100):** spor,mücadele,ekip,arkadaş,adım,koşu,bisiklet,yürüyüş,antrenman,gps,fitness,alışkanlık

## Screenshots (6, iPhone 6.9", 1320×2868)

Source: the Pist captures in `docs/engineering/screenshots/v2` (the TR store uses the `__dark_tr` captures). **The EN store needs `__dark_en` captures of the same screens; please capture them.**

| # | Capture | Caption TR | Caption EN | Note |
|---|---|---|---|---|
| 1 | `S-100__dark_tr_1.0` (Home lap) | Her spor kendi par hedefine sayılır | Every sport counts toward your own par | The signature screen |
| 2 | `S-221__dark_tr_1.0` (lane board) | Ekibinle aynı pistte, herkes kendi şeridinde | Your crew on one track, each in their own lane | **Re-capture with a mixed-sport demo** (Koşu km · Adım · Dakika). The current capture shows minutes only, which doesn't prove "cross-sport". |
| 3 | `S-251_crew__dark_tr_1.0` (crew home) | Yalnızca davetle ekipler. Sohbet yok, yabancı yok. | Invite-only crews. No chat, no strangers. | |
| 4 | `S-321` live recording (**to capture** once T-1 lands); fallback `S-300__dark_tr_1.0` | Koşunu canlı kaydet. Rotanı yalnızca sen görürsün. · fallback: Kendin kaydet ya da Apple Health'ten oku | Record your run live. Only you see your route. · fallback: Log it yourself or read it from Apple Health | A live screen with a route lane is the strongest "any sport" image |
| 5 | `S-230_final__dark_tr_1.0` (FINAL, shared top) | Par hedefine ulaşan herkes zirveyi paylaşır | Everyone who reaches their par shares the top spot | |
| 6 | `S-400_entries__dark_tr_1.0` (Fuel) | Beslenme sana özel. Asla mücadelede görünmez. | Fuel is private. Never part of a challenge. | Shows "DÜN · 1.260 kcal" at data size (R2 fix) |

**Composition**
- Full-bleed `#0B0D0C`.
- A caption band at the top, 300 px tall: Big Shoulders Display 800, uppercase (tr-aware), 88 px, `ink.primary`, at most 2 lines, 72 px side padding.
- The capture sits below at 88 % width, centred, with radius 56. No device frame and no extra effects.
- No name, logo or wordmark (D-032). Volt and amber appear only as they do in the captures.

**Before export, check every capture for:**
- the status bar at 09:41 with a full battery;
- no DEV sign-in;
- no placeholder legal text;
- demo names only (no real people).


## US storefront (D-079): what is ready and what isn't

**Text:**
- The EN fields above are US English and final for the US.
- The listing makes no metric claims. "Distance" covers km and miles, since the app follows the user's unit choice (S-015).
- US-specific notes:
  - Keywords are fine for the US.
  - "Not a medical device" is consistent with FDA general-wellness positioning, and the app makes no disease claims.
- **No DSA trader declaration** is needed for the US. It only becomes relevant when EU distribution starts later.

**App copy is now US English** (design ARBs):
- **Spelling:** judgment, Favorites, Crest color, kilometers.
- **Calories:** shown as **"cal"** (US food-label convention): `unitKcal` reads "{value} cal" and `createFoodEnergy` reads "Energy (cal)". TR stays "kcal". en_GB comes later with the EU.
- **Imperial GPS keys:** `recPaceValueMi` "{pace} /mi", `recSpeedValueMph` "{speed} mph", `recSplitAnnounceMi`, plus TR equivalents. Splits run per mile when units are imperial.

**EN screenshots: ✅ ready (reviewed 2026-11-29),** with one re-capture left.
- **Files:** E2's US captures in `screenshots/v2` (`*__dark_en_1.0`), made with the US region, imperial units, the store seed (Morning Crew: Sam, Lena, Ana, Marco) and no review account.
- **Set:** S-100, S-221_mixed, S-321-live, S-251_crew, S-230_final, S-400_entries.
- **Checked:**
  - **Units:** mi and /mi in S-321, and a distance par in mi on the board.
  - **Board:** no equal rounded % on it.
  - **Fuel:** calories shown as "cal", with everyday foods (Rolled oats, Plain yogurt, Red lentil soup).
  - **Dates:** en_US.
- **Left:** **re-capture S-100 in the morning**, so the kicker reads "GOOD MORNING". "GOOD EVENING" next to the fixed 09:41 status bar reads wrong.
- **TR set:** S-221_mixed is re-captured from the same seed.

The checklist below is kept as the record of what was required:
1. **Imperial units** (Profile → Units → Imperial, `aboutUnitsImperial`):
   - The S-221 board's distance par in **mi**.
   - S-321 live in **mi** with "/mi" pace.
   - The S-300 GPS row in mi.
   - The existing EN captures all show km.
   - **E2 must confirm that GPS (S-320 to S-322) honours imperial.** The app already does in the board and the manual log, but the GPS copy keys were metric-only until now.
2. **A store-safe EN seed:** US-neutral names (crew "Morning Crew", members Sam, Lena, Marco, Ana) and everyday US foods (oatmeal, Greek yogurt, lentil soup).
   - The current S-221_mixed shows the **review account** ("App Review", "Review Crew").
   - S-251 and S-400 show Turkish names.
   - The review crew must never appear in store shots.
3. **Dates:** the en_US format is correct for the US ("Sunday, November 29"). Capture with the device region set to the US.
4. **Apparent tie:** S-221 shows ranks 1 and 2 both at "27%". Governance and Challenge must decide: a decimal when the rounded values match, or show it as a tie. The store shot must not show equal % with different ranks.
5. **Fuel:** grams for macros are fine, since US food labels use g. Portion sizes stay in grams in v1; US users may expect oz, which is a possible later setting.

The TR set stays as listed. Re-capture TR S-221 from the store seed (no review account).

## Notes for review

- **Name:** `{app_name}` stays a placeholder (F-2). The subtitle and promotional text don't need the name.
- **Claims to verify against the build before submitting:**
  - invite-only crews;
  - in-app deletion;
  - Apple Health read-only;
  - GPS recording with a private route (D-076, in progress as T-1). Drop that bullet if T-1 doesn't ship in v1.
- **Age rating:** the in-app gate is 16+. The store questionnaire is a Founder action (F-7).

**[Later Android release]** Play short description (≤ 80): Every sport counts toward your own par. Challenge your crew. / **[Sonraki Android sürümü]** Her spor kendi par hedefine sayılır. Ekibinle mücadele et.

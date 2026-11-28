# Store listing draft v2: App Store (text and screenshot plan, unpublished)

> **D-071: v1 is iOS only.** The Play lines are kept for a later Android release only.
> **D-078: launch markets are Turkey and the EU together.** The TR listing serves Turkey. The EN listing is the **primary language, set as English (UK)**: it serves every EU storefront whose language we don't localise, and the UK and Ireland. ar stays hidden.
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


## EU storefronts (D-078): what is production-ready and what isn't

**Text:**
- The EN fields above are final for the EU. They use UK/EU-neutral spelling and metric units, and make no US-only claims.
- Set **English (UK) as the primary localisation** and Turkish as an extra one. EU users with other device languages then see EN.
- No DE, FR, ES or IT metadata in v1; that's an option after launch.
- **Before EU submission (Founder, F-7):** declare **DSA trader status** in App Store Connect. EU storefronts show a trader's address, phone and email on the listing. Without the declaration the app can't be distributed in the EU.

**EN screenshots: not ready yet.** I reviewed the existing `__dark_en` captures (S-100, S-221_mixed, S-321-live, S-400_entries, S-251_crew, S-230_final). They have three problems:
1. **The demo seed is not store-safe.**
   - S-221_mixed shows a member named **"App Review"** in a **"Review Crew"**, which is the review account.
   - S-251, the challenge titles and the Fuel foods are Turkish ("Sabah Ekibi", "Birlikte dakikalar", "Simit").
   - **Fix:** an EN store seed with plain English demo names (e.g. crew "Morning Crew", challenge "Mixed-sport week", members Sam, Lena, Marco, Ana) and everyday foods (porridge, yoghurt, lentil soup). The review crew stays separate and never appears in screenshots.
2. **The dates are US-format** ("Sunday, November 29", "Nov 25 – Dec 8"). For the EU the captures should use **en_GB** ("Sunday 29 November", "25 Nov – 8 Dec").
   - Capture with the device region set to the UK.
   - Check that the app formats dates from the device locale (`en_GB`), not `en_US`.
3. **Apparent tie on the board.** S-221_mixed shows ranks 1 and 2 both at "27%" (TR shows 3 and 4 both at "%20"). To a visitor that looks like a bug, since equal numbers should be "Tied". This is a Challenge or E2 rule question: either break the display tie with one decimal when the rounded % match, or rank equal *displayed* values as a tie. Until it's decided, the store capture must not show equal % with different ranks.

The TR set stays as listed. Re-capture S-221 TR from the same store seed (no review account), which also clears the tie.

## Notes for review

- **Name:** `{app_name}` stays a placeholder (F-2). The subtitle and promotional text don't need the name.
- **Claims to verify against the build before submitting:**
  - invite-only crews;
  - in-app deletion;
  - Apple Health read-only;
  - GPS recording with a private route (D-076, in progress as T-1). Drop that bullet if T-1 doesn't ship in v1.
- **Age rating:** the in-app gate is 16+. The store questionnaire is a Founder action (F-7).

**[Later Android release]** Play short description (≤ 80): Every sport counts toward your own par. Challenge your crew. / **[Sonraki Android sürümü]** Her spor kendi par hedefine sayılır. Ekibinle mücadele et.

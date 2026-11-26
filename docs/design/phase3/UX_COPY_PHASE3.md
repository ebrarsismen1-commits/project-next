# UX Copy — Phase 3 screens (EN final · TR final · AR placeholder)

- **Maintainer:** Brand & Product Design workstream
- **Status:** `Proposed` · Phase 3 (D-056). EN and TR are final for build; changes go through this document.
- **Date:** 2026-11-26
- **Source of truth:** [l10n/app_en.arb](l10n/app_en.arb) (template, with descriptions and placeholder types) and [l10n/app_tr.arb](l10n/app_tr.arb). **This table is generated from the ARB files**, so edit the ARB files, not this table.
- **Specs:** [FLUTTER_COMPONENT_SPECS.md](FLUTTER_COMPONENT_SPECS.md)
- **Arabic:** no `app_ar.arb` yet. AR is written natively once a copywriter is approved (an external, paid service, so it is escalated). Until then, `ar` goldens use the placeholder strings from [../system/design-system.html](../system/design-system.html) in a test-only ARB that never ships.

## 1. What is not in these files (by rule)

| Text | Where it comes from | Why |
|---|---|---|
| Privacy notice, consent body text, guardian notice (S-013), Health Connect rationale body (S-336) | Versioned legal documents, shown verbatim | Counsel-approved and frozen (D-053, D-054). PRIVACY_BY_DEFAULT §9.5: legal texts are documents, not strings. |
| Consent toggle labels (`consentPurpose*`) | In the ARB files, but **counsel must confirm** they match the approved notice | If they differ, the notice wording wins. |
| iOS/Android permission purpose strings | `InfoPlist.strings` / manifest | Drafts in SCREEN_INVENTORY §3; they must match the approved privacy text. |
| Sign in with Apple / Google button labels | Platform SDK or brand guidelines | Our keys are fallbacks only. |
| Numbers, dates, units | `intl` formatters (`NumberFormat`, `DateFormat`, plurals) | No string concatenation. Dates and pre-formatted values arrive as `String` placeholders. |

## 2. Voice decisions in this copy

1. **TR addresses the user as "sen".** This matches the friendly, peer-to-peer brand voice (BRAND_STRATEGY §7) and Turkish fitness-app norms. Legal documents keep whatever form counsel approved. (DD-035)
2. **"Par" in Turkish:** the term stays "par", but where it needs a suffix it becomes **"par hedefi / par hedefin"**. Writing "par'ının" breaks easily with vowel harmony in variables and reads awkwardly. The E3 test still compares "par" with "çıta". (DD-036)
3. **No suffix after a variable in TR:** "Şuraya ekle: {meal}", "Kazanıldı: {date}". Turkish case endings can't be chosen at runtime without knowing the word, so variables stay at the end or before a postposition such as "tarihinde".
4. **Fuel:** no "remaining", "over", "left", "goal" or "budget"; "reference" only for opted-in adults. The empty state says "No targets, no judgement."
5. **Minors:** "Not available on your account", never age. Quiet hours are stated as a fact.
6. **Deletion:** dates, not durations ("until 26 Dec"). No guilt, no "sad to see you go".
7. **Health:** no claims about denial on iOS. "Read-only" is stated as "we never write anything to your Health data".

## 3. Strings by screen


### common

| Key | EN | TR | Note |
|---|---|---|---|
| `actionContinue` | Continue | Devam et |  |
| `actionCancel` | Cancel | Vazgeç |  |
| `actionBack` | Back | Geri |  |
| `actionNotNow` | Not now | Şimdi değil |  |
| `actionSave` | Save | Kaydet |  |
| `actionDelete` | Delete | Sil |  |
| `actionEdit` | Edit | Düzenle |  |
| `actionDone` | Done | Bitti |  |
| `actionRetry` | Try again | Tekrar dene |  |
| `actionUndo` | Undo | Geri al |  |
| `actionClose` | Close | Kapat |  |
| `actionLearnMore` | Learn more | Daha fazla bilgi |  |
| `actionQuickLog` | Log | Kaydet | Top-bar + button semantics label |
| `stepOf` | Step {step} of {total} | Adım {step}/{total} | Step header |
| `lockedNotAvailable` | Not available on your account | Hesabında kullanılamıyor | Shown for 16–17 accounts; never mention age |
| `loading` | Loading | Yükleniyor | Screen reader label for skeletons |
| `syncWaiting` | Waiting to sync | Eşitlenmeyi bekliyor |  |
| `percentOfPar` | {percent} of your par | Par hedefinin {percent} kadarı | percent pre-formatted by NumberFormat.percentPattern. TR avoids a suffix after the number (vowel harmony) |
| `parLabel` | Par | Par |  |

### S-900

| Key | EN | TR | Note |
|---|---|---|---|
| `offlineBanner` | You're offline. Changes will sync later. | Çevrimdışısın. Değişiklikler sonra eşitlenecek. |  |
| `lastUpdated` | Last updated {time} | Son güncelleme: {time} |  |

### shell

| Key | EN | TR | Note |
|---|---|---|---|
| `tabHome` | Home | Ana sayfa |  |
| `tabArena` | Arena | Arena |  |
| `tabTrack` | Track | Takip |  |
| `tabFuel` | Fuel | Beslenme |  |
| `tabProfile` | Profile | Profil |  |

### S-001

| Key | EN | TR | Note |
|---|---|---|---|
| `welcomeTitle` | Everyone aims for their own par. | Herkes kendi par hedefine odaklanır. | No app name (D-032) |
| `welcomeCard1Title` | Any sport counts | Her spor sayılır |  |
| `welcomeCard1Body` | Walk, run, lift or swim. Your par comes from your own recent activity. | Yürü, koş, ağırlık çalış ya da yüz. Par hedefin kendi son aktivitenden hesaplanır. |  |
| `welcomeCard2Title` | Fair with friends | Arkadaşlarınla adil |  |
| `welcomeCard2Body` | Reach 100 % of your own par and you share the top spot. | Kendi par hedefinin %100'üne ulaş, zirveyi paylaş. |  |
| `welcomeCard3Title` | Food stays private | Beslenme sana özel |  |
| `welcomeCard3Body` | Only you can see what you eat. It's never part of a challenge. | Ne yediğini yalnızca sen görürsün. Hiçbir mücadelenin parçası olmaz. |  |
| `welcomeStart` | Get started | Başla |  |
| `welcomeSignIn` | I already have an account | Zaten hesabım var |  |

### S-002

| Key | EN | TR | Note |
|---|---|---|---|
| `signInTitle` | Sign in to continue | Devam etmek için giriş yap |  |
| `signInApple` | Continue with Apple | Apple ile devam et | Follow Apple button guidelines; the system button may supply its own label |
| `signInGoogle` | Continue with Google | Google ile devam et | Follow Google branding guidelines |
| `signInLegal` | By continuing you agree to the Terms. Read how we use your data in the Privacy Notice. | Devam ederek Kullanım Koşulları'nı kabul etmiş olursun. Verilerini nasıl kullandığımızı Gizlilik Bildirimi'nde okuyabilirsin. | Links open the approved documents |
| `signInFailed` | Sign-in didn't work. Please try again. | Giriş yapılamadı. Lütfen tekrar dene. |  |
| `signInLinkRequired` | This email already has an account. Sign in the way you did before, then link this method in Settings. | Bu e-postayla açılmış bir hesap zaten var. Önce daha önce kullandığın yöntemle giriş yap, sonra bu yöntemi Ayarlar'dan bağla. | API 409 account_exists_link_required |

### S-004

| Key | EN | TR | Note |
|---|---|---|---|
| `restoreTitle` | Restore your account? | Hesabını geri yüklemek ister misin? |  |
| `restoreBody` | Your account is scheduled for deletion on {date}. Restore it to keep everything. | Hesabın {date} tarihinde silinecek. Geri yüklersen her şey korunur. |  |
| `restoreConfirm` | Restore account | Hesabı geri yükle |  |
| `restoreContinueDeletion` | Continue with deletion | Silmeye devam et |  |

### S-010

| Key | EN | TR | Note |
|---|---|---|---|
| `regionTitle` | Where do you live? | Nerede yaşıyorsun? |  |
| `regionBody` | This decides which privacy rules apply to your data. | Verilerine hangi gizlilik kurallarının uygulanacağını bu seçim belirler. |  |

### S-011

| Key | EN | TR | Note |
|---|---|---|---|
| `ageGateTitle` | When were you born? | Ne zaman doğdun? |  |
| `ageGateBody` | We ask so we can apply the right rules for your age. We only keep the month and year. | Yaşına uygun kuralları uygulayabilmek için soruyoruz. Yalnızca ay ve yılı saklarız. |  |
| `ageGateMonth` | Month | Ay |  |
| `ageGateYear` | Year | Yıl |  |
| `ageGateChooseBoth` | Choose month and year | Ay ve yılı seç | Disabled-button reason |

### S-012

| Key | EN | TR | Note |
|---|---|---|---|
| `under16Title` | You can't create an account yet | Henüz hesap oluşturamazsın |  |
| `under16Body` | This app is for people aged 16 and over. Nothing you entered has been saved. | Bu uygulama 16 yaş ve üzeri içindir. Girdiğin hiçbir bilgi kaydedilmedi. | Neutral; no workaround hints |

### S-013

| Key | EN | TR | Note |
|---|---|---|---|
| `guardianTitle` | A parent or guardian needs to agree first | Önce bir ebeveynin ya da vasinin onayı gerekiyor | Body = counsel-approved guardian notice, loaded verbatim (D-054) |

### S-014

| Key | EN | TR | Note |
|---|---|---|---|
| `consentTitle` | Your privacy choices | Gizlilik tercihlerin |  |
| `consentIntro` | Each choice stays off until you turn it on. You can change any of them later in Settings. | Her seçenek sen açana kadar kapalı kalır. İstediğini daha sonra Ayarlar'dan değiştirebilirsin. |  |
| `consentReadFull` | Read the full privacy notice | Gizlilik bildiriminin tamamını oku |  |
| `consentPurposeSensitive` | Food logging (Fuel) | Beslenme kaydı | Purpose SENSITIVE_DATA_PROCESSING. Must match the approved notice; counsel to confirm |
| `consentPurposeHealthSteps` | Steps from Apple Health or Health Connect | Apple Health veya Health Connect'ten adımlar | Purpose HEALTH_STEPS; counsel to confirm |
| `consentPurposeHealthWorkouts` | Workouts and active time | Antrenmanlar ve aktif süre | Purpose HEALTH_WORKOUTS; counsel to confirm |
| `consentPurposeHealthDistance` | Distance | Mesafe | Purpose HEALTH_DISTANCE; counsel to confirm |
| `consentPurposeAnalytics` | Help improve the app with usage data | Kullanım verileriyle uygulamanın gelişmesine yardım et | Purpose ANALYTICS. 'Anonymous' left out until E confirms it is accurate |
| `consentFooter` | You can use the app without turning any of these on. | Bunların hiçbirini açmadan da uygulamayı kullanabilirsin. |  |

### S-015

| Key | EN | TR | Note |
|---|---|---|---|
| `aboutTitle` | About you | Seni tanıyalım |  |
| `aboutName` | Display name | Görünen ad |  |
| `aboutNameHelp` | Your crew sees this name. | Ekibin bu adı görür. |  |
| `aboutUnits` | Units | Birimler |  |
| `aboutUnitsMetric` | Metric (km, kg) | Metrik (km, kg) |  |
| `aboutUnitsImperial` | Imperial (mi, lb) | Emperyal (mil, lb) |  |
| `aboutDigits` | Numbers | Rakamlar |  |
| `aboutDigitsWestern` | 0 1 2 3 | 0 1 2 3 |  |
| `aboutDigitsEastern` | ٠ ١ ٢ ٣ | ٠ ١ ٢ ٣ |  |

### S-016

| Key | EN | TR | Note |
|---|---|---|---|
| `activitiesTitle` | What do you usually do? | Genelde ne yaparsın? |  |
| `activitiesBody` | Pick any. This only sets up your shortcuts. | İstediklerini seç. Bu yalnızca kısayollarını ayarlar. |  |
| `sportWalking` | Walking | Yürüyüş |  |
| `sportRunning` | Running | Koşu |  |
| `sportCycling` | Cycling | Bisiklet |  |
| `sportSwimming` | Swimming | Yüzme |  |
| `sportStrength` | Strength | Kuvvet |  |
| `sportPilatesYoga` | Pilates & yoga | Pilates ve yoga |  |
| `sportTeam` | Team sports | Takım sporları |  |
| `sportOther` | Other | Diğer |  |

### S-018

| Key | EN | TR | Note |
|---|---|---|---|
| `parIntroTitle` | Everyone aims for their own par. | Herkes kendi par hedefine odaklanır. | PAR_EXPLAINER_COPY §3.1. TR 'par hedefi' gloss; E3 tests 'par' vs 'çıta' |
| `parIntroBody` | Your par comes from your own recent activity, so a walker, a lifter and a runner can share the same challenge. | Par hedefin kendi son aktivitenden hesaplanır. Böylece yürüyen, ağırlık çalışan ve koşan biri aynı mücadeleyi paylaşabilir. |  |
| `parIntroHow` | How it works | Nasıl çalışır? |  |
| `parHowTitle` | How par works | Par nasıl çalışır? |  |
| `parHowStep1` | We work out your par from your last 4 weeks of activity. New here? Pick a starter par, and we'll learn your level as you go. | Par hedefini son 4 haftalık aktivitenden hesaplarız. Yeni misin? Bir başlangıç hedefi seç; seviyeni zamanla öğreniriz. | §3.2; 4 weeks [C2] |
| `parHowStep2` | Workouts that match the challenge's rules count, up to a daily limit. So one huge day can't decide the challenge. | Mücadelenin kurallarına uyan antrenmanlar günlük bir sınıra kadar sayılır. Böylece tek bir dev gün mücadeleyi belirleyemez. |  |
| `parHowStep3` | Reach 100 % of your par to share the top spot. The board ranks how close everyone is to their own par, whatever the sport. | Zirveyi paylaşmak için par hedefinin %100'üne ulaş. Sıralama, sporu ne olursa olsun herkesin kendi hedefine ne kadar yaklaştığına bakar. |  |
| `parHowWhyNotLow` | Why can't I just pick a low par? Your par comes from what you've actually done. It's locked when a challenge starts and only updates between challenges. | Neden düşük bir hedef seçemiyorum? Par hedefin gerçekten yaptıklarından gelir. Mücadele başlarken sabitlenir, yalnızca mücadeleler arasında güncellenir. |  |

### S-017/S-331

| Key | EN | TR | Note |
|---|---|---|---|
| `healthPrimerTitle` | Count your workouts automatically | Antrenmanların otomatik sayılsın | Lists must match the approved privacy text (D-054) |

### S-331

| Key | EN | TR | Note |
|---|---|---|---|
| `healthPrimerReads` | What we read | Okuduklarımız |  |
| `healthPrimerReadSteps` | Steps | Adımlar |  |
| `healthPrimerReadWorkouts` | Workouts | Antrenmanlar |  |
| `healthPrimerReadActiveTime` | Active time | Aktif süre |  |
| `healthPrimerReadDistance` | Distance | Mesafe |  |
| `healthPrimerNever` | What we never do | Asla yapmadıklarımız |  |
| `healthPrimerNeverAds` | Use it for ads | Reklam için kullanmak |  |
| `healthPrimerNeverSell` | Sell it | Satmak |  |
| `healthPrimerNeverShare` | Show it to your crew unless you choose | Sen seçmedikçe ekibine göstermek |  |
| `healthPrimerNeverWrite` | Write anything to your Health data | Sağlık verilerine bir şey yazmak | Read-only, D-019 |

### primers

| Key | EN | TR | Note |
|---|---|---|---|
| `primerChangeLater` | You can change this anytime in Settings. | Bunu istediğin zaman Ayarlar'dan değiştirebilirsin. |  |

### S-332

| Key | EN | TR | Note |
|---|---|---|---|
| `healthResultIosTitle` | You're set up | Kurulum tamam |  |
| `healthResultIosBody` | New activity from Apple Health will appear in Track. If nothing shows up, check Health → Sharing → Apps. | Apple Health'teki yeni aktiviteler Takip'te görünecek. Bir şey görünmezse Sağlık → Paylaşım → Uygulamalar'ı kontrol et. | No claim about what was denied |
| `healthResultAndroidTitle` | Here's what you shared | Paylaştıkların |  |
| `healthResultAndroidGranted` | Shared | Paylaşıldı |  |
| `healthResultAndroidNotGranted` | Not shared | Paylaşılmadı |  |

### S-333

| Key | EN | TR | Note |
|---|---|---|---|
| `healthNoDataTitle` | No activity found yet | Henüz aktivite bulunamadı |  |
| `healthNoDataBody` | It can take a few minutes. You can also log activity yourself. | Bu birkaç dakika sürebilir. Aktiviteni kendin de kaydedebilirsin. |  |
| `healthNoDataManual` | Log manually | Elle kaydet |  |

### S-335

| Key | EN | TR | Note |
|---|---|---|---|
| `hcUnavailableTitle` | Health Connect is needed | Health Connect gerekiyor |  |
| `hcUnavailableBody` | Install or update Health Connect to import activity, or log it yourself. | Aktiviteyi içe aktarmak için Health Connect'i yükle ya da güncelle. İstersen kendin de kaydedebilirsin. |  |
| `hcUnavailableInstall` | Open Play Store | Play Store'u aç |  |

### S-336

| Key | EN | TR | Note |
|---|---|---|---|
| `hcRationaleTitle` | How we use your Health Connect data | Health Connect verilerini nasıl kullanıyoruz? | Body must be the approved privacy text |

### S-413

| Key | EN | TR | Note |
|---|---|---|---|
| `cameraPrimerTitle` | Scan food barcodes | Yiyecek barkodlarını tara |  |
| `cameraPrimerBody` | We use the camera only to read barcodes. No photos are saved. | Kamerayı yalnızca barkod okumak için kullanırız. Hiçbir fotoğraf kaydedilmez. |  |

### S-904

| Key | EN | TR | Note |
|---|---|---|---|
| `notifPrimerTitle` | Know when a challenge starts or ends | Mücadele başladığında ya da bittiğinde haberin olsun |  |
| `notifPrimerBody` | You choose which notifications you get. | Hangi bildirimleri alacağını sen seçersin. |  |
| `notifPrimerQuietHours` | No challenge notifications between 21:00 and 09:00. | 21.00 ile 09.00 arasında mücadele bildirimi gönderilmez. | Shown to 16–17 accounts as a plain fact |

### S-100

| Key | EN | TR | Note |
|---|---|---|---|
| `homeTitle` | Home | Ana sayfa |  |
| `homeSectionChallenges` | Challenges | Mücadeleler |  |
| `homeSectionWeek` | This week | Bu hafta |  |
| `homeSectionFuel` | Fuel | Beslenme |  |
| `homeEmptyTitle` | Your week starts here | Haftan burada başlıyor |  |
| `homeEmptyBody` | Log an activity or connect Apple Health or Health Connect. | Bir aktivite kaydet ya da Apple Health veya Health Connect'i bağla. |  |
| `homeEmptyAction` | Log your first activity | İlk aktiviteni kaydet |  |
| `challengeDaysLeft` | {count, plural, =0{Last day} =1{1 day left} other{{count} days left}} | {count, plural, =0{Son gün} other{{count} gün kaldı}} |  |
| `inviteFrom` | Invite from {name} | {name} seni davet etti |  |
| `inviteJoin` | Join | Katıl |  |
| `modeParChallenge` | Par Challenge | Par Mücadelesi | D-037; TR alternative 'Çıta Mücadelesi' in E3 |
| `modeConsistencyChallenge` | Consistency Challenge | Süreklilik Mücadelesi | D-037 |
| `modeCrewGoal` | Crew Goal | Ekip Hedefi | D-037 |

### S-110

| Key | EN | TR | Note |
|---|---|---|---|
| `notificationsTitle` | Notifications | Bildirimler |  |
| `notificationsEmptyTitle` | Nothing new | Yeni bir şey yok |  |
| `notificationsEmptyBody` | Invitations and challenge results will show up here. | Davetler ve mücadele sonuçları burada görünecek. |  |

### S-120

| Key | EN | TR | Note |
|---|---|---|---|
| `quickLogTitle` | What do you want to log? | Ne kaydetmek istersin? |  |
| `quickLogActivity` | Activity | Aktivite |  |
| `quickLogFood` | Food | Yiyecek |  |

### S-300

| Key | EN | TR | Note |
|---|---|---|---|
| `trackTitle` | Track | Takip |  |
| `trackSectionRecent` | Recent activity | Son aktiviteler |  |
| `trackSectionSources` | Sources | Kaynaklar |  |
| `trackSectionPars` | My pars | Par hedeflerim |  |
| `trackEmptyTitle` | No activity yet | Henüz aktivite yok |  |
| `trackEmptyBody` | Log a workout or connect a source to see your week. | Haftanı görmek için bir antrenman kaydet ya da bir kaynak bağla. |  |
| `weekTotal` | Total: {value} | Toplam: {value} | value pre-formatted with unit |

### units

| Key | EN | TR | Note |
|---|---|---|---|
| `unitSteps` | {count, plural, =1{1 step} other{{count} steps}} | {count} adım |  |
| `unitSessions` | {count, plural, =1{1 session} other{{count} sessions}} | {count} seans |  |
| `unitMinutes` | {count} min | {count} dk |  |
| `unitKm` | {value} km | {value} km | value from NumberFormat |
| `unitKcal` | {value} kcal | {value} kcal |  |

### S-310

| Key | EN | TR | Note |
|---|---|---|---|
| `logTitle` | Log activity | Aktivite kaydet |  |
| `logFamily` | Type | Tür |  |
| `logDuration` | Duration | Süre |  |
| `logDistance` | Distance | Mesafe |  |
| `logSessions` | Sessions | Seans |  |
| `logDate` | Date | Tarih |  |
| `logBackdateHint` | You can add activity from the last {hours} hours. | Son {hours} saate ait aktiviteleri ekleyebilirsin. | backdate_hours from config (D-059: 48). Never hard-code |
| `logSave` | Save activity | Aktiviteyi kaydet |  |
| `logSaved` | Activity saved | Aktivite kaydedildi |  |
| `logSavedOffline` | Saved. It will sync when you're online. | Kaydedildi. Çevrimiçi olunca eşitlenecek. |  |
| `logErrorDuration` | Enter a duration | Bir süre gir |  |

### S-311

| Key | EN | TR | Note |
|---|---|---|---|
| `sourceAppleHealth` | Apple Health | Apple Health |  |
| `sourceHealthConnect` | Health Connect | Health Connect |  |
| `sourceManual` | Added by you | Senin eklediğin |  |
| `activityCountedIn` | {count, plural, =0{Not counted in a challenge} =1{Counted in 1 challenge} other{Counted in {count} challenges}} | {count, plural, =0{Hiçbir mücadelede sayılmıyor} other{{count} mücadelede sayılıyor}} |  |
| `activityMerged` | Merged with a matching Health workout, so it isn't counted twice. | İki kez sayılmasın diye eşleşen bir Sağlık antrenmanıyla birleştirildi. | RK-013 |

### S-312

| Key | EN | TR | Note |
|---|---|---|---|
| `deleteActivityTitle` | Delete this activity? | Bu aktivite silinsin mi? |  |
| `deleteActivityBody` | {count, plural, =0{It will be removed from your history.} =1{It will be removed from your history and from 1 challenge.} other{It will be removed from your history and from {count} challenges.}} | {count, plural, =0{Geçmişinden kaldırılacak.} other{Geçmişinden ve {count} mücadeleden kaldırılacak.}} |  |

### S-320

| Key | EN | TR | Note |
|---|---|---|---|
| `historyTitle` | History | Geçmiş |  |
| `historyList` | List | Liste |  |
| `historyCalendar` | Calendar | Takvim |  |
| `historyEmptyTitle` | Nothing logged yet | Henüz kayıt yok |  |

### S-330

| Key | EN | TR | Note |
|---|---|---|---|
| `sourcesTitle` | Sources | Kaynaklar |  |
| `sourceConnected` | Connected · synced {time} | Bağlı · son eşitleme {time} |  |
| `sourceNotConnected` | Not connected | Bağlı değil |  |
| `sourcePartial` | Partly connected: {types} | Kısmen bağlı: {types} | types = localised list |
| `sourceConnect` | Connect | Bağla |  |
| `sourceSyncError` | Couldn't sync with {source}. | {source} ile eşitleme yapılamadı. | System fault → LvBanner.error |

### S-334

| Key | EN | TR | Note |
|---|---|---|---|
| `disconnectTitle` | Disconnect {source}? | {source} bağlantısı kesilsin mi? |  |
| `disconnectKeep` | Keep activities already imported | İçe aktarılan aktiviteler kalsın |  |
| `disconnectDelete` | Delete activities imported from {source} | {source} kaynağından aktarılan aktiviteleri sil |  |
| `disconnectConfirm` | Disconnect | Bağlantıyı kes |  |
| `disconnectHowToRemoveIos` | To remove access completely, also turn it off in Health → Sharing → Apps. | Erişimi tamamen kaldırmak için Sağlık → Paylaşım → Uygulamalar'dan da kapat. |  |
| `disconnectHowToRemoveAndroid` | To remove access completely, also turn it off in Health Connect → App permissions. | Erişimi tamamen kaldırmak için Health Connect → Uygulama izinleri'nden de kapat. |  |

### S-340

| Key | EN | TR | Note |
|---|---|---|---|
| `myParsTitle` | My pars | Par hedeflerim |  |
| `myParsNextUpdate` | Updates after your current challenges end, on {date} at the earliest. | Mevcut mücadelelerin bittikten sonra, en erken {date} tarihinde güncellenir. |  |
| `myParsEmptyTitle` | No par yet | Henüz par hedefin yok |  |
| `myParsEmptyBody` | Your par appears after about 2 weeks of activity, or when you pick a starter par in a challenge. | Par hedefin yaklaşık 2 haftalık aktiviteden sonra ya da bir mücadelede başlangıç hedefi seçtiğinde görünür. | 14-day calibration [C2] |
| `parComeback` | Comeback par | Dönüş hedefi | Chip |
| `parStarter` | Starter par | Başlangıç hedefi | Chip |

### S-341

| Key | EN | TR | Note |
|---|---|---|---|
| `parBreakdownTitle` | How your par was set | Par hedefin nasıl belirlendi? |  |
| `parBreakdownBody` | Your par is based on your last 4 weeks. | Par hedefin son 4 haftana dayanır. |  |
| `parFloorNote` | This par also uses your longer history, so one quiet month doesn't lower it too much. | Bu hedef uzun dönem geçmişini de kullanır; böylece tek bir sakin ay onu fazla düşürmez. | Neutral wording for the floor |

### S-400

| Key | EN | TR | Note |
|---|---|---|---|
| `fuelTitle` | Fuel | Beslenme |  |
| `fuelPrivacyLine` | Only you can see Fuel | Beslenme bilgilerini yalnızca sen görürsün | On every Fuel screen |
| `fuelToday` | Today | Bugün |  |
| `fuelYesterday` | Yesterday | Dün |  |
| `mealBreakfast` | Breakfast | Kahvaltı |  |
| `mealLunch` | Lunch | Öğle yemeği |  |
| `mealDinner` | Dinner | Akşam yemeği |  |
| `mealSnacks` | Snacks | Ara öğünler |  |
| `fuelAdd` | Add | Ekle |  |
| `fuelAddTo` | Add to {meal} | Şuraya ekle: {meal} | TR avoids a case suffix on a variable |
| `macroProtein` | Protein {grams} g | Protein {grams} g |  |
| `macroCarbs` | Carbs {grams} g | Karbonhidrat {grams} g |  |
| `macroFat` | Fat {grams} g | Yağ {grams} g |  |
| `fuelSplitNote` | Today's split by grams | Bugünün gram bazında dağılımı | Never 'progress' |
| `fuelEmptyTitle` | Nothing logged today | Bugün kayıt yok |  |
| `fuelEmptyBody` | Add what you eat when it suits you. No targets, no judgement. | Ne yediğini istediğin zaman ekle. Hedef yok, yargı yok. |  |
| `fuelDeleted` | Entry deleted | Kayıt silindi |  |

### S-431

| Key | EN | TR | Note |
|---|---|---|---|
| `fuelDailyReference` | Your daily reference: {kcal} | Günlük referansın: {kcal} | Adults, opt-in only. Never remaining/over |
| `fuelReferenceTitle` | Daily reference | Günlük referans |  |
| `fuelReferenceToggle` | Show a daily reference | Günlük referans göster |  |
| `fuelReferenceBody` | Off by default. It appears as a plain number next to your total. It never counts down or marks a day. | Varsayılan olarak kapalıdır. Toplamının yanında sade bir sayı olarak görünür; geri saymaz, günleri işaretlemez. |  |
| `fuelReferenceMinimum` | The lowest reference you can set is {kcal}. | Belirleyebileceğin en düşük referans: {kcal}. | Minimum from E/C (RK-026); neutral helper |

### S-410

| Key | EN | TR | Note |
|---|---|---|---|
| `foodSearchHint` | Search foods | Yiyecek ara |  |
| `foodSearchRecents` | Recent | Son eklenenler |  |
| `foodSearchFavourites` | Favourites | Favoriler |  |
| `foodSearchNoResults` | No match for “{query}” | “{query}” için sonuç yok |  |
| `foodSearchCreate` | Create a food | Yiyecek oluştur |  |
| `foodSearchOffline` | You're offline, so only your recent foods are shown. | Çevrimdışısın; yalnızca son eklediğin yiyecekler gösteriliyor. |  |
| `foodSourceYours` | Your food | Senin yiyeceğin |  |
| `foodSourceDatabase` | Database | Veritabanı |  |

### S-411

| Key | EN | TR | Note |
|---|---|---|---|
| `scanTitle` | Scan a barcode | Barkod tara |  |
| `scanTorch` | Light | Işık |  |
| `scanEnterManually` | Enter manually | Elle gir |  |
| `scanLookupQueued` | Saved. We'll look it up when you're online. | Kaydedildi. Çevrimiçi olunca arayacağız. |  |

### S-414

| Key | EN | TR | Note |
|---|---|---|---|
| `barcodeNotFoundTitle` | We don't know this one yet | Bu ürünü henüz tanımıyoruz |  |
| `barcodeNotFoundBody` | Add it once and it will be in your foods next time. | Bir kez ekle, bir dahaki sefere yiyeceklerinde hazır olsun. |  |
| `barcodeNotFoundCreate` | Add this food | Bu yiyeceği ekle |  |

### S-412

| Key | EN | TR | Note |
|---|---|---|---|
| `portionTitle` | How much? | Ne kadar? |  |
| `portionServing` | Serving | Porsiyon |  |
| `portionGrams` | Grams | Gram |  |

### S-420

| Key | EN | TR | Note |
|---|---|---|---|
| `myFoodsTitle` | My foods | Yiyeceklerim |  |
| `myFoodsEmpty` | Foods you create appear here. | Oluşturduğun yiyecekler burada görünür. |  |

### S-421

| Key | EN | TR | Note |
|---|---|---|---|
| `createFoodTitle` | Create a food | Yiyecek oluştur |  |
| `createFoodName` | Name | Ad |  |
| `createFoodServing` | Serving size | Porsiyon miktarı |  |
| `createFoodEnergy` | Energy (kcal) | Enerji (kcal) |  |
| `createFoodProtein` | Protein (g) | Protein (g) |  |
| `createFoodCarbs` | Carbs (g) | Karbonhidrat (g) |  |
| `createFoodFat` | Fat (g) | Yağ (g) |  |
| `createFoodErrorName` | Enter a name | Bir ad gir |  |

### S-422

| Key | EN | TR | Note |
|---|---|---|---|
| `savedMealsTitle` | Saved meals | Kayıtlı öğünler |  |
| `savedMealsEmpty` | Save a meal you often eat to add it in one tap. | Sık yediğin bir öğünü kaydet, tek dokunuşla ekle. |  |

### S-401

| Key | EN | TR | Note |
|---|---|---|---|
| `mealSaveAs` | Save as meal | Öğün olarak kaydet |  |
| `mealCopyTo` | Copy to another day | Başka bir güne kopyala |  |

### S-430

| Key | EN | TR | Note |
|---|---|---|---|
| `fuelHistoryTitle` | Fuel history | Beslenme geçmişi |  |
| `fuelHistoryWeekAvg` | Weekly average: {kcal} a day | Haftalık ortalama: günde {kcal} | Neutral; no good/bad marks |

### S-500

| Key | EN | TR | Note |
|---|---|---|---|
| `profileTitle` | Profile | Profil |  |
| `profileStatsActiveDays` | Active days | Aktif günler |  |
| `profileStatsWorkouts` | Workouts | Antrenmanlar |  |
| `profileStatsThisMonth` | This month | Bu ay |  |
| `profileBadges` | Badges | Rozetler |  |
| `profileSettings` | Settings | Ayarlar |  |

### S-510

| Key | EN | TR | Note |
|---|---|---|---|
| `xpEntry` | +{xp} XP · {reason} | +{xp} XP · {reason} | Activity only (D-040) |
| `statsEmpty` | Your stats grow as you log activity. | Aktivite kaydettikçe istatistiklerin oluşur. |  |

### S-511

| Key | EN | TR | Note |
|---|---|---|---|
| `badgeHowToEarn` | How to earn | Nasıl kazanılır? |  |
| `badgeEarnedOn` | Earned {date} | Kazanıldı: {date} |  |

### S-520

| Key | EN | TR | Note |
|---|---|---|---|
| `settingsTitle` | Settings | Ayarlar |  |
| `settingsPrivacy` | Privacy & visibility | Gizlilik ve görünürlük |  |
| `settingsConsents` | Your consents | Onayların |  |
| `settingsSafety` | Safety | Güvenlik |  |
| `settingsNotifications` | Notifications | Bildirimler |  |
| `settingsLanguage` | Language, region & units | Dil, bölge ve birimler |  |
| `settingsHelp` | Help & legal | Yardım ve yasal bilgiler |  |
| `settingsAccount` | Account | Hesap |  |

### S-521

| Key | EN | TR | Note |
|---|---|---|---|
| `privacyProfileVisibility` | Who can see my profile | Profilimi kimler görebilir? |  |
| `privacyCrewOnly` | My crews only | Yalnızca ekiplerim |  |

### S-522

| Key | EN | TR | Note |
|---|---|---|---|
| `consentsVersion` | Notice {version} · {date} | Bildirim {version} · {date} |  |
| `consentsOn` | On | Açık |  |
| `consentsOff` | Off | Kapalı |  |
| `revokeTitle` | Turn this off? | Bu izin kapatılsın mı? | Purpose shown as the dialog subtitle |
| `revokeBody` | We'll stop using this data. You can also delete the data we already have. | Bu veriyi kullanmayı bırakırız. İstersen elimizdeki veriyi de silebilirsin. |  |
| `revokeKeep` | Turn off, keep my data | Kapat, verilerim kalsın |  |
| `revokeDelete` | Turn off and delete my data | Kapat ve verilerimi sil |  |

### S-523

| Key | EN | TR | Note |
|---|---|---|---|
| `safetyEmpty` | You haven't blocked or reported anyone. | Kimseyi engellemedin ya da bildirmedin. |  |

### S-524

| Key | EN | TR | Note |
|---|---|---|---|
| `notifSettingsQuietHours` | Quiet hours | Sessiz saatler |  |
| `notifSettingsQuietFixed` | 21:00–09:00 on your account | Hesabında 21.00–09.00 | 16–17 accounts, stated as fact |

### S-525

| Key | EN | TR | Note |
|---|---|---|---|
| `localeLanguage` | Language | Dil |  |
| `localeRegion` | Region | Bölge |  |
| `localeRegionChange` | If you change your region, we may ask you to review your privacy choices again. | Bölgeni değiştirirsen gizlilik tercihlerini yeniden gözden geçirmeni isteyebiliriz. |  |

### S-526

| Key | EN | TR | Note |
|---|---|---|---|
| `helpPrivacyNotice` | Privacy notice | Gizlilik bildirimi |  |
| `helpTerms` | Terms | Kullanım koşulları |  |
| `helpContact` | Contact us | Bize ulaş |  |

### S-530

| Key | EN | TR | Note |
|---|---|---|---|
| `accountTitle` | Account | Hesap |  |
| `accountSignInMethods` | Sign-in methods | Giriş yöntemleri |  |
| `accountExport` | Download my data | Verilerimi indir |  |
| `accountSignOut` | Sign out | Çıkış yap |  |
| `accountDelete` | Delete account | Hesabı sil | Destructive text style |

### S-535

| Key | EN | TR | Note |
|---|---|---|---|
| `exportTitle` | Download your data | Verilerini indir |  |
| `exportBody` | We'll prepare a file (JSON) with your account, activity, food logs and settings. | Hesabın, aktivitelerin, beslenme kayıtların ve ayarlarınla bir dosya (JSON) hazırlarız. |  |
| `exportRequest` | Prepare my file | Dosyamı hazırla |  |
| `exportPending` | We're preparing your file. You can leave this screen. | Dosyanı hazırlıyoruz. Bu ekrandan çıkabilirsin. |  |
| `exportReady` | Your file is ready. The link works until {date}. | Dosyan hazır. Bağlantı {date} tarihine kadar geçerli. | File kept 7 days |
| `exportDownload` | Download | İndir |  |
| `exportExpired` | This link has expired. Prepare a new file. | Bu bağlantının süresi doldu. Yeni bir dosya hazırla. |  |

### S-531

| Key | EN | TR | Note |
|---|---|---|---|
| `deleteWhatTitle` | What happens when you delete your account | Hesabını silince ne olur? |  |
| `deleteWhatToday` | Today | Bugün |  |
| `deleteWhatTodayBody` | Your account is deactivated and you're signed out. Your crews no longer see you. | Hesabın devre dışı kalır ve oturumun kapanır. Ekiplerin artık seni görmez. |  |
| `deleteWhatWindow` | Until {date} | {date} tarihine kadar |  |
| `deleteWhatWindowBody` | Sign in to restore everything. | Her şeyi geri yüklemek için giriş yap. |  |
| `deleteWhatPurge` | On {date} | {date} tarihinde |  |
| `deleteWhatPurgeBody` | Your data is permanently deleted. Your rows in past challenges become anonymous. | Verilerin kalıcı olarak silinir. Geçmiş mücadelelerdeki satırların anonim hale gelir. |  |
| `deleteWhatHealthNote` | Apple Health and Health Connect data stays on your phone. Remove our access there too. | Apple Health ve Health Connect verileri telefonunda kalır. Oradan da erişimimizi kaldır. |  |
| `deleteWhatExportFirst` | Download my data first | Önce verilerimi indir |  |

### S-533

| Key | EN | TR | Note |
|---|---|---|---|
| `deleteReauthTitle` | Confirm it's you | Sen olduğunu doğrula |  |
| `deleteReauthBody` | Sign in again to continue. | Devam etmek için tekrar giriş yap. |  |

### S-534

| Key | EN | TR | Note |
|---|---|---|---|
| `deleteConfirmTitle` | Delete your account? | Hesabın silinsin mi? |  |
| `deleteConfirmBody` | You can restore it until {date}. After that, everything is deleted. | {date} tarihine kadar geri yükleyebilirsin. Sonrasında her şey silinir. |  |
| `deleteConfirmAction` | Delete account | Hesabı sil |  |

### S-536

| Key | EN | TR | Note |
|---|---|---|---|
| `deleteDone` | Your account will be deleted on {date}. Sign in before then to restore it. | Hesabın {date} tarihinde silinecek. Geri yüklemek için bu tarihten önce giriş yap. | No 'sad to see you go' |
| `signedOutTitle` | You're signed out | Oturumun kapandı |  |

### S-901

| Key | EN | TR | Note |
|---|---|---|---|
| `errorTitle` | Something went wrong on our side | Bizim tarafımızda bir sorun oluştu |  |
| `errorBody` | Your data is safe. Try again in a moment. | Verilerin güvende. Birazdan tekrar dene. |  |
| `errorGetHelp` | Get help | Yardım al |  |
| `errorCode` | Error code: {code} | Hata kodu: {code} |  |

### S-902

| Key | EN | TR | Note |
|---|---|---|---|
| `updateRequiredTitle` | Update needed | Güncelleme gerekiyor |  |
| `updateRequiredBody` | This version is no longer supported. Update to keep going. | Bu sürüm artık desteklenmiyor. Devam etmek için güncelle. |  |
| `updateRequiredAction` | Update | Güncelle |  |

### S-903

| Key | EN | TR | Note |
|---|---|---|---|
| `regionUnavailableTitle` | Not available in your region yet | Bölgende henüz kullanılamıyor |  |
| `regionUnavailableBody` | We're working on it. Nothing you entered has been saved. | Üzerinde çalışıyoruz. Girdiğin hiçbir bilgi kaydedilmedi. |  |


### Added after screen review round 1 (2026-11-26)

| Key | EN | TR | Note |
|---|---|---|---|
| `sourceSyncNow` | Sync now | Şimdi eşitle | When connected; replaces Engineering's healthReadNow |
| `arenaComingTitle` | Challenges are coming | Mücadeleler yakında | Phase 3 Arena placeholder; no timing promise |
| `arenaComingBody` | Crews and challenges arrive in a later update. The activity you log now already builds your par. | Ekipler ve mücadeleler bir sonraki güncellemeyle geliyor. Kaydettiğin aktiviteler şimdiden par hedefini oluşturuyor. | DD-036 |
| `regionTurkey` | Türkiye | Türkiye | Region list must match counsel/E per D-025 |
| `regionEurope` | Europe | Avrupa |  |
| `regionAmericas` | The Americas | Amerika kıtası |  |
| `regionArab` | Arab countries | Arap ülkeleri |  |
| `profileStatsXp` | XP | XP | Activity only (D-040) |

Not adopted: `healthReadNow` (use `sourceConnect` / `sourceSyncNow`). `devSignIn` and `legalTextPending` stay app-only, behind the DEV flag and the legal loader.

### Added for redesign v1.1 (2026-11-26)

Spec: [REDESIGN_V1_1.md](REDESIGN_V1_1.md) §7.

| Key | EN | TR | Note |
|---|---|---|---|
| `greetingMorning` | Good morning, {name} | Günaydın, {name} | 05:00–11:59 local |
| `greetingAfternoon` | Good afternoon, {name} | İyi günler, {name} | 12:00–17:59 local |
| `greetingEvening` | Good evening, {name} | İyi akşamlar, {name} | 18:00–04:59 local |
| `homeHeroTitle` | Your personal weekly par | Kişisel haftalık par hedefin | LvParHero |
| `homeHeroProgress` | {done} of {par} | {done} / {par} | Values pre-formatted with unit |
| `homeHeroDaysLeft` | {count, plural, =0{Last day of the week} =1{1 day left} other{{count} days left}} | {count, plural, =0{Haftanın son günü} other{{count} gün kaldı}} |  |
| `homeHeroOnPar` | You've reached your par this week. | Bu hafta par hedefine ulaştın. |  |
| `homeHeroCalibratingTitle` | Your par is on its way | Par hedefin hazırlanıyor | No amber line in this state |
| `homeHeroCalibratingBody` | {count, plural, =1{As your steps sync, your par will be set in about 1 day.} other{As your steps sync, your par will be set in about {count} days.}} | {count, plural, other{Adımların eşitlendikçe hedefin yaklaşık {count} gün içinde belirlenecek.}} |  |
| `weekActiveDays` | {count, plural, =0{No active days yet} =1{1 active day} other{{count} active days}} | {count, plural, =0{Henüz aktif gün yok} other{{count} aktif gün}} |  |
| `todaySteps` | Steps today | Bugünkü adım |  |
| `todayActiveMinutes` | Active minutes | Aktif dakika |  |
| `todayWorkouts` | Workouts | Antrenman |  |
| `homeSectionMonth` | This month | Bu ay |  |
| `xpThisMonth` | +{xp} XP | +{xp} XP | Activity only (D-040) |
| `activeDaysThisMonth` | {count, plural, =1{1 active day} other{{count} active days}} | {count, plural, other{{count} aktif gün}} |  |
| `chartThisWeek` | This week | Bu hafta |  |
| `chartToday` | Today | Bugün |  |
| `chartRest` | Rest | Dinlenme | Past zero day; no judgement |
| `chartParPerDay` | Par/day {value} | Günlük par {value} | Amber par line (has par) |
| `chartAvgPerDay` | 4-week avg {value} | 4 haftalık ort. {value} | Grey dashed line (no par yet); never amber |
| `mealEmpty` | Nothing here yet | Henüz bir şey yok |  |
| `profileMemberSince` | Member since {date} | Üyelik: {date} |  |
| `profileEdit` | Edit profile | Profili düzenle |  |
| `badgesEmpty` | Badges you earn will show up here. | Kazandığın rozetler burada görünecek. |  |
| `badgesSeeAll` | See all | Tümü |  |
| `settingsSectionAccount` | Account & privacy | Hesap ve gizlilik |  |
| `settingsSectionHelp` | Help | Yardım |  |

### D-062 (personal Home par)

| Key | EN | TR |
|---|---|---|
| `homeHeroInfo` | Based on your recent weeks and updated daily. Your longer history keeps one quiet month from lowering it too much. When you join a challenge, it sets its own par for that challenge, so the two can differ. | Son haftalarına dayanır ve her gün güncellenir. Uzun dönem geçmişin, tek bir sakin ayın onu fazla düşürmesini engeller. Bir mücadeleye katıldığında o mücadele kendi par hedefini belirler; bu yüzden ikisi farklı olabilir. |
| `homeHeroCalibratingBodyGeneric` | Keep your steps syncing and we'll set it. | Adımların kaydedilmeye devam etsin, hedefin belirlenecek. |
| `myParsUpdatesDaily` | Your personal par updates daily from your recent weeks. | Kişisel par hedefin son haftalarına göre her gün güncellenir. |

### Added after screen review round 2 (2026-11-26)

| Key | EN | TR | Note |
|---|---|---|---|
| `fuelConsentTitle` | Turn on food logging | Beslenme kaydını aç | Consent-off gate (P0-3). Neutral action, no volt |
| `fuelConsentBody` | Fuel needs your permission to store what you log. It stays private to you, and you can turn it off anytime in Settings. | Beslenme, kaydettiklerini saklamak için iznine ihtiyaç duyar. Bilgiler yalnızca sende kalır; izni istediğin zaman Ayarlar'dan kapatabilirsin. | Must not contradict the approved privacy text; counsel to confirm |
| `fuelConsentAction` | Review and turn on | İncele ve aç | Opens a sheet with the approved purpose text and the SENSITIVE_DATA_PROCESSING toggle |

### Added after screen review round 5 (2026-11-26)

| Key | EN | TR | Note |
|---|---|---|---|
| `welcomeParIllustration` | Par bar example: 70% of your par | Par çubuğu örneği: par hedefinin %70'i | Semantics label for the Welcome par illustration (R3-1). TR follows DD-036 |
| `homeHeroNotConnectedBody` | Connect Apple Health or log activity, and we'll set your par. | Apple Health'i bağla ya da aktivite kaydet; par hedefin belirlensin. | Hero body when steps_par_week is null AND no step source is connected (replaces the calibrating body) |

### Round 7 changes (2026-11-26)

| Key | EN | TR | Note |
|---|---|---|---|
| `unitMi` | {value} mi | {value} mil | New, from Engineering; approved |
| `parHowStep1` (changed) | We work out your par from your recent weeks of activity. … | Par hedefini son haftalarındaki aktivitenden hesaplarız. … | "last 4 weeks" → "recent weeks" (floor rule) |

**Total:** 368 strings (323 + 8 after review + 28 for v1.1). Validated on generation: every key exists in both files; placeholders match the declared types; ICU braces balance; every TR plural has an `other` form.

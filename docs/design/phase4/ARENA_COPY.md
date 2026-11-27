# Arena and Crews copy (Phase 4): EN · TR

- **Status:** `Proposed` · Phase 4 (D-067). AR stays a placeholder (native copywriter pending).
- **Source of truth:** [../phase3/l10n/app_en.arb](../phase3/l10n/app_en.arb) / [app_tr.arb](../phase3/l10n/app_tr.arb). This table was generated from them on 2026-11-27.
- **Rules:** MODE_NAMING (no "race"); TR "par hedefi" suffix rule (DD-036); no loss framing (CHALLENGE_RULES §13); minors never told their age; values arrive pre-formatted.
- **Reused keys** (already in the ARB files): `modeParChallenge`, `modeConsistencyChallenge`, `modeCrewGoal`, `inviteFrom`, `inviteJoin`, `challengeDaysLeft`, `homeHeroProgress`, `actionNotNow`, `actionCancel`, `lockedNotAvailable`.

| Key | Screen | EN | TR | Note |
|---|---|---|---|---|
| `arenaTabChallenges` | S-200 | Challenges | Mücadeleler |  |
| `arenaTabCrews` | S-200 | Crews | Ekipler |  |
| `arenaInvitations` | S-200 | Invitations | Davetler |  |
| `arenaActive` | S-200 | Active | Devam edenler |  |
| `arenaUpcoming` | S-200 | Upcoming | Yaklaşanlar |  |
| `arenaFinished` | S-200 | Finished | Bitenler |  |
| `arenaSeeAll` | S-200 | See all | Tümü |  |
| `arenaStartsOn` | S-200 | Starts {date} | Başlangıç: {date} |  |
| `arenaSetupNeeded` | S-200 | Finish setup | Kurulumu tamamla | R-JOIN-3 |
| `arenaRank` | S-200 | {rank}/{total} | {rank}/{total} | Your rank of rankable participants |
| `arenaEmptyNoCrewTitle` | S-200 | Start with a crew | Bir ekiple başla |  |
| `arenaEmptyNoCrewBody` | S-200 | Challenges happen inside crews. Create one or join with a code from a friend. | Mücadeleler ekiplerin içinde yapılır. Bir ekip oluştur ya da arkadaşından aldığın kodla katıl. |  |
| `arenaEmptyTitle` | S-200 | No challenges yet | Henüz mücadele yok |  |
| `arenaEmptyBody` | S-200 | Set one up for your crew. Everyone aims for their own par. | Ekibin için bir tane kur. Herkes kendi par hedefine odaklanır. |  |
| `arenaLimitUser` | S-200 | You can be in 3 challenges at a time. | Aynı anda en fazla 3 mücadelede olabilirsin. | R-CRE-4 |
| `arenaLimitCrew` | S-200 | This crew already has 3 challenges running or scheduled. | Bu ekipte zaten 3 devam eden ya da planlanmış mücadele var. | R-CRE-4 |
| `modeParDesc` | S-230 | Everyone aims for 100 % of their own par. | Herkes kendi par hedefinin %100'üne odaklanır. | MODE_NAMING descriptor |
| `modeConsistencyDesc` | S-230 | Hit your own number of active days each week. | Her hafta kendi aktif gün sayını yakala. |  |
| `modeCrewGoalDesc` | S-230 | One shared goal. Everyone pledges the same. | Tek bir ortak hedef. Herkes aynı katkıyı üstlenir. |  |
| `modeHowItWorks` | S-230 | How it works | Nasıl çalışır? |  |
| `createChallenge` | S-230 | New challenge | Yeni mücadele |  |
| `createModeTitle` | S-230 | What kind of challenge? | Nasıl bir mücadele? |  |
| `createLimitsNote` | S-230 | Up to 10 people. You can be in 3 challenges at a time. | En fazla 10 kişi. Aynı anda en fazla 3 mücadelede olabilirsin. |  |
| `createCrewTitle` | S-231 | Which crew? | Hangi ekip? |  |
| `createTemplate` | S-231 | What counts | Ne sayılır |  |
| `tplMoveYourWay` | S-231 | Move your way | Hareket et | pgr.move_your_way |
| `tplMinutesOnly` | S-231 | Active minutes only | Sadece aktif dakika | pgr.minutes_only |
| `tplActiveDays` | S-231 | Active days | Aktif günler | crew/cons active days |
| `tplMinutesTogether` | S-231 | Minutes together | Birlikte dakikalar | crew.minutes_together |
| `createPledge` | S-231 | Each person, per week | Kişi başı, haftalık | Crew Goal pledge |
| `createPledgeDays` | S-231 | {count, plural, =1{1 active day} other{{count} active days}} | {count, plural, other{{count} aktif gün}} |  |
| `createName` | S-231 | Name | Ad |  |
| `createNameHelp` | S-231 | 3–40 characters. Your crew sees it. | 3–40 karakter. Ekibin görür. |  |
| `createNameError` | S-231 | Use 3–40 characters, without links. | 3–40 karakter kullan, bağlantı ekleme. |  |
| `createNameModeration` | S-231 | Please choose a different name. | Lütfen başka bir ad seç. | Moderation reject; neutral |
| `createScheduleTitle` | S-232 | When? | Ne zaman? |  |
| `createDuration` | S-232 | Length | Süre |  |
| `createDays` | S-232 | {count, plural, other{{count} days}} | {count} gün |  |
| `createStart` | S-232 | Starts | Başlangıç |  |
| `createStartHelp` | S-232 | Earliest tomorrow, at most 30 days ahead. | En erken yarın, en geç 30 gün sonra. |  |
| `createLateJoin` | S-232 | Allow late joining | Geç katılıma izin ver |  |
| `createLateJoinHelp` | S-232 | People can join until the end of day {day}. | {day}. günün sonuna kadar katılabilirler. | R-LATE-1 cutoff |
| `createReviewTitle` | S-234 | Check and publish | Kontrol et ve yayınla |  |
| `createInviteNote` | S-234 | Everyone in the crew gets an invitation. | Ekipteki herkes davet edilir. |  |
| `createPublish` | S-234 | Publish challenge | Mücadeleyi yayınla |  |
| `createPublished` | S-234 | Challenge published. Your crew has been invited. | Mücadele yayınlandı. Ekibin davet edildi. |  |
| `createGoToChallenge` | S-234 | Go to challenge | Mücadeleye git |  |
| `createBlockedMinor` | S-230 | You can't create a challenge in this crew. | Bu ekipte mücadele oluşturamazsın. | R-MIN-7; never mention age |
| `joinLateBanner` | S-210 | You're joining late: counting starts tomorrow. | Geç katılıyorsun: sayım yarından başlar. | R-LATE-2 |
| `joinTzTitle` | S-240 | Your time zone | Saat dilimin |  |
| `joinTzHelp` | S-240 | It stays fixed for this challenge. | Bu mücadele boyunca sabit kalır. |  |
| `joinUnitTitle` | S-241 | What will you count? | Neyi sayacaksın? |  |
| `joinUnitHelp` | S-241 | Pick what fits how you move. Your par is set in this unit. | Nasıl hareket ettiğine uyanı seç. Par hedefin bu birimle belirlenir. |  |
| `joinParTitle` | S-242 | Your par | Par hedefin |  |
| `joinParValue` | S-242 | {value} a week | Haftada {value} | value pre-formatted with unit |
| `joinParLocked` | S-242 | It locks when the challenge starts for you. | Mücadele senin için başlayınca sabitlenir. |  |
| `joinComeback` | S-242 | I'm coming back after a break | Aradan sonra dönüyorum | No reason asked |
| `joinComebackHelp` | S-242 | Your par then uses only your most recent weeks. | Par hedefin o zaman yalnızca en son haftalarını kullanır. |  |
| `joinComebackUsed` | S-242 | Available again from {date}. | {date} tarihinden itibaren yeniden kullanılabilir. | Once per 90 days |
| `joinStarterTitle` | S-242 | Pick a starter par | Bir başlangıç hedefi seç | No history yet |
| `joinStarterLight` | S-242 | Easy | Hafif |  |
| `joinStarterMedium` | S-242 | Moderate | Orta |  |
| `joinStarterStrong` | S-242 | Strong | Yoğun |  |
| `joinDaysParHelp` | S-242 | We set this from your recent weeks. Rest is part of the plan. | Bunu son haftalarından belirliyoruz. Dinlenme de planın parçası. |  |
| `joinPlanTitle` | S-243 | Active days per week | Haftada kaç aktif gün? |  |
| `joinPlanHelp` | S-243 | Pick what fits your normal week. | Normal haftana uyanı seç. | Must not suggest gaming the cap |
| `joinSharingTitle` | S-245 | What your crew sees | Ekibin neyi görür |  |
| `joinCrewSees` | S-245 | Your crew sees | Ekibin görür |  |
| `joinCrewSeesList` | S-245 | Progress %, rank, par and unit, number of pause days, markers | İlerleme yüzdesi, sıralama, par hedefi ve birim, mola günü sayısı, işaretler |  |
| `joinOnlyYou` | S-245 | Only you see | Yalnızca sen görürsün |  |
| `joinOnlyYouList` | S-245 | What counted each day, pause reasons | Her gün nelerin sayıldığı, mola nedenleri |  |
| `joinShareActivities` | S-245 | Show my activity list | Aktivite listemi göster | Default off; locked for minors |
| `joinShareContribution` | S-245 | Show my contribution | Katkımı göster | Crew Goal; default off; locked for minors |
| `joinConfirm` | S-245 | Accept rules and join | Kuralları kabul et ve katıl |  |
| `rulesVersion` | S-245 | Rules {version} | Kurallar {version} |  |
| `challengeTodayCap` | S-220 | Today counts up to {value} | Bugün {value} kadarı sayılır | value pre-formatted with unit |
| `boardHowScored` | S-220 | How is this scored? | Nasıl hesaplanıyor? | R-VER-4 |
| `boardTitle` | S-221 | Board | Sıralama |  |
| `boardYou` | S-221 | You | Sen |  |
| `boardShared` | S-221 | Shared | Ortak | Tie chip (R-PGR-5) |
| `boardOnPar` | S-221 | On par | Par hedefinde |  |
| `boardNotRanked` | S-221 | No activity yet | Henüz aktivite yok | R-PGR-7 |
| `markerStarter` | S-221 | Starter par | Başlangıç hedefi |  |
| `markerComeback` | S-221 | Comeback par | Dönüş hedefi |  |
| `markerLateJoin` | S-221 | Joined day {day} | {day}. gün katıldı |  |
| `markerPaused` | S-221 | {count, plural, =1{1 pause day} other{{count} pause days}} | {count, plural, other{{count} gün mola}} | Count only, never reason |
| `markerDisputed` | S-221 | Under review | İncelemede |  |
| `markerSteppedBack` | S-221 | Stepped back | Ara verdi | Neutral (R-HW-2) |
| `markerStarterHelp` | S-222 | Started with a starter par because there wasn't enough history yet. | Yeterli geçmiş olmadığı için başlangıç hedefiyle başladı. |  |
| `markerComebackHelp` | S-222 | Chose a comeback par after a break. | Aradan sonra dönüş hedefini seçti. |  |
| `markerLateJoinHelp` | S-222 | Joined later, so their goal fits a shorter window. | Daha sonra katıldı; hedefi daha kısa süreye göre ayarlandı. |  |
| `markerPausedHelp` | S-222 | Paused some days. Their goal shrank to match. | Bazı günler mola verdi; hedefi buna göre küçüldü. |  |
| `markerDisputedHelp` | S-222 | An activity is being checked. | Bir aktivite inceleniyor. |  |
| `breakdownTitle` | S-222 | How this is calculated | Nasıl hesaplanıyor? |  |
| `breakdownPar` | S-222 | Par per week | Haftalık par hedefi |  |
| `breakdownTarget` | S-222 | Goal for this challenge | Bu mücadeledeki hedef |  |
| `breakdownCounted` | S-222 | Counted so far | Şimdiye kadar sayılan |  |
| `breakdownDailyCap` | S-222 | Counts up to per day | Günde en fazla sayılan |  |
| `crewGoalProgress` | S-220 | {done} of {goal} | {done} / {goal} | values pre-formatted with unit |
| `crewGoalPledge` | S-220 | Each person {value} a week | Kişi başı haftada {value} |  |
| `crewGoalReached` | S-220 | Goal reached on day {day} | Hedefe {day}. günde ulaşıldı |  |
| `crewGoalReopened` | S-220 | A new member joined, so the goal grew a little. | Yeni biri katıldı; hedef biraz büyüdü. | No blame (E-CREW-4) |
| `crewGoalYours` | S-220 | Your contribution: {mine} · your share {share} | Senin katkın: {mine} · payın {share} | Visible to you only |
| `crewGoalCapNote` | S-220 | Each person counts up to 1.5× their share. | Herkesin payının 1,5 katına kadarı sayılır. | Shown to you only when capped |
| `memberParticipating` | S-220 | Taking part | Katılıyor |  |
| `memberPaused` | S-220 | {count, plural, =1{1 pause day} other{{count} pause days}} | {count, plural, other{{count} gün mola}} |  |
| `memberSteppedBack` | S-220 | Stepped back | Ara verdi |  |
| `memberLeft` | S-220 | Left | Ayrıldı |  |
| `crewGoalReachedShort` | S-225 | Crew goal reached | Ekip hedefine ulaşıldı |  |
| `crewGoalNotReached` | S-225 | Not reached · {percent} of the goal | Ulaşılamadı · hedefin {percent} kadarı | Neutral |
| `pauseTitle` | S-224 | Pause days | Mola günleri |  |
| `pauseLeft` | S-224 | {count, plural, =0{No pause days left} =1{1 pause day left} other{{count} pause days left}} | {count, plural, =0{Mola günü hakkın kalmadı} other{{count} mola günü hakkın var}} |  |
| `pauseHelp` | S-224 | Your goal shrinks to match. We don't ask why. | Hedefin buna göre küçülür. Nedenini sormuyoruz. |  |
| `pauseConfirm` | S-224 | Pause these days | Bu günlerde mola ver |  |
| `leaveTitle` | S-226 | Leave this challenge? | Bu mücadeleden ayrılmak istiyor musun? |  |
| `leaveBody` | S-226 | You can't rejoin this one. Anything you added to a crew goal stays. | Bu mücadeleye yeniden katılamazsın. Ekip hedefine kattıkların kalır. |  |
| `leaveConfirm` | S-226 | Leave | Ayrıl |  |
| `stepBackOption` | S-226 | Step back for health reasons | Sağlık nedeniyle ara ver |  |
| `stepBackBody` | S-226 | You'll be shown as "stepped back". If something feels wrong, it's worth talking to a professional. | "Ara verdi" olarak görünürsün. Bir şeyler yolunda gitmiyorsa bir uzmanla konuşmak iyi olabilir. | R-HW-3; no medical claims |
| `resultOnPar` | S-225 | You reached your par | Par hedefine ulaştın |  |
| `resultPercent` | S-225 | You reached {percent} of your par | Par hedefinin {percent} kadarına ulaştın |  |
| `resultCoWinners` | S-225 | {count, plural, =1{1 person reached their par and takes the top spot.} other{{count} people reached their par and share the top spot.}} | {count, plural, other{{count} kişi par hedefine ulaştı ve zirveyi paylaşıyor.}} |  |
| `resultNoResult` | S-225 | No ranking this time. | Bu mücadelede sıralama oluşmadı. |  |
| `crewCreate` | S-252 | Create a crew | Ekip oluştur |  |
| `crewJoinWithCode` | S-254 | Join with a code | Kodla katıl |  |
| `crewMembers` | S-250 | {count}/10 members | {count}/10 üye |  |
| `crewFounder` | S-251 | Founder | Kurucu |  |
| `crewInvite` | S-253 | Invite | Davet et |  |
| `crewInviteTitle` | S-253 | Invite to {crew} | {crew} ekibine davet et |  |
| `crewInviteExpires` | S-253 | Valid until {date} | {date} tarihine kadar geçerli |  |
| `crewShareLink` | S-253 | Share invite link | Davet bağlantısını paylaş |  |
| `crewShareMessage` | S-253 | Join my crew {crew}: {link} | {crew} ekibime katıl: {link} | System share text |
| `crewCopyCode` | S-253 | Copy code | Kodu kopyala |  |
| `crewCodeCopied` | S-253 | Code copied | Kod kopyalandı |  |
| `crewInviteNote` | S-253 | Only people you invite can join. | Yalnızca davet ettiğin kişiler katılabilir. |  |
| `crewFull` | S-253 | This crew is full (10 members). | Bu ekip dolu (10 üye). |  |
| `crewJoinTitle` | S-254 | Enter invite code | Davet kodunu gir |  |
| `crewJoinConfirm` | S-254 | Join crew | Ekibe katıl |  |
| `crewCodeInvalid` | S-254 | This code doesn't work. Check it and try again. | Bu kod çalışmıyor. Kontrol edip tekrar dene. |  |
| `crewCodeExpired` | S-254 | This invite has expired. Ask for a new one. | Bu davetin süresi dolmuş. Yeni bir davet iste. |  |
| `crewNameLabel` | S-252 | Crew name | Ekip adı |  |
| `crewColorLabel` | S-252 | Crest colour | Arma rengi |  |
| `crewFeed` | S-251 | Crew activity | Ekipte neler oldu |  |
| `feedJoined` | S-251 | {name} joined the crew | {name} ekibe katıldı |  |
| `feedChallengeStarted` | S-251 | {name} started | {name} başladı | Challenge name |
| `feedChallengeEnded` | S-251 | {name} ended | {name} bitti |  |
| `feedReachedPar` | S-251 | {name} reached their par | {name} par hedefine ulaştı |  |
| `feedCrewGoalReached` | S-251 | The crew reached its goal | Ekip hedefine ulaştı |  |
| `crewLeave` | S-251 | Leave crew | Ekipten ayrıl |  |
| `crewLeaveBody` | S-251 | You'll also leave this crew's ongoing challenges. | Bu ekipteki devam eden mücadelelerden de ayrılırsın. |  |
| `crewEmptyTitle` | S-251 | It's just you so far | Şimdilik yalnızca sen varsın |  |
| `reactionsLabel` | S-221 | React | Tepki ver | Fixed set CHEER/FIRE/CLAP/STRONG; no free text |
| `reportAction` | S-260 | Report | Bildir |  |
| `blockAction` | S-260 | Block | Engelle |  |
| `removeAction` | S-260 | Remove from crew | Ekipten çıkar | Admin only |
| `removeNotDuringChallenge` | S-260 | You can't remove someone while a challenge is running. | Mücadele sürerken kimseyi çıkaramazsın. | R-REM-2 |
| `reportTitle` | S-261 | What's wrong? | Sorun ne? |  |
| `reportReasonHarassment` | S-261 | Harassment or bullying | Taciz ya da zorbalık |  |
| `reportReasonSpam` | S-261 | Spam | Spam |  |
| `reportReasonInappropriate` | S-261 | Inappropriate name or image | Uygunsuz ad ya da görsel |  |
| `reportReasonCheating` | S-261 | Suspected cheating | Hile şüphesi |  |
| `reportReasonOther` | S-261 | Something else | Başka bir şey |  |
| `reportNoteHelp` | S-261 | Optional. Only our review team sees this. | İsteğe bağlı. Yalnızca inceleme ekibimiz görür. |  |
| `reportAnonymous` | S-261 | They won't see who reported them. | Kimin bildirdiğini görmez. |  |
| `reportSend` | S-261 | Send report | Bildirimi gönder |  |
| `reportSentTitle` | S-263 | Thanks for letting us know | Bildirdiğin için teşekkürler |  |
| `reportSentBody` | S-263 | We'll review it. You can see your reports in Settings → Safety. | İnceleyeceğiz. Bildirimlerini Ayarlar → Güvenlik'te görebilirsin. |  |
| `blockTitle` | S-262 | Block {name}? | {name} engellensin mi? |  |
| `blockBody` | S-262 | You won't see each other's activity or board rows. They won't be told. | Birbirinizin aktivitelerini ve sıralama satırlarını görmezsiniz. Kendisine haber verilmez. |  |
| `blockConfirm` | S-262 | Block | Engelle |  |
| `blockAlsoLeave` | S-262 | Also leave this crew | Bu ekipten de ayrıl |  |
| `disputeFlag` | S-221 | Question this activity | Bu aktiviteyi sorgula | ANTI_CHEAT |
| `rulesTitle` | S-223 | How {mode} works | {mode} nasıl işler? | mode = localized mode name |
| `rulesPinned` | S-223 | These rules are fixed for this challenge. | Bu kurallar bu mücadele için sabittir. |  |
| `rulesPar1` | S-223 | Pick what you'll count. Your par for this challenge comes from your own recent activity. | Neyi sayacağını seç. Bu mücadeledeki par hedefin kendi son aktivitenden gelir. |  |
| `rulesPar2` | S-223 | Your goal locks when the challenge starts for you. | Hedefin mücadele senin için başlayınca sabitlenir. |  |
| `rulesPar3` | S-223 | Everyone is ranked by how much of their own goal they've completed. 100 % is the top; going over doesn't move you up. | Herkes kendi hedefinin ne kadarını tamamladığına göre sıralanır. %100 zirvedir; fazlası seni yukarı taşımaz. |  |
| `rulesPar4` | S-223 | Each day counts only up to a limit, so spreading activity out works better than one huge day. | Her gün yalnızca bir sınıra kadar sayılır; aktiviteyi yaymak tek bir dev günden daha iyi işler. |  |
| `rulesPar5` | S-223 | Feeling unwell or injured? Pause days. Your goal shrinks to match. | Kendini iyi hissetmiyor musun ya da sakatlandın mı? Mola ver; hedefin buna göre küçülür. |  |
| `rulesPar6` | S-223 | Everyone who reaches 100 % shares first place. | %100'e ulaşan herkes birinciliği paylaşır. |  |
| `rulesCons1` | S-223 | Pick what you'll count. We set what an active day means for you, and how many you aim for each week, from your recent weeks. | Neyi sayacağını seç. Senin için aktif günün ne demek olduğunu ve haftada kaç tane hedeflediğini son haftalarından belirleriz. |  |
| `rulesCons2` | S-223 | Your weekly number is never more than 6. Rest is part of the plan. | Haftalık sayın hiçbir zaman 6'dan fazla değildir. Dinlenme de planın parçası. |  |
| `rulesCons3` | S-223 | Each week you hit your number, you're on target. Extra days are good for you but don't add points. | Sayına ulaştığın her hafta hedeftesin. Fazla günler sana iyi gelir ama puan eklemez. |  |
| `rulesCons4` | S-223 | Pausing removes days from your week, and your weekly number shrinks to match. | Mola günleri haftandan düşülür ve haftalık sayın buna göre küçülür. |  |
| `rulesCons5` | S-223 | Your score is the share of your required active days that you hit. | Puanın, gereken aktif günlerinden ne kadarını yakaladığındır. |  |
| `rulesCrew1` | S-223 | The crew shares one goal. Everyone pledges the same number of active days or minutes per week. | Ekip tek bir hedefi paylaşır. Herkes haftada aynı sayıda aktif gün ya da dakika üstlenir. |  |
| `rulesCrew2` | S-223 | Each person counts up to 1.5× their share, so reaching the goal takes the whole crew and nobody has to overdo it. | Herkesin payının 1,5 katına kadarı sayılır; hedefe tüm ekip birlikte ulaşır ve kimsenin abartmasına gerek kalmaz. |  |
| `rulesCrew3` | S-223 | If someone pauses or leaves, the goal shrinks to match. Nobody is penalised for taking care of themselves. | Biri mola verir ya da ayrılırsa hedef buna göre küçülür. Kendine iyi bakan kimse cezalandırılmaz. |  |
| `rulesCrew4` | S-223 | Your individual contribution is private unless you choose to share it. | Kendi katkın, paylaşmayı seçmedikçe yalnızca sende kalır. |  |

**189 new keys; the ARB files now hold 557.**

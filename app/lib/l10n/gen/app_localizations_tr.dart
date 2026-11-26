// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get actionContinue => 'Devam et';

  @override
  String get actionCancel => 'Vazgeç';

  @override
  String get actionBack => 'Geri';

  @override
  String get actionNotNow => 'Şimdi değil';

  @override
  String get actionSave => 'Kaydet';

  @override
  String get actionDelete => 'Sil';

  @override
  String get actionEdit => 'Düzenle';

  @override
  String get actionDone => 'Bitti';

  @override
  String get actionRetry => 'Tekrar dene';

  @override
  String get actionUndo => 'Geri al';

  @override
  String get actionClose => 'Kapat';

  @override
  String get actionLearnMore => 'Daha fazla bilgi';

  @override
  String get actionQuickLog => 'Kaydet';

  @override
  String stepOf(int step, int total) {
    return 'Adım $step/$total';
  }

  @override
  String get lockedNotAvailable => 'Hesabında kullanılamıyor';

  @override
  String get loading => 'Yükleniyor';

  @override
  String get syncWaiting => 'Eşitlenmeyi bekliyor';

  @override
  String get offlineBanner => 'Çevrimdışısın. Değişiklikler sonra eşitlenecek.';

  @override
  String lastUpdated(String time) {
    return 'Son güncelleme: $time';
  }

  @override
  String get tabHome => 'Ana sayfa';

  @override
  String get tabArena => 'Arena';

  @override
  String get tabTrack => 'Takip';

  @override
  String get tabFuel => 'Beslenme';

  @override
  String get tabProfile => 'Profil';

  @override
  String percentOfPar(String percent) {
    return 'Par hedefinin $percent kadarı';
  }

  @override
  String get parLabel => 'Par';

  @override
  String get welcomeTitle => 'Herkes kendi par hedefine odaklanır.';

  @override
  String get welcomeCard1Title => 'Her spor sayılır';

  @override
  String get welcomeCard1Body =>
      'Yürü, koş, ağırlık çalış ya da yüz. Par hedefin kendi son aktivitenden hesaplanır.';

  @override
  String get welcomeCard2Title => 'Arkadaşlarınla adil';

  @override
  String get welcomeCard2Body =>
      'Kendi par hedefinin %100\'üne ulaş, zirveyi paylaş.';

  @override
  String get welcomeCard3Title => 'Beslenme sana özel';

  @override
  String get welcomeCard3Body =>
      'Ne yediğini yalnızca sen görürsün. Hiçbir mücadelenin parçası olmaz.';

  @override
  String get welcomeStart => 'Başla';

  @override
  String get welcomeSignIn => 'Zaten hesabım var';

  @override
  String get signInTitle => 'Devam etmek için giriş yap';

  @override
  String get signInApple => 'Apple ile devam et';

  @override
  String get signInGoogle => 'Google ile devam et';

  @override
  String get signInLegal =>
      'Devam ederek Kullanım Koşulları\'nı kabul etmiş olursun. Verilerini nasıl kullandığımızı Gizlilik Bildirimi\'nde okuyabilirsin.';

  @override
  String get signInFailed => 'Giriş yapılamadı. Lütfen tekrar dene.';

  @override
  String get signInLinkRequired =>
      'Bu e-postayla açılmış bir hesap zaten var. Önce daha önce kullandığın yöntemle giriş yap, sonra bu yöntemi Ayarlar\'dan bağla.';

  @override
  String get restoreTitle => 'Hesabını geri yüklemek ister misin?';

  @override
  String restoreBody(String date) {
    return 'Hesabın $date tarihinde silinecek. Geri yüklersen her şey korunur.';
  }

  @override
  String get restoreConfirm => 'Hesabı geri yükle';

  @override
  String get restoreContinueDeletion => 'Silmeye devam et';

  @override
  String get regionTitle => 'Nerede yaşıyorsun?';

  @override
  String get regionBody =>
      'Verilerine hangi gizlilik kurallarının uygulanacağını bu seçim belirler.';

  @override
  String get ageGateTitle => 'Ne zaman doğdun?';

  @override
  String get ageGateBody =>
      'Yaşına uygun kuralları uygulayabilmek için soruyoruz. Yalnızca ay ve yılı saklarız.';

  @override
  String get ageGateMonth => 'Ay';

  @override
  String get ageGateYear => 'Yıl';

  @override
  String get ageGateChooseBoth => 'Ay ve yılı seç';

  @override
  String get under16Title => 'Henüz hesap oluşturamazsın';

  @override
  String get under16Body =>
      'Bu uygulama 16 yaş ve üzeri içindir. Girdiğin hiçbir bilgi kaydedilmedi.';

  @override
  String get guardianTitle =>
      'Önce bir ebeveynin ya da vasinin onayı gerekiyor';

  @override
  String get consentTitle => 'Gizlilik tercihlerin';

  @override
  String get consentIntro =>
      'Her seçenek sen açana kadar kapalı kalır. İstediğini daha sonra Ayarlar\'dan değiştirebilirsin.';

  @override
  String get consentReadFull => 'Gizlilik bildiriminin tamamını oku';

  @override
  String get consentPurposeSensitive => 'Beslenme kaydı';

  @override
  String get consentPurposeHealthSteps =>
      'Apple Health veya Health Connect\'ten adımlar';

  @override
  String get consentPurposeHealthWorkouts => 'Antrenmanlar ve aktif süre';

  @override
  String get consentPurposeHealthDistance => 'Mesafe';

  @override
  String get consentPurposeAnalytics =>
      'Kullanım verileriyle uygulamanın gelişmesine yardım et';

  @override
  String get consentFooter =>
      'Bunların hiçbirini açmadan da uygulamayı kullanabilirsin.';

  @override
  String get aboutTitle => 'Seni tanıyalım';

  @override
  String get aboutName => 'Görünen ad';

  @override
  String get aboutNameHelp => 'Ekibin bu adı görür.';

  @override
  String get aboutUnits => 'Birimler';

  @override
  String get aboutUnitsMetric => 'Metrik (km, kg)';

  @override
  String get aboutUnitsImperial => 'Emperyal (mil, lb)';

  @override
  String get aboutDigits => 'Rakamlar';

  @override
  String get aboutDigitsWestern => '0 1 2 3';

  @override
  String get aboutDigitsEastern => '٠ ١ ٢ ٣';

  @override
  String get activitiesTitle => 'Genelde ne yaparsın?';

  @override
  String get activitiesBody =>
      'İstediklerini seç. Bu yalnızca kısayollarını ayarlar.';

  @override
  String get sportWalking => 'Yürüyüş';

  @override
  String get sportRunning => 'Koşu';

  @override
  String get sportCycling => 'Bisiklet';

  @override
  String get sportSwimming => 'Yüzme';

  @override
  String get sportStrength => 'Kuvvet';

  @override
  String get sportPilatesYoga => 'Pilates ve yoga';

  @override
  String get sportTeam => 'Takım sporları';

  @override
  String get sportOther => 'Diğer';

  @override
  String get parIntroTitle => 'Herkes kendi par hedefine odaklanır.';

  @override
  String get parIntroBody =>
      'Par hedefin kendi son aktivitenden hesaplanır. Böylece yürüyen, ağırlık çalışan ve koşan biri aynı mücadeleyi paylaşabilir.';

  @override
  String get parIntroHow => 'Nasıl çalışır?';

  @override
  String get parHowTitle => 'Par nasıl çalışır?';

  @override
  String get parHowStep1 =>
      'Par hedefini son haftalarındaki aktivitenden hesaplarız. Yeni misin? Bir başlangıç hedefi seç; seviyeni zamanla öğreniriz.';

  @override
  String get parHowStep2 =>
      'Mücadelenin kurallarına uyan antrenmanlar günlük bir sınıra kadar sayılır. Böylece tek bir dev gün mücadeleyi belirleyemez.';

  @override
  String get parHowStep3 =>
      'Zirveyi paylaşmak için par hedefinin %100\'üne ulaş. Sıralama, sporu ne olursa olsun herkesin kendi hedefine ne kadar yaklaştığına bakar.';

  @override
  String get parHowWhyNotLow =>
      'Neden düşük bir hedef seçemiyorum? Par hedefin gerçekten yaptıklarından gelir. Mücadele başlarken sabitlenir, yalnızca mücadeleler arasında güncellenir.';

  @override
  String get healthPrimerTitle => 'Antrenmanların otomatik sayılsın';

  @override
  String get healthPrimerReads => 'Okuduklarımız';

  @override
  String get healthPrimerReadSteps => 'Adımlar';

  @override
  String get healthPrimerReadWorkouts => 'Antrenmanlar';

  @override
  String get healthPrimerReadActiveTime => 'Aktif süre';

  @override
  String get healthPrimerReadDistance => 'Mesafe';

  @override
  String get healthPrimerNever => 'Asla yapmadıklarımız';

  @override
  String get healthPrimerNeverAds => 'Reklam için kullanmak';

  @override
  String get healthPrimerNeverSell => 'Satmak';

  @override
  String get healthPrimerNeverShare => 'Sen seçmedikçe ekibine göstermek';

  @override
  String get healthPrimerNeverWrite => 'Sağlık verilerine bir şey yazmak';

  @override
  String get primerChangeLater =>
      'Bunu istediğin zaman Ayarlar\'dan değiştirebilirsin.';

  @override
  String get healthResultIosTitle => 'Kurulum tamam';

  @override
  String get healthResultIosBody =>
      'Apple Health\'teki yeni aktiviteler Takip\'te görünecek. Bir şey görünmezse Sağlık → Paylaşım → Uygulamalar\'ı kontrol et.';

  @override
  String get healthResultAndroidTitle => 'Paylaştıkların';

  @override
  String get healthResultAndroidGranted => 'Paylaşıldı';

  @override
  String get healthResultAndroidNotGranted => 'Paylaşılmadı';

  @override
  String get healthNoDataTitle => 'Henüz aktivite bulunamadı';

  @override
  String get healthNoDataBody =>
      'Bu birkaç dakika sürebilir. Aktiviteni kendin de kaydedebilirsin.';

  @override
  String get healthNoDataManual => 'Elle kaydet';

  @override
  String get hcUnavailableTitle => 'Health Connect gerekiyor';

  @override
  String get hcUnavailableBody =>
      'Aktiviteyi içe aktarmak için Health Connect\'i yükle ya da güncelle. İstersen kendin de kaydedebilirsin.';

  @override
  String get hcUnavailableInstall => 'Play Store\'u aç';

  @override
  String get hcRationaleTitle =>
      'Health Connect verilerini nasıl kullanıyoruz?';

  @override
  String get cameraPrimerTitle => 'Yiyecek barkodlarını tara';

  @override
  String get cameraPrimerBody =>
      'Kamerayı yalnızca barkod okumak için kullanırız. Hiçbir fotoğraf kaydedilmez.';

  @override
  String get notifPrimerTitle =>
      'Mücadele başladığında ya da bittiğinde haberin olsun';

  @override
  String get notifPrimerBody => 'Hangi bildirimleri alacağını sen seçersin.';

  @override
  String get notifPrimerQuietHours =>
      '21.00 ile 09.00 arasında mücadele bildirimi gönderilmez.';

  @override
  String get homeTitle => 'Ana sayfa';

  @override
  String get homeSectionChallenges => 'Mücadeleler';

  @override
  String get homeSectionWeek => 'Bu hafta';

  @override
  String get homeSectionFuel => 'Beslenme';

  @override
  String get homeEmptyTitle => 'Haftan burada başlıyor';

  @override
  String get homeEmptyBody =>
      'Bir aktivite kaydet ya da Apple Health veya Health Connect\'i bağla.';

  @override
  String get homeEmptyAction => 'İlk aktiviteni kaydet';

  @override
  String challengeDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gün kaldı',
      zero: 'Son gün',
    );
    return '$_temp0';
  }

  @override
  String inviteFrom(String name) {
    return '$name seni davet etti';
  }

  @override
  String get inviteJoin => 'Katıl';

  @override
  String get modeParChallenge => 'Par Mücadelesi';

  @override
  String get modeConsistencyChallenge => 'Süreklilik Mücadelesi';

  @override
  String get modeCrewGoal => 'Ekip Hedefi';

  @override
  String get notificationsTitle => 'Bildirimler';

  @override
  String get notificationsEmptyTitle => 'Yeni bir şey yok';

  @override
  String get notificationsEmptyBody =>
      'Davetler ve mücadele sonuçları burada görünecek.';

  @override
  String get quickLogTitle => 'Ne kaydetmek istersin?';

  @override
  String get quickLogActivity => 'Aktivite';

  @override
  String get quickLogFood => 'Yiyecek';

  @override
  String get trackTitle => 'Takip';

  @override
  String get trackSectionRecent => 'Son aktiviteler';

  @override
  String get trackSectionSources => 'Kaynaklar';

  @override
  String get trackSectionPars => 'Par hedeflerim';

  @override
  String get trackEmptyTitle => 'Henüz aktivite yok';

  @override
  String get trackEmptyBody =>
      'Haftanı görmek için bir antrenman kaydet ya da bir kaynak bağla.';

  @override
  String weekTotal(String value) {
    return 'Toplam: $value';
  }

  @override
  String unitSteps(int count) {
    return '$count adım';
  }

  @override
  String unitSessions(int count) {
    return '$count seans';
  }

  @override
  String unitMinutes(int count) {
    return '$count dk';
  }

  @override
  String unitKm(String value) {
    return '$value km';
  }

  @override
  String unitKcal(String value) {
    return '$value kcal';
  }

  @override
  String get logTitle => 'Aktivite kaydet';

  @override
  String get logFamily => 'Tür';

  @override
  String get logDuration => 'Süre';

  @override
  String get logDistance => 'Mesafe';

  @override
  String get logSessions => 'Seans';

  @override
  String get logDate => 'Tarih';

  @override
  String logBackdateHint(int hours) {
    return 'Son $hours saate ait aktiviteleri ekleyebilirsin.';
  }

  @override
  String get logSave => 'Aktiviteyi kaydet';

  @override
  String get logSaved => 'Aktivite kaydedildi';

  @override
  String get logSavedOffline => 'Kaydedildi. Çevrimiçi olunca eşitlenecek.';

  @override
  String get logErrorDuration => 'Bir süre gir';

  @override
  String get sourceAppleHealth => 'Apple Health';

  @override
  String get sourceHealthConnect => 'Health Connect';

  @override
  String get sourceManual => 'Senin eklediğin';

  @override
  String activityCountedIn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mücadelede sayılıyor',
      zero: 'Hiçbir mücadelede sayılmıyor',
    );
    return '$_temp0';
  }

  @override
  String get activityMerged =>
      'İki kez sayılmasın diye eşleşen bir Sağlık antrenmanıyla birleştirildi.';

  @override
  String get deleteActivityTitle => 'Bu aktivite silinsin mi?';

  @override
  String deleteActivityBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Geçmişinden ve $count mücadeleden kaldırılacak.',
      zero: 'Geçmişinden kaldırılacak.',
    );
    return '$_temp0';
  }

  @override
  String get historyTitle => 'Geçmiş';

  @override
  String get historyList => 'Liste';

  @override
  String get historyCalendar => 'Takvim';

  @override
  String get historyEmptyTitle => 'Henüz kayıt yok';

  @override
  String get sourcesTitle => 'Kaynaklar';

  @override
  String sourceConnected(String time) {
    return 'Bağlı · son eşitleme $time';
  }

  @override
  String get sourceNotConnected => 'Bağlı değil';

  @override
  String sourcePartial(String types) {
    return 'Kısmen bağlı: $types';
  }

  @override
  String get sourceConnect => 'Bağla';

  @override
  String sourceSyncError(String source) {
    return '$source ile eşitleme yapılamadı.';
  }

  @override
  String disconnectTitle(String source) {
    return '$source bağlantısı kesilsin mi?';
  }

  @override
  String get disconnectKeep => 'İçe aktarılan aktiviteler kalsın';

  @override
  String disconnectDelete(String source) {
    return '$source kaynağından aktarılan aktiviteleri sil';
  }

  @override
  String get disconnectConfirm => 'Bağlantıyı kes';

  @override
  String get disconnectHowToRemoveIos =>
      'Erişimi tamamen kaldırmak için Sağlık → Paylaşım → Uygulamalar\'dan da kapat.';

  @override
  String get disconnectHowToRemoveAndroid =>
      'Erişimi tamamen kaldırmak için Health Connect → Uygulama izinleri\'nden de kapat.';

  @override
  String get myParsTitle => 'Par hedeflerim';

  @override
  String myParsNextUpdate(String date) {
    return 'Mevcut mücadelelerin bittikten sonra, en erken $date tarihinde güncellenir.';
  }

  @override
  String get myParsEmptyTitle => 'Henüz par hedefin yok';

  @override
  String get myParsEmptyBody =>
      'Par hedefin yaklaşık 2 haftalık aktiviteden sonra ya da bir mücadelede başlangıç hedefi seçtiğinde görünür.';

  @override
  String get parBreakdownTitle => 'Par hedefin nasıl belirlendi?';

  @override
  String get parBreakdownBody => 'Par hedefin son 4 haftana dayanır.';

  @override
  String get parFloorNote =>
      'Bu hedef uzun dönem geçmişini de kullanır; böylece tek bir sakin ay onu fazla düşürmez.';

  @override
  String get parComeback => 'Dönüş hedefi';

  @override
  String get parStarter => 'Başlangıç hedefi';

  @override
  String get fuelTitle => 'Beslenme';

  @override
  String get fuelPrivacyLine => 'Beslenme bilgilerini yalnızca sen görürsün';

  @override
  String get fuelToday => 'Bugün';

  @override
  String get fuelYesterday => 'Dün';

  @override
  String get mealBreakfast => 'Kahvaltı';

  @override
  String get mealLunch => 'Öğle yemeği';

  @override
  String get mealDinner => 'Akşam yemeği';

  @override
  String get mealSnacks => 'Ara öğünler';

  @override
  String get fuelAdd => 'Ekle';

  @override
  String fuelAddTo(String meal) {
    return 'Şuraya ekle: $meal';
  }

  @override
  String macroProtein(String grams) {
    return 'Protein $grams g';
  }

  @override
  String macroCarbs(String grams) {
    return 'Karbonhidrat $grams g';
  }

  @override
  String macroFat(String grams) {
    return 'Yağ $grams g';
  }

  @override
  String get fuelSplitNote => 'Bugünün gram bazında dağılımı';

  @override
  String get fuelEmptyTitle => 'Bugün kayıt yok';

  @override
  String get fuelEmptyBody =>
      'Ne yediğini istediğin zaman ekle. Hedef yok, yargı yok.';

  @override
  String fuelDailyReference(String kcal) {
    return 'Günlük referansın: $kcal';
  }

  @override
  String get fuelDeleted => 'Kayıt silindi';

  @override
  String get foodSearchHint => 'Yiyecek ara';

  @override
  String get foodSearchRecents => 'Son eklenenler';

  @override
  String get foodSearchFavourites => 'Favoriler';

  @override
  String foodSearchNoResults(String query) {
    return '“$query” için sonuç yok';
  }

  @override
  String get foodSearchCreate => 'Yiyecek oluştur';

  @override
  String get foodSearchOffline =>
      'Çevrimdışısın; yalnızca son eklediğin yiyecekler gösteriliyor.';

  @override
  String get foodSourceYours => 'Senin yiyeceğin';

  @override
  String get foodSourceDatabase => 'Veritabanı';

  @override
  String get scanTitle => 'Barkod tara';

  @override
  String get scanTorch => 'Işık';

  @override
  String get scanEnterManually => 'Elle gir';

  @override
  String get scanLookupQueued => 'Kaydedildi. Çevrimiçi olunca arayacağız.';

  @override
  String get barcodeNotFoundTitle => 'Bu ürünü henüz tanımıyoruz';

  @override
  String get barcodeNotFoundBody =>
      'Bir kez ekle, bir dahaki sefere yiyeceklerinde hazır olsun.';

  @override
  String get barcodeNotFoundCreate => 'Bu yiyeceği ekle';

  @override
  String get portionTitle => 'Ne kadar?';

  @override
  String get portionServing => 'Porsiyon';

  @override
  String get portionGrams => 'Gram';

  @override
  String get myFoodsTitle => 'Yiyeceklerim';

  @override
  String get myFoodsEmpty => 'Oluşturduğun yiyecekler burada görünür.';

  @override
  String get createFoodTitle => 'Yiyecek oluştur';

  @override
  String get createFoodName => 'Ad';

  @override
  String get createFoodServing => 'Porsiyon miktarı';

  @override
  String get createFoodEnergy => 'Enerji (kcal)';

  @override
  String get createFoodProtein => 'Protein (g)';

  @override
  String get createFoodCarbs => 'Karbonhidrat (g)';

  @override
  String get createFoodFat => 'Yağ (g)';

  @override
  String get createFoodErrorName => 'Bir ad gir';

  @override
  String get savedMealsTitle => 'Kayıtlı öğünler';

  @override
  String get savedMealsEmpty =>
      'Sık yediğin bir öğünü kaydet, tek dokunuşla ekle.';

  @override
  String get mealSaveAs => 'Öğün olarak kaydet';

  @override
  String get mealCopyTo => 'Başka bir güne kopyala';

  @override
  String get fuelHistoryTitle => 'Beslenme geçmişi';

  @override
  String fuelHistoryWeekAvg(String kcal) {
    return 'Haftalık ortalama: günde $kcal';
  }

  @override
  String get fuelReferenceTitle => 'Günlük referans';

  @override
  String get fuelReferenceToggle => 'Günlük referans göster';

  @override
  String get fuelReferenceBody =>
      'Varsayılan olarak kapalıdır. Toplamının yanında sade bir sayı olarak görünür; geri saymaz, günleri işaretlemez.';

  @override
  String fuelReferenceMinimum(String kcal) {
    return 'Belirleyebileceğin en düşük referans: $kcal.';
  }

  @override
  String get profileTitle => 'Profil';

  @override
  String get profileStatsActiveDays => 'Aktif günler';

  @override
  String get profileStatsWorkouts => 'Antrenmanlar';

  @override
  String get profileStatsThisMonth => 'Bu ay';

  @override
  String get profileBadges => 'Rozetler';

  @override
  String get profileSettings => 'Ayarlar';

  @override
  String xpEntry(int xp, String reason) {
    return '+$xp XP · $reason';
  }

  @override
  String get statsEmpty => 'Aktivite kaydettikçe istatistiklerin oluşur.';

  @override
  String get badgeHowToEarn => 'Nasıl kazanılır?';

  @override
  String badgeEarnedOn(String date) {
    return 'Kazanıldı: $date';
  }

  @override
  String get settingsTitle => 'Ayarlar';

  @override
  String get settingsPrivacy => 'Gizlilik ve görünürlük';

  @override
  String get settingsConsents => 'Onayların';

  @override
  String get settingsSafety => 'Güvenlik';

  @override
  String get settingsNotifications => 'Bildirimler';

  @override
  String get settingsLanguage => 'Dil, bölge ve birimler';

  @override
  String get settingsHelp => 'Yardım ve yasal bilgiler';

  @override
  String get settingsAccount => 'Hesap';

  @override
  String get privacyProfileVisibility => 'Profilimi kimler görebilir?';

  @override
  String get privacyCrewOnly => 'Yalnızca ekiplerim';

  @override
  String consentsVersion(String version, String date) {
    return 'Bildirim $version · $date';
  }

  @override
  String get consentsOn => 'Açık';

  @override
  String get consentsOff => 'Kapalı';

  @override
  String get revokeTitle => 'Bu izin kapatılsın mı?';

  @override
  String get revokeBody =>
      'Bu veriyi kullanmayı bırakırız. İstersen elimizdeki veriyi de silebilirsin.';

  @override
  String get revokeKeep => 'Kapat, verilerim kalsın';

  @override
  String get revokeDelete => 'Kapat ve verilerimi sil';

  @override
  String get safetyEmpty => 'Kimseyi engellemedin ya da bildirmedin.';

  @override
  String get notifSettingsQuietHours => 'Sessiz saatler';

  @override
  String get notifSettingsQuietFixed => 'Hesabında 21.00–09.00';

  @override
  String get localeLanguage => 'Dil';

  @override
  String get localeRegion => 'Bölge';

  @override
  String get localeRegionChange =>
      'Bölgeni değiştirirsen gizlilik tercihlerini yeniden gözden geçirmeni isteyebiliriz.';

  @override
  String get helpPrivacyNotice => 'Gizlilik bildirimi';

  @override
  String get helpTerms => 'Kullanım koşulları';

  @override
  String get helpContact => 'Bize ulaş';

  @override
  String get accountTitle => 'Hesap';

  @override
  String get accountSignInMethods => 'Giriş yöntemleri';

  @override
  String get accountExport => 'Verilerimi indir';

  @override
  String get accountSignOut => 'Çıkış yap';

  @override
  String get accountDelete => 'Hesabı sil';

  @override
  String get exportTitle => 'Verilerini indir';

  @override
  String get exportBody =>
      'Hesabın, aktivitelerin, beslenme kayıtların ve ayarlarınla bir dosya (JSON) hazırlarız.';

  @override
  String get exportRequest => 'Dosyamı hazırla';

  @override
  String get exportPending => 'Dosyanı hazırlıyoruz. Bu ekrandan çıkabilirsin.';

  @override
  String exportReady(String date) {
    return 'Dosyan hazır. Bağlantı $date tarihine kadar geçerli.';
  }

  @override
  String get exportDownload => 'İndir';

  @override
  String get exportExpired =>
      'Bu bağlantının süresi doldu. Yeni bir dosya hazırla.';

  @override
  String get deleteWhatTitle => 'Hesabını silince ne olur?';

  @override
  String get deleteWhatToday => 'Bugün';

  @override
  String get deleteWhatTodayBody =>
      'Hesabın devre dışı kalır ve oturumun kapanır. Ekiplerin artık seni görmez.';

  @override
  String deleteWhatWindow(String date) {
    return '$date tarihine kadar';
  }

  @override
  String get deleteWhatWindowBody => 'Her şeyi geri yüklemek için giriş yap.';

  @override
  String deleteWhatPurge(String date) {
    return '$date tarihinde';
  }

  @override
  String get deleteWhatPurgeBody =>
      'Verilerin kalıcı olarak silinir. Geçmiş mücadelelerdeki satırların anonim hale gelir.';

  @override
  String get deleteWhatHealthNote =>
      'Apple Health ve Health Connect verileri telefonunda kalır. Oradan da erişimimizi kaldır.';

  @override
  String get deleteWhatExportFirst => 'Önce verilerimi indir';

  @override
  String get deleteReauthTitle => 'Sen olduğunu doğrula';

  @override
  String get deleteReauthBody => 'Devam etmek için tekrar giriş yap.';

  @override
  String get deleteConfirmTitle => 'Hesabın silinsin mi?';

  @override
  String deleteConfirmBody(String date) {
    return '$date tarihine kadar geri yükleyebilirsin. Sonrasında her şey silinir.';
  }

  @override
  String get deleteConfirmAction => 'Hesabı sil';

  @override
  String deleteDone(String date) {
    return 'Hesabın $date tarihinde silinecek. Geri yüklemek için bu tarihten önce giriş yap.';
  }

  @override
  String get signedOutTitle => 'Oturumun kapandı';

  @override
  String get errorTitle => 'Bizim tarafımızda bir sorun oluştu';

  @override
  String get errorBody => 'Verilerin güvende. Birazdan tekrar dene.';

  @override
  String get errorGetHelp => 'Yardım al';

  @override
  String errorCode(String code) {
    return 'Hata kodu: $code';
  }

  @override
  String get updateRequiredTitle => 'Güncelleme gerekiyor';

  @override
  String get updateRequiredBody =>
      'Bu sürüm artık desteklenmiyor. Devam etmek için güncelle.';

  @override
  String get updateRequiredAction => 'Güncelle';

  @override
  String get regionUnavailableTitle => 'Bölgende henüz kullanılamıyor';

  @override
  String get regionUnavailableBody =>
      'Üzerinde çalışıyoruz. Girdiğin hiçbir bilgi kaydedilmedi.';

  @override
  String get sourceSyncNow => 'Şimdi eşitle';

  @override
  String get arenaComingTitle => 'Mücadeleler yakında';

  @override
  String get arenaComingBody =>
      'Ekipler ve mücadeleler bir sonraki güncellemeyle geliyor. Kaydettiğin aktiviteler şimdiden par hedefini oluşturuyor.';

  @override
  String get regionTurkey => 'Türkiye';

  @override
  String get regionEurope => 'Avrupa';

  @override
  String get regionAmericas => 'Amerika kıtası';

  @override
  String get regionArab => 'Arap ülkeleri';

  @override
  String get profileStatsXp => 'XP';

  @override
  String greetingMorning(String name) {
    return 'Günaydın, $name';
  }

  @override
  String greetingAfternoon(String name) {
    return 'İyi günler, $name';
  }

  @override
  String greetingEvening(String name) {
    return 'İyi akşamlar, $name';
  }

  @override
  String get homeHeroTitle => 'Kişisel haftalık par hedefin';

  @override
  String homeHeroProgress(String done, String par) {
    return '$done / $par';
  }

  @override
  String homeHeroDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gün kaldı',
      zero: 'Haftanın son günü',
    );
    return '$_temp0';
  }

  @override
  String get homeHeroOnPar => 'Bu hafta par hedefine ulaştın.';

  @override
  String get homeHeroCalibratingTitle => 'Par hedefin hazırlanıyor';

  @override
  String homeHeroCalibratingBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Adımların eşitlendikçe hedefin yaklaşık $count gün içinde belirlenecek.',
    );
    return '$_temp0';
  }

  @override
  String weekActiveDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aktif gün',
      zero: 'Henüz aktif gün yok',
    );
    return '$_temp0';
  }

  @override
  String get todaySteps => 'Bugünkü adım';

  @override
  String get todayActiveMinutes => 'Aktif dakika';

  @override
  String get todayWorkouts => 'Antrenman';

  @override
  String get homeSectionMonth => 'Bu ay';

  @override
  String xpThisMonth(int xp) {
    return '+$xp XP';
  }

  @override
  String activeDaysThisMonth(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aktif gün',
    );
    return '$_temp0';
  }

  @override
  String get chartThisWeek => 'Bu hafta';

  @override
  String get chartToday => 'Bugün';

  @override
  String get chartRest => 'Dinlenme';

  @override
  String chartParPerDay(String value) {
    return 'Günlük par $value';
  }

  @override
  String chartAvgPerDay(String value) {
    return '4 haftalık ort. $value';
  }

  @override
  String get mealEmpty => 'Henüz bir şey yok';

  @override
  String profileMemberSince(String date) {
    return 'Üyelik: $date';
  }

  @override
  String get profileEdit => 'Profili düzenle';

  @override
  String get badgesEmpty => 'Kazandığın rozetler burada görünecek.';

  @override
  String get badgesSeeAll => 'Tümü';

  @override
  String get settingsSectionAccount => 'Hesap ve gizlilik';

  @override
  String get settingsSectionHelp => 'Yardım';

  @override
  String get homeHeroInfo =>
      'Son haftalarına dayanır ve her gün güncellenir. Uzun dönem geçmişin, tek bir sakin ayın onu fazla düşürmesini engeller. Bir mücadeleye katıldığında o mücadele kendi par hedefini belirler; bu yüzden ikisi farklı olabilir.';

  @override
  String get homeHeroCalibratingBodyGeneric =>
      'Adımların kaydedilmeye devam etsin, hedefin belirlenecek.';

  @override
  String get myParsUpdatesDaily =>
      'Kişisel par hedefin son haftalarına göre her gün güncellenir.';

  @override
  String get fuelConsentTitle => 'Beslenme kaydını aç';

  @override
  String get fuelConsentBody =>
      'Beslenme, kaydettiklerini saklamak için iznine ihtiyaç duyar. Bilgiler yalnızca sende kalır; izni istediğin zaman Ayarlar\'dan kapatabilirsin.';

  @override
  String get fuelConsentAction => 'İncele ve aç';

  @override
  String get welcomeParIllustration =>
      'Par çubuğu örneği: par hedefinin %70\'i';

  @override
  String get homeHeroNotConnectedBody =>
      'Apple Health\'i bağla ya da aktivite kaydet; par hedefin belirlensin.';

  @override
  String unitMi(String value) {
    return '$value mil';
  }

  @override
  String get legalTextPending => '[Onaylı yasal metin bekleniyor]';

  @override
  String get devSignIn => 'DEV girişiyle devam et (yalnızca yerel derleme)';
}

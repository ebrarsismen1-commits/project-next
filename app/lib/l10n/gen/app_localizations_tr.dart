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
  String consentPurposeHealthSteps(String platform) {
    return '$platform kaynaklı adımlar';
  }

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
  String homeEmptyBody(String platform) {
    return 'Bir aktivite kaydet ya da $platform ile bağlan.';
  }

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
  String get fuelSplitNote => 'Gram bazında dağılım';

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
      'Hesabın, aktivitelerin, kaydedilen rotaların (GPX), beslenme kayıtların, mücadelelerin, ekiplerin ve ayarlarınla bir dosya (JSON) hazırlarız.';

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
  String deleteWhatHealthNote(String platform) {
    return '$platform verileri telefonunda kalır. Oradan da erişimimizi kaldır.';
  }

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
  String get regionUnitedStates => 'Amerika Birleşik Devletleri';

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
  String homeHeroNotConnectedBody(String platform) {
    return '$platform ile bağlan ya da aktivite kaydet; par hedefin belirlensin.';
  }

  @override
  String unitMi(String value) {
    return '$value mil';
  }

  @override
  String get arenaTabChallenges => 'Mücadeleler';

  @override
  String get arenaTabCrews => 'Ekipler';

  @override
  String get arenaInvitations => 'Davetler';

  @override
  String get arenaActive => 'Devam edenler';

  @override
  String get arenaUpcoming => 'Yaklaşanlar';

  @override
  String get arenaFinished => 'Bitenler';

  @override
  String get arenaSeeAll => 'Tümü';

  @override
  String arenaStartsOn(String date) {
    return 'Başlangıç: $date';
  }

  @override
  String get arenaSetupNeeded => 'Kurulumu tamamla';

  @override
  String arenaRank(int rank, int total) {
    return '$rank/$total';
  }

  @override
  String get arenaEmptyNoCrewTitle => 'Bir ekiple başla';

  @override
  String get arenaEmptyNoCrewBody =>
      'Mücadeleler ekiplerin içinde yapılır. Bir ekip oluştur ya da arkadaşından aldığın kodla katıl.';

  @override
  String get arenaEmptyTitle => 'Henüz mücadele yok';

  @override
  String get arenaEmptyBody =>
      'Ekibin için bir tane kur. Herkes kendi par hedefine odaklanır.';

  @override
  String get arenaLimitUser => 'Aynı anda en fazla 3 mücadelede olabilirsin.';

  @override
  String get arenaLimitCrew =>
      'Bu ekipte zaten 3 devam eden ya da planlanmış mücadele var.';

  @override
  String get modeParDesc => 'Herkes kendi par hedefinin %100\'üne odaklanır.';

  @override
  String get modeConsistencyDesc => 'Her hafta kendi aktif gün sayını yakala.';

  @override
  String get modeCrewGoalDesc =>
      'Tek bir ortak hedef. Herkes aynı katkıyı üstlenir.';

  @override
  String get modeHowItWorks => 'Nasıl çalışır?';

  @override
  String get createChallenge => 'Yeni mücadele';

  @override
  String get createModeTitle => 'Nasıl bir mücadele?';

  @override
  String get createLimitsNote =>
      'En fazla 10 kişi. Aynı anda en fazla 3 mücadelede olabilirsin.';

  @override
  String get createCrewTitle => 'Hangi ekip?';

  @override
  String get createTemplate => 'Ne sayılır';

  @override
  String get tplMoveYourWay => 'Hareket et';

  @override
  String get tplMinutesOnly => 'Sadece aktif dakika';

  @override
  String get tplActiveDays => 'Aktif günler';

  @override
  String get tplMinutesTogether => 'Birlikte dakikalar';

  @override
  String get createPledge => 'Kişi başı, haftalık';

  @override
  String createPledgeDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aktif gün',
    );
    return '$_temp0';
  }

  @override
  String get createName => 'Ad';

  @override
  String get createNameHelp => '3–40 karakter. Ekibin görür.';

  @override
  String get createNameError => '3–40 karakter kullan, bağlantı ekleme.';

  @override
  String get createNameModeration => 'Lütfen başka bir ad seç.';

  @override
  String get createScheduleTitle => 'Ne zaman?';

  @override
  String get createDuration => 'Süre';

  @override
  String createDays(int count) {
    return '$count gün';
  }

  @override
  String get createStart => 'Başlangıç';

  @override
  String get createStartHelp => 'En erken yarın, en geç 30 gün sonra.';

  @override
  String get createLateJoin => 'Geç katılıma izin ver';

  @override
  String createLateJoinHelp(int day) {
    return '$day. günün sonuna kadar katılabilirler.';
  }

  @override
  String get createReviewTitle => 'Kontrol et ve yayınla';

  @override
  String get createInviteNote => 'Ekipteki herkes davet edilir.';

  @override
  String get createPublish => 'Mücadeleyi yayınla';

  @override
  String get createPublished => 'Mücadele yayınlandı. Ekibin davet edildi.';

  @override
  String get createGoToChallenge => 'Mücadeleye git';

  @override
  String get createBlockedMinor => 'Bu ekipte mücadele oluşturamazsın.';

  @override
  String get joinLateBanner => 'Geç katılıyorsun: sayım yarından başlar.';

  @override
  String get joinTzTitle => 'Saat dilimin';

  @override
  String get joinTzHelp => 'Bu mücadele boyunca sabit kalır.';

  @override
  String get joinUnitTitle => 'Neyi sayacaksın?';

  @override
  String get joinUnitHelp =>
      'Nasıl hareket ettiğine uyanı seç. Par hedefin bu birimle belirlenir.';

  @override
  String get joinParTitle => 'Par hedefin';

  @override
  String joinParValue(String value) {
    return 'Haftada $value';
  }

  @override
  String get joinParLocked => 'Mücadele senin için başlayınca sabitlenir.';

  @override
  String get joinComeback => 'Aradan sonra dönüyorum';

  @override
  String get joinComebackHelp =>
      'Par hedefin o zaman yalnızca en son haftalarını kullanır.';

  @override
  String joinComebackUsed(String date) {
    return '$date tarihinden itibaren yeniden kullanılabilir.';
  }

  @override
  String get joinStarterTitle => 'Bir başlangıç hedefi seç';

  @override
  String get joinStarterLight => 'Hafif';

  @override
  String get joinStarterMedium => 'Orta';

  @override
  String get joinStarterStrong => 'Yoğun';

  @override
  String get joinDaysParHelp =>
      'Bunu son haftalarından belirliyoruz. Dinlenme de planın parçası.';

  @override
  String get joinPlanTitle => 'Haftada kaç aktif gün?';

  @override
  String get joinPlanHelp => 'Normal haftana uyanı seç.';

  @override
  String get joinSharingTitle => 'Ekibin neyi görür';

  @override
  String get joinCrewSees => 'Ekibin görür';

  @override
  String get joinCrewSeesList =>
      'İlerleme yüzdesi, sıralama, par hedefi ve birim, mola günü sayısı, işaretler';

  @override
  String get joinOnlyYou => 'Yalnızca sen görürsün';

  @override
  String get joinOnlyYouList => 'Her gün nelerin sayıldığı, mola nedenleri';

  @override
  String get joinShareActivities => 'Aktivite listemi göster';

  @override
  String get joinShareContribution => 'Katkımı göster';

  @override
  String get joinConfirm => 'Kuralları kabul et ve katıl';

  @override
  String rulesVersion(String version) {
    return 'Kurallar $version';
  }

  @override
  String challengeTodayCap(String value) {
    return 'Bugün $value kadarı sayılır';
  }

  @override
  String get boardHowScored => 'Nasıl hesaplanıyor?';

  @override
  String get boardTitle => 'Sıralama';

  @override
  String get boardYou => 'Sen';

  @override
  String get boardShared => 'Ortak';

  @override
  String get boardOnPar => 'Par hedefinde';

  @override
  String get boardNotRanked => 'Henüz aktivite yok';

  @override
  String get markerStarter => 'Başlangıç hedefi';

  @override
  String get markerComeback => 'Dönüş hedefi';

  @override
  String markerLateJoin(int day) {
    return '$day. gün katıldı';
  }

  @override
  String markerPaused(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gün mola',
    );
    return '$_temp0';
  }

  @override
  String get markerDisputed => 'İncelemede';

  @override
  String get markerSteppedBack => 'Ara verdi';

  @override
  String get markerStarterHelp =>
      'Yeterli geçmiş olmadığı için başlangıç hedefiyle başladı.';

  @override
  String get markerComebackHelp => 'Aradan sonra dönüş hedefini seçti.';

  @override
  String get markerLateJoinHelp =>
      'Daha sonra katıldı; hedefi daha kısa süreye göre ayarlandı.';

  @override
  String get markerPausedHelp =>
      'Bazı günler mola verdi; hedefi buna göre küçüldü.';

  @override
  String get markerDisputedHelp => 'Bir aktivite inceleniyor.';

  @override
  String get breakdownTitle => 'Nasıl hesaplanıyor?';

  @override
  String get breakdownPar => 'Haftalık par hedefi';

  @override
  String get breakdownTarget => 'Bu mücadeledeki hedef';

  @override
  String get breakdownCounted => 'Şimdiye kadar sayılan';

  @override
  String get breakdownDailyCap => 'Günde en fazla sayılan';

  @override
  String crewGoalProgress(String done, String goal) {
    return '$done / $goal';
  }

  @override
  String crewGoalPledge(String value) {
    return 'Kişi başı haftada $value';
  }

  @override
  String crewGoalReached(int day) {
    return 'Hedefe $day. günde ulaşıldı';
  }

  @override
  String get crewGoalReopened => 'Yeni biri katıldı; hedef biraz büyüdü.';

  @override
  String crewGoalYours(String mine, String share) {
    return 'Senin katkın: $mine · payın $share';
  }

  @override
  String get crewGoalCapNote => 'Herkesin payının 1,5 katına kadarı sayılır.';

  @override
  String get memberParticipating => 'Katılıyor';

  @override
  String memberPaused(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gün mola',
    );
    return '$_temp0';
  }

  @override
  String get memberSteppedBack => 'Ara verdi';

  @override
  String get memberLeft => 'Ayrıldı';

  @override
  String get crewGoalReachedShort => 'Ekip hedefine ulaşıldı';

  @override
  String crewGoalNotReached(String percent) {
    return 'Ulaşılamadı · hedefin $percent kadarı';
  }

  @override
  String get pauseTitle => 'Mola günleri';

  @override
  String pauseLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mola günü hakkın var',
      zero: 'Mola günü hakkın kalmadı',
    );
    return '$_temp0';
  }

  @override
  String get pauseHelp => 'Hedefin buna göre küçülür. Nedenini sormuyoruz.';

  @override
  String get pauseConfirm => 'Bu günlerde mola ver';

  @override
  String get leaveTitle => 'Bu mücadeleden ayrılmak istiyor musun?';

  @override
  String get leaveBody =>
      'Bu mücadeleye yeniden katılamazsın. Ekip hedefine kattıkların kalır.';

  @override
  String get leaveConfirm => 'Ayrıl';

  @override
  String get stepBackOption => 'Sağlık nedeniyle ara ver';

  @override
  String get stepBackBody =>
      '\"Ara verdi\" olarak görünürsün. Bir şeyler yolunda gitmiyorsa bir uzmanla konuşmak iyi olabilir.';

  @override
  String get resultOnPar => 'Par hedefine ulaştın';

  @override
  String resultPercent(String percent) {
    return 'Par hedefinin $percent kadarına ulaştın';
  }

  @override
  String resultCoWinners(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kişi par hedefine ulaştı ve zirveyi paylaşıyor.',
    );
    return '$_temp0';
  }

  @override
  String get resultNoResult => 'Bu mücadelede sıralama oluşmadı.';

  @override
  String get crewCreate => 'Ekip oluştur';

  @override
  String get crewJoinWithCode => 'Kodla katıl';

  @override
  String crewMembers(int count) {
    return '$count/10 üye';
  }

  @override
  String get crewFounder => 'Kurucu';

  @override
  String get crewInvite => 'Davet et';

  @override
  String crewInviteTitle(String crew) {
    return '$crew ekibine davet et';
  }

  @override
  String crewInviteExpires(String date) {
    return '$date tarihine kadar geçerli';
  }

  @override
  String get crewShareLink => 'Davet bağlantısını paylaş';

  @override
  String crewShareMessage(String crew, String link) {
    return '$crew ekibime katıl: $link';
  }

  @override
  String get crewCopyCode => 'Kodu kopyala';

  @override
  String get crewCodeCopied => 'Kod kopyalandı';

  @override
  String get crewInviteNote => 'Yalnızca davet ettiğin kişiler katılabilir.';

  @override
  String get crewFull => 'Bu ekip dolu (10 üye).';

  @override
  String get crewJoinTitle => 'Davet kodunu gir';

  @override
  String get crewJoinConfirm => 'Ekibe katıl';

  @override
  String get crewCodeInvalid => 'Bu kod çalışmıyor. Kontrol edip tekrar dene.';

  @override
  String get crewCodeExpired =>
      'Bu davetin süresi dolmuş. Yeni bir davet iste.';

  @override
  String get crewNameLabel => 'Ekip adı';

  @override
  String get crewColorLabel => 'Arma rengi';

  @override
  String get crewFeed => 'Ekipte neler oldu';

  @override
  String feedJoined(String name) {
    return '$name ekibe katıldı';
  }

  @override
  String feedChallengeStarted(String name) {
    return '$name başladı';
  }

  @override
  String feedChallengeEnded(String name) {
    return '$name bitti';
  }

  @override
  String feedReachedPar(String name) {
    return '$name par hedefine ulaştı';
  }

  @override
  String get feedCrewGoalReached => 'Ekip hedefine ulaştı';

  @override
  String get crewLeave => 'Ekipten ayrıl';

  @override
  String get crewLeaveBody =>
      'Bu ekipteki devam eden mücadelelerden de ayrılırsın.';

  @override
  String get crewEmptyTitle => 'Şimdilik yalnızca sen varsın';

  @override
  String get reactionsLabel => 'Tepki ver';

  @override
  String get reportAction => 'Bildir';

  @override
  String get blockAction => 'Engelle';

  @override
  String get removeAction => 'Ekipten çıkar';

  @override
  String get removeNotDuringChallenge =>
      'Mücadele sürerken kimseyi çıkaramazsın.';

  @override
  String get reportTitle => 'Sorun ne?';

  @override
  String get reportReasonHarassment => 'Taciz ya da zorbalık';

  @override
  String get reportReasonSpam => 'Spam';

  @override
  String get reportReasonInappropriate => 'Uygunsuz ad ya da görsel';

  @override
  String get reportReasonCheating => 'Hile şüphesi';

  @override
  String get reportReasonOther => 'Başka bir şey';

  @override
  String get reportNoteHelp =>
      'İsteğe bağlı. Yalnızca inceleme ekibimiz görür.';

  @override
  String get reportAnonymous => 'Kimin bildirdiğini görmez.';

  @override
  String get reportSend => 'Bildirimi gönder';

  @override
  String get reportSentTitle => 'Bildirdiğin için teşekkürler';

  @override
  String get reportSentBody =>
      'İnceleyeceğiz. Bildirimlerini Ayarlar → Güvenlik\'te görebilirsin.';

  @override
  String blockTitle(String name) {
    return '$name engellensin mi?';
  }

  @override
  String get blockBody =>
      'Birbirinizin aktivitelerini ve sıralama satırlarını görmezsiniz. Kendisine haber verilmez.';

  @override
  String get blockConfirm => 'Engelle';

  @override
  String get blockAlsoLeave => 'Bu ekipten de ayrıl';

  @override
  String get disputeFlag => 'Bu aktiviteyi sorgula';

  @override
  String rulesTitle(String mode) {
    return '$mode nasıl işler?';
  }

  @override
  String get rulesPinned => 'Bu kurallar bu mücadele için sabittir.';

  @override
  String get rulesPar1 =>
      'Neyi sayacağını seç. Bu mücadeledeki par hedefin kendi son aktivitenden gelir.';

  @override
  String get rulesPar2 => 'Hedefin mücadele senin için başlayınca sabitlenir.';

  @override
  String get rulesPar3 =>
      'Herkes kendi hedefinin ne kadarını tamamladığına göre sıralanır. %100 zirvedir; fazlası seni yukarı taşımaz.';

  @override
  String get rulesPar4 =>
      'Her gün yalnızca bir sınıra kadar sayılır; aktiviteyi yaymak tek bir dev günden daha iyi işler.';

  @override
  String get rulesPar5 =>
      'Kendini iyi hissetmiyor musun ya da sakatlandın mı? Mola ver; hedefin buna göre küçülür.';

  @override
  String get rulesPar6 => '%100\'e ulaşan herkes birinciliği paylaşır.';

  @override
  String get rulesCons1 =>
      'Neyi sayacağını seç. Senin için aktif günün ne demek olduğunu ve haftada kaç tane hedeflediğini son haftalarından belirleriz.';

  @override
  String get rulesCons2 =>
      'Haftalık sayın hiçbir zaman 6\'dan fazla değildir. Dinlenme de planın parçası.';

  @override
  String get rulesCons3 =>
      'Sayına ulaştığın her hafta hedeftesin. Fazla günler sana iyi gelir ama puan eklemez.';

  @override
  String get rulesCons4 =>
      'Mola günleri haftandan düşülür ve haftalık sayın buna göre küçülür.';

  @override
  String get rulesCons5 =>
      'Puanın, gereken aktif günlerinden ne kadarını yakaladığındır.';

  @override
  String get rulesCrew1 =>
      'Ekip tek bir hedefi paylaşır. Herkes haftada aynı sayıda aktif gün ya da dakika üstlenir.';

  @override
  String get rulesCrew2 =>
      'Herkesin payının 1,5 katına kadarı sayılır; hedefe tüm ekip birlikte ulaşır ve kimsenin abartmasına gerek kalmaz.';

  @override
  String get rulesCrew3 =>
      'Biri mola verir ya da ayrılırsa hedef buna göre küçülür. Kendine iyi bakmak kimseyi geri bırakmaz.';

  @override
  String get rulesCrew4 =>
      'Kendi katkın, paylaşmayı seçmedikçe yalnızca sende kalır.';

  @override
  String get crewLinkCopied => 'Davet bağlantısı kopyalandı';

  @override
  String inviteFromCrew(String crew) {
    return '$crew ekibinden davet';
  }

  @override
  String get joinCrewSeesListMinor =>
      'İlerleme yüzdesi, sıralama, sonuç, işaretler';

  @override
  String get markerLateJoinNoDay => 'Sonradan katıldı';

  @override
  String joinErrorFull(int max) {
    final intl.NumberFormat maxNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String maxString = maxNumberFormat.format(max);

    return 'Bu mücadele dolu ($maxString kişi).';
  }

  @override
  String get joinErrorConsentRequired =>
      'Katılmak için bu mücadelenin gerektirdiği veri iznini aç.';

  @override
  String get joinErrorConsentAction => 'İzinleri gözden geçir';

  @override
  String get logLimitCreate =>
      'Bugün için aktivite kaydı sınırına ulaştın. Yarın yeniden kaydedebilirsin.';

  @override
  String get logLimitEdit =>
      'Bugün için düzenleme sınırına ulaştın. Yarın yeniden düzenleyebilirsin.';

  @override
  String get logNotSyncedBadge => 'Eşitlenmedi';

  @override
  String get logNotSyncedLimitBody =>
      'Bu aktivite telefonuna kaydedildi ama bugünkü kayıt sınırını aştı. Yarın yeniden deneyeceğiz. O zamana kadar par hedefine sayılmaz.';

  @override
  String get logNotSyncedDelete => 'Bu kaydı sil';

  @override
  String get logTooOldBadge => 'Eklenemedi';

  @override
  String get logTooOldBody =>
      'Bu aktivite artık eklenemeyecek kadar eski. İstersen silebilirsin.';

  @override
  String get fuelEmptyTitleOtherDay => 'Bu tarihte kayıt yok';

  @override
  String get recEntryLive => 'Canlı kayıt (GPS)';

  @override
  String get recEntryLiveSub => 'Hareket ederken süre, mesafe ve rota';

  @override
  String get recEntryManual => 'Elle ekle';

  @override
  String get recKicker => 'CANLI KAYIT';

  @override
  String get recStart => 'Başla';

  @override
  String get recGpsSearching => 'GPS aranıyor…';

  @override
  String get recGpsReady => 'GPS hazır';

  @override
  String get recGpsWeak => 'GPS sinyali zayıf. Mesafe eksik ölçülebilir.';

  @override
  String get recGpsLost =>
      'GPS bağlantısı koptu. Süre devam ediyor; sinyal gelince mesafe de devam eder.';

  @override
  String get recStartWithoutGps => 'GPS olmadan başla (yalnızca süre)';

  @override
  String get recPrivacyLine => 'Rotanı yalnızca sen görürsün.';

  @override
  String get recPrivacyLineMinor =>
      'Rotan kaydedilmez. Yalnızca süre ve mesafe saklanır.';

  @override
  String get recLabelDistance => 'MESAFE';

  @override
  String get recLabelTime => 'SÜRE';

  @override
  String get recLabelPace => 'TEMPO';

  @override
  String get recLabelSpeed => 'HIZ';

  @override
  String recParProgress(String done, String cap) {
    return 'Bugünkü par payı: $done / $cap';
  }

  @override
  String get recParCapped =>
      'Bugünkü pay doldu. Fazlası kişisel kaydında kalır.';

  @override
  String get recParAfterSave => 'Kaydettiğinde par hedefine eklenir.';

  @override
  String get recPause => 'Duraklat';

  @override
  String get recResume => 'Devam et';

  @override
  String get recPausedBanner => 'Duraklatıldı';

  @override
  String get recFinish => 'Bitir';

  @override
  String get recFinishHold => 'Bitirmek için basılı tut';

  @override
  String get recFinishConfirmTitle => 'Kaydı bitirelim mi?';

  @override
  String get recFinishConfirmBody =>
      'Bir şey kaydedilmeden önce özeti göreceksin.';

  @override
  String get recCancel => 'Vazgeç';

  @override
  String get recLock => 'Ekranı kilitle';

  @override
  String get recUnlockHold => 'Kilidi açmak için basılı tut';

  @override
  String get recKeepAwake => 'Kayıt sırasında ekranı açık tut';

  @override
  String get recShowRoute => 'Rotayı göster';

  @override
  String recLiveActivityTitle(String sport) {
    return 'Kayıt: $sport';
  }

  @override
  String get recSummaryTitle => 'Kayıt bitti';

  @override
  String get recSplitsTitle => 'ARA SÜRELER';

  @override
  String get recRoutePrivateNote =>
      'Bu rotayı yalnızca sen görürsün. Ekipler ve mücadeleler yalnızca toplamları görür.';

  @override
  String get recRouteMinorNote =>
      'Rotan kaydedilmedi. Yalnızca süre ve mesafe saklandı.';

  @override
  String recCountedTowardPar(String amount) {
    return 'Par hedefine sayılır: $amount';
  }

  @override
  String recCountedCapped(String cap) {
    return 'Bugün en fazla $cap sayılır. Fazlası kişisel kaydında kalır.';
  }

  @override
  String recCountsForChallenge(String challenge) {
    return '$challenge için sayılır';
  }

  @override
  String get recSpeedFiltered =>
      'Bazı bölümler bu aktivite için alışılmadık derecede hızlıydı, bu yüzden mesafeye eklenmedi.';

  @override
  String get recSave => 'Kaydet';

  @override
  String get recDiscard => 'Sil';

  @override
  String get recDiscardConfirmTitle => 'Bu kayıt silinsin mi?';

  @override
  String get recDiscardConfirmBody =>
      'Süre, mesafe ve rota silinir. Bu geri alınamaz.';

  @override
  String get recRouteDelete => 'Yalnızca rotayı sil';

  @override
  String get recTooShort => 'Bu kayıt kaydetmek için çok kısa.';

  @override
  String get recPrimerTitle => 'Hareket ederken rotanı kaydet';

  @override
  String get recPrimerBody =>
      'Konumunu yalnızca bir kayıt sürerken, mesafeyi ölçmek ve rotanı çizmek için kullanırız.';

  @override
  String get recPrimerPoint1 =>
      'Yalnızca senin başlattığın bir kayıt sırasında';

  @override
  String get recPrimerPoint2 => 'Rotanı yalnızca sen görürsün';

  @override
  String get recPrimerPoint2Minor => 'Rotan kaydedilmez';

  @override
  String get recPrimerPoint3 =>
      'Asla reklam için kullanılmaz; Ayarlar\'dan istediğin zaman kapatabilirsin';

  @override
  String get recPermDeniedTitle => 'Konum kapalı';

  @override
  String get recPermDeniedBody =>
      'Mesafeyi ölçmek için Ayarlar\'da konuma \"Uygulamayı Kullanırken\" izni ver. Konum olmadan da süreni kaydedebilirsin.';

  @override
  String get recPermOpenSettings => 'Ayarlar\'ı aç';

  @override
  String get recPreciseOffBody =>
      'Kesin Konum kapalı, bu yüzden mesafe epey sapabilir.';

  @override
  String get recPreciseAllowOnce => 'Bu kayıt için kesin konumu kullan';

  @override
  String get recConsentOff => 'Canlı kayıt onaylarında kapalı.';

  @override
  String get recLowBattery => 'Pil azaldı. Kayıt sürüyor; GPS ek güç harcar.';

  @override
  String get recErrorInterrupted =>
      'Kayıt beklenmedik şekilde durdu. Son konuma kadar her şeyi sakladık.';

  @override
  String get recResumeAfterCrash => 'Kayda devam et';

  @override
  String get recErrorSaveFailed =>
      'Kaydedilemedi. Kaydın bu telefonda duruyor; yeniden deneyeceğiz.';

  @override
  String get consentPurposeLocation => 'Canlı kayıt sırasında konum';

  @override
  String get consentPurposeLocationBody =>
      'Yalnızca bir aktivite kaydederken, mesafeyi ölçmek ve rotanı çizmek için kullanılır. Rotanı yalnızca sen görürsün. 18 yaş altındakilerin rotası saklanmaz.';

  @override
  String recSplitAnnounce(int km, String pace) {
    return '$km kilometre. Kilometre başına tempo $pace.';
  }

  @override
  String recPaceValue(String pace) {
    return '$pace /km';
  }

  @override
  String recSpeedValue(String speed) {
    return '$speed km/sa';
  }

  @override
  String get sourceGpsRecording => 'Canlı kayıt';

  @override
  String get settingsCrashReports => 'Çökme raporlarını gönder';

  @override
  String get settingsCrashReportsBody =>
      'Sen açmadıkça kapalı. Açıksa uygulama neyin, uygulamanın neresinde ters gittiğini gönderir; böylece düzeltebiliriz. Sağlık verilerin ve hesap bilgilerin asla eklenmez. Kapatınca bu telefonda tutulan raporlar silinir.';

  @override
  String get greetingMorningLabel => 'Günaydın';

  @override
  String get greetingAfternoonLabel => 'İyi günler';

  @override
  String get greetingEveningLabel => 'İyi akşamlar';

  @override
  String recPaceValueMi(String pace) {
    return '$pace /mil';
  }

  @override
  String recSpeedValueMph(String speed) {
    return '$speed mil/sa';
  }

  @override
  String recSplitAnnounceMi(int mi, String pace) {
    return '$mi mil. Mil başına tempo $pace.';
  }

  @override
  String get profileYourPar => 'Par hedefin';

  @override
  String get devSignIn => 'DEV girişiyle devam et (yalnızca yerel derleme)';

  @override
  String get legalTextPending => '[Onaylı yasal metin bekleniyor]';

  @override
  String get under18UsBody =>
      'Amerika Birleşik Devletleri\'nde bu uygulamayı kullanmak için 18 yaşında veya daha büyük olmalısın. Girdiğin hiçbir bilgi kaydedilmedi.';

  @override
  String get fuelAddFromPhoto => 'Fotoğraftan ekle';

  @override
  String get photoSourceCamera => 'Fotoğraf çek';

  @override
  String get photoSourceLibrary => 'Fotoğraf seç';

  @override
  String get photoConsentTitle => 'Fotoğraftan öğün tahmini';

  @override
  String get photoConsentBody =>
      'Fotoğrafın, öğe önermesi için analiz sağlayıcımıza gönderilir ve ardından silinir. Hiçbir zaman saklanmaz. Sen onaylamadan hiçbir şey kaydedilmez.';

  @override
  String get photoAnalyzing => 'Tahmin ediliyor…';

  @override
  String get photoReviewTitle => 'Tahmini kontrol et';

  @override
  String get photoReviewBody =>
      'Bunlar fotoğrafından yapılan tahminler, ölçüm değil. Öğeleri düzenle ya da kaldır, sonra onayla.';

  @override
  String photoEstimateConfidence(String percent) {
    return 'Tahmin · güven $percent';
  }

  @override
  String get photoItemName => 'Ad';

  @override
  String get photoItemGrams => 'Gram';

  @override
  String photoRemoveItem(String name) {
    return '$name öğesini kaldır';
  }

  @override
  String photoConfirm(String meal) {
    return '$meal öğününe ekle';
  }

  @override
  String get photoNoItems =>
      'Öğe kalmadı. Vazgeç ya da başka bir fotoğraf dene.';

  @override
  String get photoNothingFound =>
      'Bu fotoğrafta yiyecek bulunamadı. Başka bir fotoğraf dene ya da arayarak ekle.';

  @override
  String get photoLimitReached =>
      'Bugünkü fotoğraf sınırına ulaştın. Yarın yeniden dene ya da arayarak ekle.';

  @override
  String get photoCameraUnavailable =>
      'Kamera kullanılamıyor. Bunun yerine bir fotoğraf seç.';

  @override
  String get fuelEstimateTag => 'Tahmin';

  @override
  String get consentPurposeMealPhoto => 'Fotoğraftan öğün tahmini';

  @override
  String get photoItemInvalid =>
      'Her öğenin bir adı ve gramı olmalı (en çok 3.000 g).';

  @override
  String get connectingServer => 'Sunucuya bağlanılıyor…';
}

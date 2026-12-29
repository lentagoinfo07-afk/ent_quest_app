# TALPYN • ҰБТ-ға дайындық

TALPYN — Қазақстан тарихы, математикалық сауаттылық және оқу сауаттылығы
бойынша қазақша және орысша дайындалуға арналған Flutter қолданбасы.
Бұл нұсқаулық MacBook-та iPhone-ға арналған жинақты дайындаудан бастап
TestFlight арқылы тексеріп, App Store-ға жіберуге дейінгі жолды қамтиды.

<a id="ios"></a>

## MacBook-та iOS нұсқасын қалай іске қосамын?

| Мақсат | Не керек | Қайдан бастау керек |
| --- | --- | --- |
| Экрандарды симуляторда көру | Xcode, Flutter, Git, CocoaPods. Supabase кілті мен ақылы Apple аккаунты қажет емес | [1. Орнату](#mac) → [2. Жобаны алу](#clone) → [3. Демо](#demo) |
| Өз iPhone-ымда Google арқылы кіру | USB, Apple аккаунты, Xcode-та қолтаңба, TALPYN жобасының ашық Supabase кілті | [1–2. Жобаны дайындау](#mac) → [Құрылғыны қосу](#device) → [Кілт пен қайту сілтемесі](#cloud) |
| TestFlight немесе App Store үшін жинау | Apple Developer Program командасы, тіркелген Bundle ID, App Store Connect рұқсаты, жұмыс істейтін кіру әдістері | [4. Apple баптаулары](#signing) → [5. Supabase](#cloud) → [6. Тексеру](#checks) → [7. IPA](#next) → [8. Жүктеу](#store) |

> [!IMPORTANT]
> **2026 жылғы 29 желтоқсандағы тексеріс.** `main` тармағындағы `092d2ab` нұсқасында `ios/` жоқ.
> Оны төмендегі пәрменмен бір рет жасаңыз. `qadam.cloud.json` GitHub-тан келмейді, оны әр Mac-та бөлек дайындаңыз.
> TALPYN Supabase жобасында Google қосулы, **Apple арқылы кіру өшірулі** болды.
> Қолданбаны дүкенге жіберер алдында [Apple провайдерін баптап](#providers), Apple ID арқылы кіруді iPhone-да тексеріңіз.

| Не керек | Осы жобадағы мән |
| --- | --- |
| Репозиторий | [lentagoinfo07-afk/ent_quest_app](https://github.com/lentagoinfo07-afk/ent_quest_app) · `main` |
| Оқушы қолданбасы | [lib/main.dart](lib/main.dart) |
| Веб-админ панель | [TALPYN Studio](https://talpyn-studio.vercel.app) · [Studio нұсқаулығы](lib/admin/README.md). iOS жинағына редактор құқығы қажет емес |
| Жұмыс істеп тұрған сервер | [Supabase • TALPYN](https://supabase.com/dashboard/project/mqmsjescozroodjzdghi) |
| Flutter / Dart | Жобада қолданылған нұсқалар — Flutter `3.44.7` stable, Dart `3.12.2`. [pubspec.lock](pubspec.lock) талаптары Flutter ≥ 3.44.0, Dart ≥ 3.12.2 және < 4.0.0 |
| Бастапқы нұсқа | [pubspec.yaml](pubspec.yaml) ішіндегі `1.0.0+1` — дүкен нұсқасы `1.0.0`, жинақ нөмірі `1` |

<a id="mac"></a>

## 1. MacBook-ты дайындау

1. **Apple мәзірі → About This Mac** ішінен macOS нұсқасын қараңыз. [Apple үйлесімділік кестесінен](https://developer.apple.com/support/xcode/) сәйкес келетін [Xcode](https://apps.apple.com/app/xcode/id497799835) таңдаңыз. Мысалы, Xcode 26.3 macOS Sequoia 15.6 мен Tahoe 26.x аралығында жұмыс істейді. Бір рет ашып, қосымша компоненттерін орнатыңыз. App Store Connect үшін кемінде Xcode 26 мен iOS 26 SDK қажет. Жіберетін күні [Apple талаптарын](https://developer.apple.com/news/upcoming-requirements/) қайта тексеріңіз.
2. [Flutter SDK](https://docs.flutter.dev/install/manual) орнатып, `flutter/bin` жолын `PATH` айнымалысына қосыңыз. [SDK архивінен](https://docs.flutter.dev/install/archive) жобаға сәйкес нұсқаны алуға болады. Терминалды қайта ашыңыз.
3. [CocoaPods](https://guides.cocoapods.org/using/getting-started.html) орнатыңыз. Егер Homebrew бұрыннан бар болса, `brew install cocoapods` пәрменін қолдануға болады.
4. TestFlight және App Store үшін [Apple Developer Program](https://developer.apple.com/programs/) мүшелігі, командаға қолжетімділік және [App Store Connect](https://appstoreconnect.apple.com/) ішінде жинақ жүктеуге рұқсат қажет. Симулятордағы алғашқы тексеруге ақылы мүшелік қажет емес.

Terminal-да мына пәрмендерді орындаңыз. Xcode басқа қалтада болса, бірінші пәрмендегі мекенжайды түзетіңіз.

```bash
sudo xcode-select --switch /Applications/Xcode.app/Contents/Developer
sudo xcodebuild -runFirstLaunch
sudo xcodebuild -license
xcodebuild -downloadPlatform iOS
xcodebuild -version
xcrun --sdk iphoneos --show-sdk-version
git --version
flutter --version
flutter config --enable-ios
pod --version
flutter doctor -v
```

`flutter doctor` нәтижесінде Flutter және Xcode бөлімдеріндегі қателерді түзетіңіз.
iOS жинағына Android SDK қажет емес. [Flutter-дің iOS ортасын баптау нұсқаулығы](https://docs.flutter.dev/platform-integration/ios/setup).

<a id="clone"></a>

## 2. GitHub-тан жүктеу және iOS жобасын жасау

Репозиторийге рұқсаты бар GitHub аккаунтымен кіріңіз. Алғаш рет жүктегенде мына пәрмендерді қолданыңыз.

```bash
mkdir -p ~/Developer
cd ~/Developer
git clone --branch main https://github.com/lentagoinfo07-afk/ent_quest_app.git
cd ent_quest_app
git status --short --branch
git log -1 --oneline
```

Бұрын жүктеп қойған болсаңыз, жергілікті өзгерістеріңізді сақтап, жоба түбінде `git switch main` және `git pull --ff-only origin main` орындаңыз. Бұдан кейінгі пәрмендерді `pubspec.yaml` тұрған қалтада орындаңыз.

**Алғаш рет жасағанда** төмендегі блокты тұтас орындаңыз. Ол `ios/` бар болса, генерацияны өткізіп жібереді. Flutter 3.44.7 нұсқасында `flutter create` тіпті `--no-pub` берілгенде де `pubspec.lock` файлын өзгертеді. Сондықтан блок алдымен сақталмаған өзгерістерді тексеріп, генерациядан кейін тек осы файлды Git-тегі күйіне қайтарады.

```bash
(
  set -e
  git rev-parse --show-toplevel
  test -f pubspec.yaml
  if [ ! -d ios ]; then
    if [ -n "$(git status --porcelain)" ]; then
      echo "Алдымен git status арқылы жергілікті өзгерістерді қарап, сақтаңыз."
      exit 1
    fi
    flutter create --platforms=android,ios,web --org kz.qadam \
      --project-name ent_quest_app --no-pub .
    git restore --worktree -- pubspec.lock
  fi
  ls -d ios/Runner.xcworkspace ios/Runner/Info.plist
  flutter pub get --enforce-lockfile
  git status --short
)
```

**Күтілетін нәтиже** — `Got dependencies!`, ал алғашқы генерациядан кейін Git-те `ios/` және `.metadata` көрінеді. `android,ios,web` тізімі бұрынғы платформаларды `.metadata` ішінде сақтайды. `kz.qadam` жобаға бұрыннан берілген Android префиксіне сәйкес келеді. Осы қадамда Android пен вебке арналған жинақ жасалмайды.

Егер `ios/` бар да, `Runner.xcworkspace` жоқ болса, алдымен Git-тегі iOS файлдарын тексеріңіз. Дайын баптаулардың үстінен `--overwrite` қолданбаңыз.

<a id="demo"></a>

## 3. Алғашқы іске қосу

[Симуляторды ашып](https://docs.flutter.dev/platform-integration/ios/setup), iPhone моделін іске қосыңыз. Xcode 26 үшін `Simulator`, Xcode 27 үшін `DeviceHub` қолданылады.

```bash
open -a Simulator || open -a DeviceHub
```

Виртуалды iPhone жүктелгеннен кейін Terminal-да орындаңыз.

```bash
flutter devices
flutter run -t lib/main.dart --dart-define=QADAM_DEMO=true
```

Құрылғылар тізімінен iPhone симуляторын таңдаңыз. Қажет болса, `flutter run` пәрменіне `-d` және `flutter devices` көрсеткен құрылғы ID-ін қосыңыз. Алғашқы экран орысша ашылса, **Открыть демоверсию → Продолжить** басыңыз. Қазақша жолы — **Демо нұсқаны ашу → Жалғастыру**. Интерфейсте әзірге **Qadam** атауы көрінуі мүмкін. Тоқтату үшін Terminal-да `q` басыңыз.

Демо батырмасы Supabase параметрлері берілмегенде ғана көрінеді. Демо режимінде нақты OAuth, сервердегі прогресс пен хабарламалар тексерілмейді. Релизге `QADAM_DEMO=true` қоспаңыз.

<a id="device"></a>

### Өз iPhone-ыма орнату

1. iPhone-ды USB арқылы қосыңыз. Телефоннан **Trust** таңдаңыз. Қажет болса, **Settings → Privacy & Security → Developer Mode** қосып, телефонды қайта жүктеңіз.
2. Terminal-да `open ios/Runner.xcworkspace` орындаңыз. Xcode → **Settings → Accounts** бөлімінде Apple аккаунтыңызды қосыңыз.
3. **Runner → TARGETS → Runner → Signing & Capabilities** ішінде **Automatically manage signing** қосып, **Team** таңдаңыз. **Bundle Identifier** осы командаға тиесілі бірегей мән болсын. Жеке сынақ үшін [Personal Team](https://developer.apple.com/help/account/basics/about-your-developer-account) қолжетімді, оның қолтаңбасын мезгіл-мезгіл жаңарту қажет.
4. `flutter devices` тізімінде нақты iPhone көрінсе, жоғарыдағы демо пәрменін қайталап, осы жолы телефонды таңдаңыз. Нақты Google аккаунтымен кіру үшін [5-бөлімді](#cloud) орындаңыз.

<a id="signing"></a>

## 4. Apple, Xcode және қолтаңба

TestFlight пен App Store үшін Apple Developer Program командасын пайдаланыңыз. Үш түрлі мәнді ажыратыңыз.

| Мән | Қайда қолданылады |
| --- | --- |
| `kz.qadam.entQuestApp` | 2-бөлімдегі Flutter үлгісі жасаған бастапқы Bundle ID. Apple-да тіркелгенін тексеріңіз |
| `kz.talpyn.app` | Жаңа Bundle ID мысалы. Өз командаңыздың нақты ID-і Xcode, Apple Developer және App Store Connect ішінде бірдей болуы керек |
| `kz.qadam.app` | Қолданбаға қайтаратын URL схемасы. Bundle ID өзгерсе де бұл мәнді сақтаңыз |

1. [Apple Developer → Identifiers](https://developer.apple.com/account/resources/identifiers/list) ішінде бұрын тіркелген App ID барын тексеріңіз. Жаңа қолданба болса, **+ → App IDs → App → Explicit** арқылы бірегей Bundle ID тіркеңіз. Мысалы, `kz.talpyn.app`. Оның бос екенін және сіздің командаға тиесілі екенін тексеріңіз. **Sign in with Apple** мүмкіндігін қосыңыз.
2. [App Store Connect → Apps](https://appstoreconnect.apple.com/apps) ішінде бұрыннан бар қолданбаны ашыңыз немесе [**+ → New App**](https://developer.apple.com/help/app-store-connect/create-an-app-record/add-a-new-app/) таңдаңыз. Платформаға iOS, атауына TALPYN, негізгі тілге дүкенге дайындаған тілді, Bundle ID-ге алдыңғы мәнді таңдаңыз. SKU үшін бірегей ішкі код қолданыңыз, мысалы `talpyn-ios-001`. Бұрын жарияланған қолданбаға жаңарту жіберсеңіз, сол жазба мен Bundle ID-ді сақтаңыз.
3. Xcode → **Settings → Accounts** бөлімінен Apple аккаунтыңызды қосыңыз. Жоба түбінде `open ios/Runner.xcworkspace` орындаңыз. Xcode-да сол жақтағы **Runner → TARGETS → Runner → Signing & Capabilities** бөлімін ашыңыз.
4. **Automatically manage signing** қосып, дұрыс **Team** таңдаңыз. **Bundle Identifier** мәнін Apple-да тіркелген мәнмен Debug, Profile және Release үшін сәйкестендіріңіз. **+ Capability → Sign in with Apple** қосыңыз. Signing бөлімінде қате қалмауы керек.
5. **General → Minimum Deployments** ішінде Xcode, Flutter және плагиндер қолдайтын ең төменгі iOS нұсқасын таңдаңыз. Flutter 3.44.7 үлгісі `13.0` қояды. Мысалы, [Xcode 26.3 кестесінде](https://developer.apple.com/support/xcode/) қолдау `15.0` нұсқасынан басталады. Осы Xcode нұсқасында Runner үшін кемінде `15.0` таңдаңыз. `ios/Podfile` ішінде `platform :ios` көрсетілсе, оны да сәйкестендіріңіз. Құрастыруға арналған SDK нұсқасы мен телефондағы ең төменгі iOS нұсқасы бөлек бапталады.
6. **General → Display Name** және `ios/Runner/Info.plist` ішіндегі `CFBundleDisplayName` мәнін `TALPYN` етіңіз. **Runner → Assets.xcassets → AppIcon** ішінде Flutter үлгісінің белгішесін ауыстырыңыз. 1024×1024 px, мөлдірлігі жоқ белгіше дайындап, Xcode көрсеткен ұяшықтарды толтырыңыз. Іске қосылу экранын да тексеріңіз.

<a id="cloud"></a>

## 5. Supabase және Google / Apple арқылы кіру

### Қолданбаның жергілікті конфигурациясы

Қолданыстағы **TALPYN** жобасын пайдаланыңыз. MacBook ауысқанда жаңа база ашудың немесе жұмыс істеп тұрған базаға SQL миграцияларын қайта орындаудың қажеті жоқ.

Жоба түбінде `nano qadam.cloud.json` орындаңыз. Бұл файл [.gitignore](.gitignore) тізімінде болғандықтан, Mac-қа GitHub-тан бірге жүктелмейді. [Supabase → Project Settings → API Keys](https://supabase.com/dashboard/project/mqmsjescozroodjzdghi/settings/api-keys) ішінен **Publishable key** алып, төмендегі үлгідегі `PASTE_PUBLISHABLE_KEY_HERE` орнына қойыңыз. Файлды сақтау үшін **Control + O**, **Enter**, ал редактордан шығу үшін **Control + X** басыңыз.

```json
{
  "SUPABASE_URL": "https://mqmsjescozroodjzdghi.supabase.co",
  "SUPABASE_ANON_KEY": "PASTE_PUBLISHABLE_KEY_HERE",
  "QADAM_DEMO": false,
  "BARYS_AI_ENABLED": false
}
```

Өріс атауы кодта `SUPABASE_ANON_KEY` деп сақталған. [SupabaseService](lib/services/supabase_service.dart) оны `publishableKey` ретінде оқиды. Екі Supabase мәні болмаса, қалыпты жинақтағы кіру батырмалары белсенді болмайды.

Осы мобильді нұсқада Google мен Apple арқылы кіру браузердегі Supabase OAuth арқылы өтеді. Mac-тағы JSON файлына бір ғана **Publishable key** керек. `GoogleService-Info.plist`, Firebase сервер кілті және Studio редакторының UID-і қажет емес. `QADAM_APPLE_ENABLED` тек веб-панельге қатысты.

> [!WARNING]
> `--dart-define` арқылы берілген мәндер қолданба жинағына кіреді. `service_role`, `sb_secret_...`, база құпиясөзі, Gemini кілті, Apple `.p8`, OAuth client secret немесе сертификаттың жеке кілтін мұнда да, Git-ке де салмаңыз.

<a id="providers"></a>

### Кіруден кейін iPhone-ға қайту

[Supabase → Authentication → Sign In / Providers](https://supabase.com/dashboard/project/mqmsjescozroodjzdghi/auth/providers) бетінен **Google** мен **Apple** күйін тексеріңіз. Қолданбада екі батырманың да белсенді болуы тек Supabase URL мен кілт берілгенін білдіреді. [App Review 4.8](https://developer.apple.com/app-store/review/guidelines/#login-services) талабын ескеріп, екі кіру жолын да релизге дейін сынаңыз.

[Кіру коды](lib/services/supabase_service.dart) браузердегі Supabase OAuth ағынын қолданады. Екі бағытты бөлек баптаңыз.

| Қайдан қайда | Мекенжайды қайда тіркеу керек |
| --- | --- |
| Google немесе Apple → Supabase | Google **Authorized redirect URIs** және Apple **Return URLs** ішіне `https://mqmsjescozroodjzdghi.supabase.co/auth/v1/callback` |
| Supabase → iPhone | [Authentication → URL Configuration → Redirect URLs](https://supabase.com/dashboard/project/mqmsjescozroodjzdghi/auth/url-configuration) ішіне `kz.qadam.app://login-callback/` |

- **Google** үшін Google Cloud-тағы **Web application** OAuth клиентін тексеріңіз. Client ID мен secret Supabase **Authentication → Providers → Google** бөлімінде сақталады. [Google OAuth баптауы](https://supabase.com/docs/guides/auth/social-sign-in/auth-google).
- **Apple** үшін [Services ID](https://developer.apple.com/help/account/capabilities/configure-sign-in-with-apple-for-the-web/) жасап немесе барын қолданып, оны 4-қадамдағы негізгі App ID-мен байланыстырыңыз. Домен — `mqmsjescozroodjzdghi.supabase.co`. Return URL кестеде көрсетілген. Services ID мен Apple кілтінен жасалған client secret-ті Supabase **Authentication → Providers → Apple** бөлімінде тексеріңіз. OAuth құпиясының мерзімін бақылап, алты айдан кешіктірмей жаңартыңыз. [Supabase Apple нұсқаулығы](https://supabase.com/docs/guides/auth/social-sign-in/auth-apple).

`ios/Runner/Info.plist` файлының ең сыртқы `<dict>` ішіне төмендегі кілттерді қосыңыз. Егер `CFBundleURLTypes` бұрыннан бар болса, жаңа `<dict>` блогын сол тізімге қосыңыз. Бір кілтті екі рет жазбаңыз.

```xml
<key>CFBundleURLTypes</key>
<array>
  <dict>
    <key>CFBundleURLSchemes</key>
    <array>
      <string>kz.qadam.app</string>
    </array>
  </dict>
</array>
<key>FlutterDeepLinkingEnabled</key>
<false/>
```

URL схемасы — **`kz.qadam.app`**. Ол Bundle ID-ден бөлек. Бренд өзгерсе де кодтағы схема дәл осындай. Соңғы кілт сілтемені Supabase қолданатын `app_links` плагиніне қалдырады. [Flutter deep linking](https://docs.flutter.dev/ui/navigation/deep-linking).

```bash
plutil -lint ios/Runner/Info.plist
plutil -lint qadam.cloud.json
git check-ignore qadam.cloud.json
flutter devices
flutter run -t lib/main.dart --dart-define-from-file=qadam.cloud.json
```

`git check-ignore` командасы `qadam.cloud.json` деп шығаруы керек. [iPhone-ды қосып](#device), құрылғылар тізімінен таңдаңыз. Кірген соң браузерден қолданбаға оралып, профиль немесе сабақтар ашылуы керек. Серверде жарияланған бейнесабақты ойнатып, бір тест тапсырыңыз. Қолданбаны қайта ашқанда прогрестің сақталғанын тексеріңіз.

### Алғашқы iOS баптауларын командаға сақтау

Қолтаңба мен кіруді тексергеннен кейін өзгерістерді қарап, iOS жобасын бөлек коммитпен сақтаңыз. Сонда келесі Mac-та `flutter create` қайталанбайды.

```bash
git status --short
git add -- ios .metadata
git diff --cached --stat
git diff --cached --check
```

Тізімде жергілікті конфигурация, сертификат, `.p8`, `.p12`, provisioning profile немесе `build/` жоқтығын тексеріңіз. Тек қажетті файлдар таңдалса, коммит жасаңыз.

```bash
git commit -m "Configure iOS Runner for TALPYN"
git push origin HEAD
```

<a id="checks"></a>

## 6. Релизге дейінгі тексеру

- [ ] **Атау мен белгіше.** [Негізгі экран](lib/main.dart) мен [кіру экранындағы](lib/screens/access.dart) көрінетін Qadam атауын, іске қосылу экранын, белгішені және дүкендегі TALPYN атауын сәйкестендіріңіз. Кесте атауларын, URL схемасын, конфигурация кілттерін жаппай алмастырмаңыз.
- [ ] **Құпиялық.** Қолданбада қолжетімді құпиялық саясатының сілтемесін және App Store Connect ішінде Privacy Policy URL дайындаңыз. Профиль қазір аты-жөнді, телефон мен қаланы міндетті түрде сұрайды. Әр өрістің оқу үшін қажеттігін тексеріп, қажетсізін міндетті етпеңіз. Сынып, прогресс, қателер, байланыс деректері мен үшінші тараптарға берілетін ақпаратты [App Privacy](https://developer.apple.com/app-store/app-privacy-details/) бөлімінде нақты қолданылуына сай көрсетіңіз.
- [ ] **Аккаунт.** Екі кіру әдісін, сессияның қайта ашылуын және шығуды сынаңыз. Жеке сынақ профилімен **Профиль → Аккаунтты жою** әрекетін тексеріңіз. Код `delete_my_account` RPC шақырады. Apple арқылы кірген аккаунттың токенін қайтарып алу бөлек тексерілуі керек. [Apple-дың аккаунтты жою талабы](https://developer.apple.com/help/app-review/guideline-reference/5-1-1-account-deletion).
- [ ] **Сабақ пен тест.** Қазақша және орысша сабақ, тест, қате талдау, прогресс синхрондалуы және сынама ҰБТ кезінде Барыс көмегінің бұғатталуын нақты iPhone-да тексеріңіз. iPad қолдауы қосулы болса, сол құрылғыда да сынаңыз.
- [ ] **Барыс AI.** Оқушыларға арналған жинақта `BARYS_AI_ENABLED=false` қалдырыңыз. Жергілікті оқу материалдары қолданылады. [Gemini API шарттары](https://ai.google.dev/gemini-api/terms) 18 жасқа толмағандар қолдануы ықтимал сервистерге осы API-ді қосуға тыйым салады. Сыртқы AI қызметіне жеке ақпарат берілсе, қайда жіберілетінін көрсетіп, алдын ала нақты келісім алу керек. [App Review Guidelines](https://developer.apple.com/app-store/review/guidelines/#privacy).
- [ ] **Хабарламалар.** iOS-та қолданба ішіндегі қоңырауды тексеріңіз. Supabase Realtime арқылы `qadam_notifications` пен `qadam_mail` оқылады. Android фондық механизмі iOS-та жоқ. APNs немесе Firebase арқылы жүйелік push әзірге қосылмаған.
- [ ] **App Review қолжетімділігі.** Тексерушіге қолданбаны толық ашуға болатын жұмыс істейтін сынақ аккаунтын және нақты қадамдарды App Review Information бөлімінде беріңіз. Балама толық демо режимін қолдансаңыз, [Apple-дың 2.1 талабын](https://developer.apple.com/app-store/review/guidelines/#app-completeness) ескеріңіз. Жергілікті `QADAM_DEMO` серверлік мүмкіндіктерді қамтымайды. Тексеру кезінде сервер қолжетімді болсын.

<a id="next"></a>

## 7. App Store үшін IPA жинау

Келесі релиздерде `ios/` бапталған, `qadam.cloud.json` дайын және жергілікті өзгерістер сақталған болса, осы жерден бастауға болады.

```bash
cd ~/Developer/ent_quest_app
git switch main
git pull --ff-only origin main
flutter pub get --enforce-lockfile
flutter analyze
flutter test
flutter test test/study_flow_test.dart --dart-define=QADAM_DEMO=true
plutil -lint ios/Runner/Info.plist
plutil -lint qadam.cloud.json
```

Қателерді түзетіп, [тексеру тізімінен](#checks) өтіңіз. `qadam.cloud.json` ішінде үлгідегі мәтіннің орнына нақты Publishable key жазылғанын және `QADAM_DEMO` мәні `false` екенін тексеріңіз. Жинақты **Terminal-дан** жасаңыз. Осылайша `--dart-define-from-file` арқылы Supabase баптаулары архивке кіреді.

Мысалдағы `1.0.0` дүкен нұсқасына сәйкес келсін. `1` нөмірі жүктелген болса, келесі бос нөмірге ауыстырыңыз.

```bash
flutter build ipa --release \
  --target=lib/main.dart \
  --dart-define-from-file=qadam.cloud.json \
  --build-name=1.0.0 \
  --build-number=1 && open build/ios/ipa
```

Нәтиже — `build/ios/ipa/*.ipa` және `build/ios/archive/*.xcarchive`. Әр жаңа жүктемеде жинақ нөмірін өсіріңіз. Нұсқаны `pubspec.yaml` арқылы басқарсаңыз, екі `--build-...` параметрін алып тастаңыз. Қолтаңбасыз `--no-codesign` жинағы App Store-ға жүктелмейді. [Flutter iOS релиз нұсқаулығы](https://docs.flutter.dev/deployment/ios).

<a id="store"></a>

## 8. TestFlight және App Store

1. **Жүктеу.** Mac-та [Transporter](https://apps.apple.com/app/transporter/id1450874784) арқылы дұрыс Apple аккаунтына кіріп, дайын `.ipa` файлын апарып, **Deliver** басыңыз. Балама жолы — `open build/ios/archive/*.xcarchive` арқылы дәл сол архивті Xcode Organizer-де ашып, **Validate App → Distribute App → App Store Connect → Upload** таңдаңыз. Бір жинақты бір рет жүктеңіз.
2. **[TestFlight](https://developer.apple.com/help/app-store-connect/test-a-beta-version/testflight-overview/)**. App Store Connect → **Apps → TALPYN → TestFlight** ішінде өңдеу аяқталғанын күтіңіз. Шифрлау туралы сұрақтарға қолданбаға сай жауап беріңіз. Ішкі тест тобына жинақты қосып, iPhone-ға TestFlight арқылы орнатыңыз. Релиздегі OAuth пен прогресті қайта тексеріңіз.
3. **Дүкен парағы.** iOS нұсқасын ашып, сипаттама, кілтсөздер, санат, қолдау сілтемесі, құпиялық саясаты, нақты скриншоттар, жас рейтингі, баға мен елдерді толтырыңыз. **Build** бөлімінде тексерілген нөмірді таңдаңыз. App Review байланыс деректерін және кіру нұсқаулығын қосыңыз.
4. **Тексеруге жіберу.** Автоматты немесе қолмен жариялауды таңдаңыз. **Save → Add for Review → Submit for Review** басыңыз. TestFlight-қа жүктеу қолданбаны дүкенге автоматты түрде шығармайды. Қолмен жариялауды таңдасаңыз, Apple мақұлдаған соң **Release This Version** басыңыз. [Apple нұсқаулығы](https://developer.apple.com/help/app-store-connect/manage-submissions-to-app-review/submit-an-app/).

## Жиі кездесетін мәселелер

| Белгісі | Не тексеру керек |
| --- | --- |
| `Unable to satisfy pubspec.yaml using pubspec.lock` | `git diff -- pubspec.lock` арқылы өзгерісті тексеріңіз. Егер файлды тек `flutter create` өзгерткеніне және өз түзетулеріңіз жоқ екеніне сенімді болсаңыз, `git restore --worktree -- pubspec.lock` орындап, `flutter pub get --enforce-lockfile` қайталаңыз. |
| Симулятор ғана көрінеді | USB кабелін, iPhone-дағы **Trust** пен **Developer Mode** күйін және Xcode-та құрылғының дайын екенін тексеріңіз. `flutter devices` пәрменін қайталаңыз. |
| `Repository not found` | Дұрыс GitHub аккаунтымен репозиторийді браузерде ашып көріңіз. Жеке репозиторий үшін GitHub CLI арқылы `gh auth login`, кейін `gh auth setup-git` орындауға болады. |
| `No such module` немесе Pods қатесі | Жоба түбінде `flutter pub get` орындаңыз. `ios/Podfile` бар болса, `(cd ios && pod install --repo-update)` орындап, `Runner.xcworkspace` ашыңыз. |
| `No profiles for ...` | Xcode-дағы Team, Bundle ID, Automatically manage signing және Apple Developer рұқсаттарын салыстырыңыз. |
| Кіру батырмалары белсенді емес | JSON файлындағы екі Supabase мәнін және `--dart-define-from-file=qadam.cloud.json` параметрін тексеріп, қолданбаны толық қайта жинаңыз. |
| Кірген соң браузерде қалады | Провайдердің HTTPS callback мекенжайын, Supabase Redirect URLs тізімін және Info.plist ішіндегі `kz.qadam.app` схемасын 5-қадаммен салыстырыңыз. |
| Архив бар, IPA жоқ | Xcode Organizer арқылы архивті ашып, қолтаңба мен экспорт қатесін тексеріңіз. |
| `Build number already used` | Мысалы, `--build-number=2` деп жаңа нөмірмен қайта жинаңыз. |

## Барыс AI

Барысты төменгі мәзірдің ортасынан немесе параграфтағы «Барыстан сұра»
батырмасынан ашыңыз. Қазақша және орысша жауаптар қолданбадағы үш пәннің
тапсырмалары мен 5-сыныптың тарих параграфтарына сүйенеді. Мысалы,
математика бөлімінде «250-дің 12%-ы қанша?» деп сұрап көріңіз.

Жергілікті оқу режимінде соңғы 80 сұрақ пен жауап әр
профильге бөлек, осы құрылғыда сақталады. Сынама ҰБТ кезінде диалогтар
мен көмек жабылады.

Қосымша материалдар — [сервер нұсқаулығы](supabase/BARYS_AI.md),
[оқу базасы мен Studio баптауы](QADAM_SETUP.md), [контентті тексеру](CONTENT_REVIEW.md).

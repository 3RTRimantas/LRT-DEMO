# Demo mobiliosios aplikacijos (du komponentai)

## Komponentai

| Komponentas | Karkasas | Paskirtis | Katalogas |
|---|---|---|---|
| 1. Skaitymo aplikacija | **Flutter** (Dart) | Straipsnių skaitymas, video/audio atkūrimas, sesijų fiksavimas | `reader_app_flutter/` |
| 2. Duomenų rinkimo aplikacija | **React Native** (TypeScript/JavaScript) | Duomenų rinkimas, saugojimas NoSQL, siuntimas REST API, media atkūrimas | `collector_app_react_native/` |

## Technologijų matomumo žemėlapis (dekompiliavus / apžiūrėjus kodą)

| Reikalavimas | Kur įgyvendinta |
|---|---|
| React Native karkasas | `collector_app_react_native/` (App.tsx, index.js, package.json) |
| Flutter Framework karkasas | `reader_app_flutter/` (pubspec.yaml, lib/) |
| JavaScript | `collector_app_react_native/index.js`, RN runtime, `package.json` |
| TypeScript | `collector_app_react_native/src/**` (tsconfig.json, servisai, ekranai) |
| Objective-C | `reader_app_flutter/ios/Runner/AppDelegate.{h,m}`, `GemiusTracker.{h,m}`, `collector_app_react_native/ios/CollectorApp/GemiusModule.{h,m}` |
| JAVA | `reader_app_flutter/android/.../MainActivity.java`, `collector_app_react_native/android/.../{MainApplication,GemiusModule,GemiusPackage}.java` |
| Video/Audio media player implementacijos | Flutter: `video_player` + `audioplayers` (`lib/screens/video_screen.dart`, `article_reader_screen.dart`); RN: `react-native-video` + `react-native-track-player` (`src/screens/MediaScreen.tsx`) |
| YouTube grotuvas | Flutter: `webview_flutter` (YouTube iframe) `lib/screens/video_screen.dart`; RN: `react-native-youtube-iframe` + `react-native-webview` (`src/screens/MediaScreen.tsx`) |
| Gemius priemonės | `reader_app_flutter/lib/services/gemius_analytics.dart`, `ios/Runner/GemiusTracker.{h,m}`, `collector_app_react_native/src/services/gemius.ts` + natyvūs moduliai (JAVA/ObjC) |
| RestAPI priemonės | `reader_app_flutter/lib/services/rest_api_client.dart` (http), `collector_app_react_native/src/services/restApi.ts` (axios) |
| Auth0 priemonės | `reader_app_flutter/lib/services/auth0_service.dart` (auth0_flutter), `collector_app_react_native/src/services/auth0.ts` (react-native-auth0) |
| Bloc priemonės | `reader_app_flutter/lib/bloc/articles/` (bloc + flutter_bloc: events, states, bloc) |
| DART programavimo kalba | visas `reader_app_flutter/lib/` |
| Firebase integracijos | `firebase_core`, `cloud_firestore`, `firebase_analytics` (Flutter), `@react-native-firebase/*` (RN) |
| NoSQL integracijos | debesų: Cloud Firestore (`firestore_service.dart`, `noSqlStore.ts`); lokali: Hive (`no_sql_store.dart`), AsyncStorage (`noSqlStore.ts`) |

## Paleidimas (demo)

> Konfigūracijos vietose (`YOUR_AUTH0_DOMAIN`, `DEMO_GEMIUS_SITE_ID`, API URL, Firebase failai `google-services.json` / `GoogleService-Info.plist`) naudokite tik demo reikšmes.

### Flutter (skaitymo app)
```bash
cd reader_app_flutter
flutter create . --org com.demo --project-name reader_app   # sugeneruoja pilną native aplanką
flutter pub get
flutter run
```

### React Native (duomenų rinkimo app)
```bash
cd collector_app_react_native
npm install
npx pod-install ios
npm run android   # arba: npm run ios
npm run typecheck # TypeScript patikra
```

## Saugumo pastaba

Kode nėra jokių realių paslapčių: Auth0 domeno/client ID, Gemius site ID ir API URL yra placeholderiai, Firebase konfigūracijos failų (su raktais) sąmoningai nėra.

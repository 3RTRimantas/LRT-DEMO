# Technologijų patikros kontrolinis sąrašas (APK dekompiliavimui)

Šis sąrašas patikrintas su faktiniais CI sukurtais APK (naujausias run [46607730809](https://github.com/3RTRimantas/LRT-DEMO/actions/runs/46607730809) su YouTube palaikymu; ankstesnis [46444428815](https://github.com/3RTRimantas/LRT-DEMO/actions/runs/46444428815)):
`reader-app-apk/app-release.apk` (Flutter) ir `collector-app-apk/app-release.apk` (React Native).

## Paruošimas

```bash
unzip reader-app-apk.zip  -d reader-artifact
unzip collector-app-apk.zip -d collector-artifact

# dex ištraukimas peržiūrai (arba naudokite jadx-gui / apktool d)
mkdir reader-x && cd reader-x && unzip ../reader-artifact/app-release.apk 'lib/*' 'classes*.dex' 'assets/*'
mkdir collector-x && cd collector-x && unzip ../collector-artifact/app-release.apk 'lib/*' 'classes*.dex' 'assets/*'
```

> Klasės dex failuose rašomos su `/` atskirtimi: `Lcom/demo/reader_app/MainActivity;`.
> Hermes bytecode'as modulių pavadinimų nevisada išsaugo — tikrinti per `strings` arba jadx.

## 1. Reader (Flutter) — reader-app-apk

| Reikalavimas | Įrodymas APK viduje | Patikros komanda |
|---|---|---|
| Flutter Framework | `lib/arm64-v8a/libflutter.so` | `unzip -l app-release.apk \| grep libflutter` |
| DART kalba (AOT) | `lib/arm64-v8a/libapp.so` | `strings lib/arm64-v8a/libapp.so \| grep 'package:hive'` |
| Bloc priemonės | Dart paketo eilutės libapp.so | `strings lib/arm64-v8a/libapp.so \| grep package:bloc` (6 atitikmenys), `grep package:flutter_bloc` (4) |
| Firebase integracijos | `classes.dex`: `Lcom/google/firebase/analytics/...` | `strings classes.dex \| grep -c 'Lcom/google/firebase'` (>0), `grep -c 'Lcom/google/android/gms'` (949) |
| NoSQL: Cloud Firestore | Dart eilutės libapp.so | `strings lib/arm64-v8a/libapp.so \| grep package:cloud_firestore` (31) |
| NoSQL: Hive (lokali) | Dart eilutės libapp.so | `strings lib/arm64-v8a/libapp.so \| grep package:hive` (42) |
| RestAPI priemonės | Dart `package:http` | `strings lib/arm64-v8a/libapp.so \| grep package:http` (17) |
| Auth0 priemonės | Dart `Auth0Service` + Android SDK | `strings lib/arm64-v8a/libapp.so \| grep Auth0Service`; `strings classes.dex \| grep 'Lcom/auth0/android/provider/'` |
| Video player | video_player → ExoPlayer | `strings classes.dex \| grep -ci exoplayer` (162) |
| Audio player | audioplayers Dart paketas | `strings lib/arm64-v8a/libapp.so \| grep package:audioplayers` (18) |
| JAVA | `classes.dex` | `strings classes.dex \| grep 'Lcom/demo/reader_app/MainActivity;'` |
| YouTube grotuvas (WebView) | Dart `webview_flutter` + įterpintas iframe su video ID | `strings lib/arm64-v8a/libapp.so \| grep -c package:webview_flutter` (14); `grep youtube.com/embed` (1); `grep vgwe2jNPmEo` (1); `strings classes.dex \| grep webviewflutter` |

## 2. Collector (React Native) — collector-app-apk

| Reikalavimas | Įrodymas APK viduje | Patikros komanda |
|---|---|---|
| React Native karkasas | `classes.dex`: `com.facebook.react` (1671 atitikmenų), 4 dex failai | `strings classes*.dex \| grep -c 'com.facebook.react'` |
| JavaScript + Hermes | `lib/arm64-v8a/libhermes.so`, `libhermes_executor.so` | `unzip -l app-release.apk \| grep hermes` |
| JS bundlas (JS+TS kompiliatas) | `assets/index.android.bundle` (1.1 MB) | `unzip -l app-release.apk \| grep index.android.bundle` |
| TypeScript | TS šaltiniai bundlo šaltinyje; `tsc --noEmit` CI/typecheck | `strings assets/index.android.bundle \| grep '@react-native-firebase'` |
| JAVA | `classes.dex` | `strings classes*.dex \| grep 'Lcom/collector_app/'` → `GemiusModule`, `GemiusPackage`, `MainApplication`, `MainActivity` |
| Gemius priemonės | Natyvus modulis + demo site ID bundle | `strings classes*.dex \| grep GemiusModule`; `strings assets/index.android.bundle \| grep DEMO_GEMIUS_SITE_ID` |
| RestAPI priemonės | axios bundlyje | `strings assets/index.android.bundle \| grep -c axios` |
| Auth0 priemonės | Android SDK klasės + JS modulis | `strings classes*.dex \| grep -c 'com.auth0.android'` (334); `strings assets/index.android.bundle \| grep react-native-auth0` |
| Firebase / NoSQL (debesų) | RN Firebase klasės | `strings classes*.dex \| grep -c 'io.invertase.firebase'` (122) |
| NoSQL (lokali AsyncStorage) | JS bundlas | `strings assets/index.android.bundle \| grep -c AsyncStorage` (4) |
| Video player (media3/ExoPlayer) | `com.brentvatne.*` + `androidx.media3.*` | `strings classes*.dex \| grep 'Lcom/brentvatne/'`; `grep 'Landroidx/media3/'` |
| Audio player | react-native-track-player (doublesymmetry) | `strings classes*.dex \| grep -c doublesymmetry` (410) |
| YouTube grotuvas | react-native-youtube-iframe (JS) + react-native-webview (natyvus) | `strings assets/index.android.bundle \| grep react-native-youtube-iframe` (1); `grep vgwe2jNPmEo` (1); `strings classes*.dex \| grep 'Lcom/reactnativecommunity/webview/'` |

## 3. Objektinė dalis (Objective-C) — patikrinta .ipa viduje ✅

iOS `.m` failai (`GemiusTracker.m`, RN `GemiusModule.m`) kompiliuojami tik į iOS `.ipa` (nepasirašyta, dekompiliavimui).
CI workflow: `.github/workflows/build-apks.yml` → artifact'ai `reader-app-ipa`, `collector-app-ipa`.

**ReaderApp.ipa patikrinta** (run 46642212455, artifact `reader-app-ipa`):

```bash
gh run download 46642212455 --repo 3RTRimantas/LRT-DEMO -n reader-app-ipa
unzip ReaderApp.ipa -d ipa && cd ipa/Payload/Runner.app
strings Runner | grep GemiusTracker
```

Rezultatas:
- `+[GemiusTracker setupWithSiteId:]`, `+[GemiusTracker trackScreen:]` — ObjC klasės metodai
- `__OBJC_$_CLASS_METHODS_GemiusTracker`, `GemiusTracker.m` — ObjC metaduomenys ir šaltinio nuoroda
- `[GemiusTracker] inicializuota su siteId: %@`, `[GemiusTracker] pageview: %@ (siteId: %@)` — demo logai
- Firebase: `FirebaseCore`, `FirebaseFirestore`, `FirebaseFirestoreInternal` bundle'ai viduje

Pastaba: `.ipa` nepasirašyta (`CODE_SIGNING_ALLOWED=NO`) — Apple reikalauja developer paskyros pasirašymui
instaliacijai į realų įrenginį, bet dekompiliavimui (`strings`/`otool`/`class-dump` Mach-O binarajoje) tai netrukdo.

**CollectorApp.ipa patikrinta** (run 46739522201, artifact `collector-app-ipa`):

```bash
gh run download 46739522201 --repo 3RTRimantas/LRT-DEMO -n collector-app-ipa
unzip CollectorApp.ipa -d ipa && cd ipa/Payload/CollectorApp.app
strings CollectorApp | grep GemiusModule
```

Rezultatas:
- `+[GemiusModule load]`, `+[GemiusModule moduleName]`, `-[GemiusModule constantsToExport]` — ObjC klasės metodai
- `[GemiusModule] setup siteId=%@`, `[GemiusModule] ivykis: %@ | %@` — demo logai
- `RCTVideo` — 1042 atitikmenys (react-native-video ObjC/Swift dalis)
- `Auth0` — 3217 atitikmenys (react-native-auth0)
- `RNTrackPlayer` / `TrackPlayerModule` — react-native-track-player
- `FIRApp*` (Firebase), `RCTBridge`/`RCTRootView` (React Native branduolys)

ReaderApp.ipa iš to paties run'o: `strings Runner | grep GemiusTracker` — 12 atitikmenų.

Pastaba del CI: GitHub macOS arm64 runner'iai kartais neprieinami del pajegumu apribojimu ("The job was not
acquired by Runner of type hosted even after multiple attempts") - tokiais atvejais pakanka pakartoti builda
(naujas push arba "Re-run failed jobs").
macOS arm64 runneriu paklausuma didelis - kartais reikia keliu bandymu.

## Rekomenduojami įrankiai

- [jadx](https://github.com/skylot/jadx/releases) — `jadx-gui app-release.apk` (Java/dex peržiūrai)
- `strings` (prieinamas beveik visur) — greitai paieškai `.so` ir bundle failuose
- [apktool](https://apktool.org/) — `apktool d app-release.apk` (resources + manifest)

## Patikros rezultatas

Visi README technologijų žemėlapyje išvardinti reikalavimai rasti dekompiliuotose APK ir IPA: ✅

> Abi .ipa (nepasirašytos) žalios nuo run 46739522201 — artifact'ai `reader-app-ipa` ir `collector-app-ipa`.

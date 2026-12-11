# AndroidManifest.xml — initial analysis

Source: decoded manifest supplied by the project owner.

## Application identity

- Package: `com.sandukhan.ronda`
- App category: `game`
- Install location preference: `preferExternal`
- Compile SDK: 36 (codename 16)
- Unity version metadata: `6000.3.6f1`

## Main game activity

- Launcher activity: `com.sandukhan.ronda.player.RondaGameActivity`
- Exported: `true`
- Launch mode: `singleTask`
- Orientation: `sensorLandscape`
- Unity activity metadata: `unityplayer.UnityActivity=true`
- Native library name metadata: `game`

## Declared permissions

- `android.permission.INTERNET`
- `android.permission.ACCESS_NETWORK_STATE`
- `android.permission.WAKE_LOCK`
- `com.google.android.finsky.permission.BIND_GET_INSTALL_REFERRER_SERVICE`
- `com.google.android.gms.permission.AD_ID`
- `android.permission.ACCESS_ADSERVICES_AD_ID`
- `android.permission.ACCESS_ADSERVICES_ATTRIBUTION`
- `android.permission.ACCESS_ADSERVICES_TOPICS`
- `com.google.android.providers.gsf.permission.READ_GSERVICES`
- `android.permission.FOREGROUND_SERVICE`
- App-defined signature permission: `com.sandukhan.ronda.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION`

## Deep links

- HTTPS hosts: `playronda.com` and `www.playronda.com`
- Custom scheme: `playronda://join`

## Integrated components indicated by the manifest

- Unity game activity and Unity metadata
- Firebase Authentication, Realtime Database, Remote Config, Analytics, Crashlytics, Installations, and Sessions registrars
- Google Mobile Ads components
- Google Sign-In components
- AndroidX WorkManager, Credentials, Startup, Room, and Profile Installer components

These entries show declared integrations; they do not by themselves prove how each integration is used at runtime.

## Initial technical observations

1. The application is a Unity-based Android game, based on the launcher activity and Unity metadata.
2. The declared display orientation is landscape sensor mode.
3. Network access and network-state visibility are declared.
4. Advertising-related identifiers and Google Mobile Ads metadata are present.
5. The manifest declares Firebase-related components; inspect application resources and code before drawing conclusions about backend configuration.

## Next inspection steps

- [ ] Inspect `apktool.yml` for build/decode metadata.
- [ ] Inspect `lib/` and record available ABI folders and native library names.
- [ ] Inspect `assets/` to identify Unity data files and asset bundles by filename and size.
- [ ] Locate the package's own Smali classes and trace the launcher activity initialization.
- [ ] Review resource strings for the displayed app name.

## Handling note

This repository is public. Do not commit the complete APK, proprietary game assets, credentials, signing keys, or personal data. Only upload material you own or are authorized to share.

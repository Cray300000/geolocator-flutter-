# Location + FCM Lab App (Android Emulator)

Flutter app with **GPS location** (geolocator) and **Firebase Cloud Messaging** (push notifications).

`google-services.json` is already included for package `yessir.google.com`.

## Download the code

**Option A — GitHub (recommended)**

```powershell
git clone https://github.com/Cray300000/geolocator-flutter-.git
cd geolocator-flutter-
```

**Option B — ZIP**

Use `location_app-emulator.zip` in your Downloads folder (if provided), then extract and open the `location_app` folder.

## Requirements

- [Flutter SDK](https://docs.flutter.dev/get-started/install) installed (`flutter doctor`)
- Android Studio with an **Android emulator** that has **Google Play** (e.g. Pixel 6 API 34)

## Run on emulator

1. Start an Android emulator (Android Studio → Device Manager → Play ▶).

2. In the project folder:

```powershell
flutter pub get
flutter devices
flutter run
```

3. On the emulator:
   - Allow **notifications** when prompted
   - Tap **Copy token for Firebase Console** and save the FCM token
   - Tap **Get Location** (set a mock location in emulator: ⋮ menu → Location)

## Send a test push notification

1. [Firebase Console](https://console.firebase.google.com) → project **yessssirrr-65a7e**
2. **Messaging** → **Create campaign** → **Firebase Notification messages**
3. **Send test message** → paste your FCM token → **Test**

## Lab checklist

- [ ] FCM token visible on screen (and in `flutter run` console)
- [ ] Test notification received on emulator (screenshot for LMS)
- [ ] Latitude / longitude displayed after **Get Location**

## Troubleshooting

| Problem | Fix |
|--------|-----|
| No FCM token | Emulator must have **Google Play**; check internet |
| Build fails | Run `flutter clean` then `flutter pub get` |
| No location | Emulator ⋮ → **Location** → set lat/lng |
| Notifications blocked | App info → Notifications → Allow |

# BhoomiIQ

A voice-first app for small farmers in India. A farmer can ask by voice or text
what their crop sells for today, find where it gets the best price after
transport, pool a small harvest with neighbours to fill a truck, check a sick
leaf with a photo and find government schemes. Hindi and English are fully
supported.

The Flutter app is in [`app/`](app/). It targets Android first.

## Run it

```sh
cd app
flutter pub get
flutter run
```

Run `flutter analyze` and `flutter test` before each commit.

## Demo mode

This build runs in **demo mode**. Nothing is live, and nothing a farmer does
leaves the phone:

- **Voice chat:** the questions have scripted answers, spoken from pre-recorded
  clips. The mic does not record; each tap "hears" the next sample question.
- **Sell Smart and the price alerts:** mandi prices, price history and
  distances are sample data.
- **Village Pool:** the pools, farmers, buyer offers, mandi prices and buyer
  counts are sample data. Joining a pool or starting a new one lasts until the
  app closes.
- **Crop Doctor:** every photo gets the same sample diagnosis. The spray dose
  shown must be checked with the local KVK before anyone uses it.
- **Soil and Crop Advisor:** the soil data covers a few sample districts and
  does not come from a soil test.
- **Scheme Finder:** the matching rules are simplified. A farmer should confirm
  eligibility at a Common Service Centre.
- **Sign in:** no message is sent. The code is always `1234`, and a farmer can
  continue as a guest.
- **Weather alerts:** sample data.

The language screen, Village Pool, Crop Doctor, Scheme Finder and Sign in
also say so on screen.

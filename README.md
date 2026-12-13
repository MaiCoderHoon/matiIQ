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

Run `flutter analyze` and `flutter test` before each commit. What is done and
what is left is in [Progress.md](Progress.md).

## Connect it to the backend

Start the [backend](https://github.com/MaiCoderHoon/matiIQ-backend), then give
the app its address:

```sh
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000
```

`10.0.2.2` is how the Android emulator reaches your computer. In a browser use
`http://127.0.0.1:8000`. For a released app, use the `https://` address of the
deployed server.

Every feature below then uses the server, except sign in. The mic records the
question and sends it to the server, and a leaf photo is sent there too. If the
server itself holds sample data, the app says so on screen.

## Languages

Hindi and English are fully supported and reviewed.

Odia, Bengali, Telugu and Marathi are **drafts**. They were translated without
a native speaker and have strings for the demo screens only: the language
screen, Home, Sell Smart, Scheme Finder and the voice chat. The language
screen marks them as drafts. Any text that is not translated, and every
scripted voice answer and audio clip, shows in English. A native speaker should
review them before anyone outside the demo sees them.

The draft languages rely on the fonts already on the phone. They are not
bundled, so a phone without Odia, Bengali or Telugu fonts may show blanks for
those scripts.

## Demo mode

Without an address the app runs in **demo mode**. Nothing is live, and nothing a
farmer does leaves the phone:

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

# Progress: app

Last updated: 15 December 2026. Please update this file with every change you push.

## Where we are

The app has two modes. **Demo mode** is unchanged and is still the default.
**Connected mode** uses the
[backend](https://github.com/MaiCoderHoon/matiIQ-backend) for every feature. See
[README.md](README.md) for how to start each.

| Feature | Demo mode | Connected mode |
| --- | --- | --- |
| Home weather and price | sample | live weather, prices from the server |
| Voice chat | scripted | records the question, reads the answer aloud |
| Sell Smart | sample | from the server |
| Village Pool | on this phone only | shared by everyone, refreshed every minute |
| Crop Doctor | one fixed result | checks the real photo |
| Soil, Schemes, Alerts | sample | from the server |
| Sign in | code is always 1234 | same: **not built yet** |

Also new:

- Crop Doctor can now say brown spot, leaf blight, healthy or "not clear", and
  shows a spray only where the server has one.
- Clear messages for no internet, a blocked microphone and an unheard question.
  Home recovers by itself when the connection returns.
- In a draft language, an answer that comes back in English is read aloud in
  English.
- Screens say when the server is showing sample data.
- Android now asks for internet and microphone access. Without the internet
  permission, a release build could not have reached any server.

## What the team needs to do

1. Set up the backend's keys and database. Its `Progress.md` has the list. Until
   then voice and Crop Doctor show "not working right now" in connected mode.
2. **Have a native Hindi speaker read the new lines** in
   `app/lib/l10n/app_hi.arb` (about 35, plus `chatNoVoice`, `chatTryAgain`,
   `chatOpenSettings` and `micTapToStop`). The same lines in the four draft
   languages need a native review too.
3. Build real sign in.
4. Try it on a real phone: speak in Hindi, listen to the answer, take a leaf
   photo. The emulator's microphone only records silence.
5. Try it on an iPhone. The permission texts are in place, but nothing has been
   built or run on iOS.

## Good to know

- Give farmers a build with an `https://` server only. Plain `http://` works for
  testing, but sends questions and photos unencrypted.
- The Soil Advisor still ranks crops on the phone. The server's
  `GET /soil/advice` uses the same rules and adds the forecast, and the voice chat
  already uses it. A test checks that the two agree.
- While the mic records, the screen shows how long it has run, out of the 20
  seconds allowed, with a "Tap to stop" hint. After a "not heard" answer there is a
  "Try again" button that records again; typing stays available. If the microphone
  is blocked, the answer has an "Open settings" button for the phone's settings
  page. That button uses `permission_handler` 12: version 13 does not build on
  Android with the current Gradle setup. Demo mode records nothing, so it shows
  none of this.
- Spoken answers in connected mode ask the server for audio first
  (`POST /chat/speak`, with `text` and `language`, audio in the reply) and play
  it. If the server has no audio (404, 501, 503, no connection, a slow reply or a
  reply that is not audio), the phone's own voice reads it instead. If neither can
  speak the language, the answer stays as text and one line names the language
  that had no voice. Demo mode
  uses the phone's voice only. The server side of `/chat/speak` is not built yet,
  so until it is, connected mode behaves like demo mode here.
- **Windows desktop builds now need `nuget.exe`**, for the speech plugin:
  `winget install Microsoft.NuGet`, then open a new terminal. Android and web
  builds don't need it.
- `app/test/fixtures/backend` holds real answers from the server. If someone
  changes the server in a way the app can't read, a test fails.

## Checked on 13 December 2026

- `flutter analyze` is clean and all 726 tests pass, on top of `main` with the
  four draft languages.
- Debug and release builds were used on an Android emulator against the backend,
  in English, Hindi and Odia, including with the server switched off.
- The web build opens and reaches the server.
- Not checked: real AI answers, a real phone, iOS and the Windows build.

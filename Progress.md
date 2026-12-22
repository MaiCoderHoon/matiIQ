# Progress: app

Last updated: 21 December 2026. Please update this file with every change you push.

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

## Farmer income screens (16 December 2026)

Sell Smart, Village Pool and Crop Doctor now show the money a farmer takes home.
All of it works in demo mode with sample data, and reads the server's answer when
it sends one.

- **Take-home breakdown.** Each way to sell shows price, transport, storage, fees
  and what is left per quintal. A lot picker (5, 10 or 20 quintals) shows the
  total for the lot. For paddy there is a government procurement row at the 2026-27
  minimum support price (Rs 2,441), with a note that the farmer registers first
  and the money can take a few days.
- **Price forecast.** Expected price a week ahead, a low to high range, and a
  "wait" or "sell now" line. The phone works it out from the last 30 days of
  prices unless the server sends its own. Waiting is advised only when the
  expected rise beats the cost of keeping the crop and the low end is not far
  below today's price.
- **Transport in a shared truck.** A pool shows what every farmer pays alone and
  in the truck, the saving, and whether any farmer would pay more than going
  alone. The truck is split by weight as if it were full, so a share never rises
  when more farmers join.
- **Crop Doctor confidence.** The result says "Confident", "Fairly sure" or "Not
  sure". When it is not sure, or cannot tell, there is no spray advice; the screen
  offers "Retake photo" and "Ask a KVK".
- **Farmer story.** Settings, "Farmer story": 10 quintals of paddy from the voice
  question to where to sell, the price outlook, the shared truck and the one thing
  to do. The question button opens the voice chat.
- **Offline.** With a server, the last prices, schemes and pools are kept on the
  phone and shown, marked as saved, when the connection is lost. Joining or
  starting a pool still needs the connection.

The storage, fees, procurement, forecast and truck numbers in demo mode are sample
values, not real market data.

**21 December 2026:** the backend now sends all of these (its branch
`feat/app-income-fields`). The saved server answers in
`app/test/fixtures/backend` are refreshed, and the contract tests check that the
server's take-home ranking, procurement row and forecast match the app's own, that
every pool has its truck costs, and that Crop Doctor's calibrated confidence lands
in "Confident", "Fairly sure" and "Not sure" with the KVK every time.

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

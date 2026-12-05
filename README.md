# 🤟 Sign Language AI (Prototype)

An Android prototype that watches your hand through the camera, recognizes hand shapes you have taught it, turns them into **English words**, builds a sentence, and **speaks it aloud**.

> ⚠️ **This is not a complete Indian Sign Language (ISL) translator.**
> It only recognizes the signs you record yourself. The sample shapes are placeholders and have **not** been verified against ISL.

---

## 💡 How it works

```
📷 Camera → ✋ MediaPipe hand landmarks → 🧠 match against your taught signs
        → 🔤 words → 🌐 backend builds a sentence → 🔊 text-to-speech
```

1. **Hand detection:** MediaPipe finds 21 points on your hand, on the phone.
2. **Teaching:** you record a few samples per word. Samples are stored on the device.
3. **Matching:** hand shapes are compared using distances between points, divided by palm size, so size and position don't matter.
4. **Sentence:** the word list goes to the Node.js backend. Gemini can polish it, and a validator rejects any output that adds or changes words.
5. **Speech:** the phone's built-in voice reads the sentence in English.

Only short word lists are sent to the backend. Camera frames never leave the phone.

---

## 🧰 Tech stack (all free to use)

| Part | Technology |
|---|---|
| 📱 App | Flutter + Dart (Android only) |
| 📷 Camera | `camera` |
| ✋ Hand tracking | `hand_landmarker` (MediaPipe) |
| 🔊 Speech | `flutter_tts` (on-device voice) |
| 💾 Storage | `shared_preferences` |
| 🧭 Navigation / state | `go_router`, `flutter_riverpod` |
| 🖥️ Backend | Node.js + Express |
| 🤖 AI (optional) | Google Gemini API, free tier |
| 🔁 Future AI | OpenAI (stub only, not implemented) |

---

## 📊 Status

| Feature | Status |
|---|---|
| 🌊 Splash screen | ✅ Working |
| ✋ Camera and hand detection | ✅ Working (tested on emulator webcam) |
| 🎓 Teach signs (record samples) | ✅ Working |
| 🎯 Sign matching | ✅ Working, thresholds are first guesses |
| 🖥️ Backend `/sentence` with fallback | ✅ Working (returns a plain sentence without an API key) |
| 📝 Result screen (edit, copy, speak) | 🧪 Written, not yet tested |
| 🏠 Home with recent translations | 🧪 Written, not yet tested |
| 🕘 History with replay | 🧪 Written, not yet tested |
| ⚙️ Settings (speech speed, auto-speak) | 🧪 Written, not yet tested |
| 🤖 Gemini-written sentences | 🧪 Needs a free API key, untested |
| 📱 Testing on a real phone | ❌ Not done |
| 🤟 Verified ISL vocabulary | ❌ Not done |
| 🔄 Skeleton overlay rotation | ⚠️ Looked turned on the emulator, unverified |
| 👋 Moving signs | ❌ Not supported (still shapes only) |
| 🌗 Light theme, 🍎 iOS, OpenAI | ❌ Out of scope |

---

## 📁 Project structure

```
KOE/
├── mobile/            📱 Flutter app
│   └── lib/
│       ├── core/      theme, router, services (api, tts, history, settings)
│       ├── shared/    reusable widgets (reserved)
│       └── features/  splash, home, recognition, translation, history, settings
├── backend/           🖥️ Node.js API
│   └── src/           config, routes, controllers, services/ai, middleware
├── docs/              📚 PROJECT_CONTEXT.md, PROGRESS.md
└── README.md
```

---

## 🚀 Run it locally

**Requirements:** Flutter (stable), Node.js 20+, Android Studio emulator or an Android phone.

### 🖥️ 1. Backend

```bash
cd backend
npm install
cp .env.example .env     # on Windows: Copy-Item .env.example .env
npm run dev
```

Runs on `http://localhost:3000`. The Gemini key is **optional**. Without it, the backend returns a basic rule-based sentence.

### 📱 2. App

```bash
cd mobile
flutter pub get
flutter run
```

### 🧪 3. Try it

1. Tap **Start Translation** and allow the camera.
2. Tap **Teach signs** and record about 5 samples per word.
3. Show your signs. Recognized words appear in the box.
4. Tap **Translate**, then **Speak**.

### 🔌 Backend address

| Where you run | Base URL (`mobile/lib/core/services/api_service.dart`) |
|---|---|
| Android emulator | `http://10.0.2.2:3000` (default) |
| Real phone over USB | `http://localhost:3000`, after running `adb reverse tcp:3000 tcp:3000` |

---

## 🤟 Sample sign set (placeholders)

These are placeholder hand shapes chosen to look very different from each other. They are **not verified ISL signs**.

| Word | Hand shape |
|---|---|
| I | Open palm, fingers spread |
| YOU | Index finger up |
| WANT | Fist |
| WATER | Thumbs up |
| HELP | Peace sign |

To use real signs, change `teachWords` in `teach_sheet.dart` and re-record the samples. No other code changes are needed.

---

## 🔐 Security notes

- 🔑 API keys live **only** in `backend/.env`, which is git-ignored. Never commit it.
- 🛡️ `usesCleartextTraffic` is enabled in `AndroidManifest.xml` for **local development only**. Remove it before any release.
- 🚫 The AI validator rejects sentences that add or drop words, and the app falls back to a plain sentence.

---

## ⚠️ Known limitations

- Android only, because `hand_landmarker` supports Android.
- Recognizes only still hand shapes you taught it, and accuracy depends on who recorded the samples.
- Hand landmarks do not capture facial expressions or body movement, which carry meaning in real ISL.
- The matching threshold (`maxDistance` in `sign_matcher.dart`) is a first guess and needs tuning on a real device.
- Free-tier Gemini limits may apply. Check Google's terms before relying on it.

---

## 🗺️ Next steps

1. 🧪 Test the Result, History, Settings and Home screens.
2. 📱 Test on a real Android phone.
3. 🤟 Replace placeholders with verified ISL signs, checked by a signer.
4. 🎚️ Tune matching thresholds with real distance data.
5. 🤖 Add a free Gemini key and test AI-written sentences.

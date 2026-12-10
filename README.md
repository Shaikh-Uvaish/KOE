# 🤟 Sign Language AI (Prototype)

An Android prototype that works as a **hand-shape fingerspelling keyboard**. You teach it your own hand shape for each letter **A-Z**. It then watches your hand through the camera, types the letters you show, builds **English words**, turns them into a sentence, and **speaks it aloud**.

> ⚠️ **This is not an Indian Sign Language (ISL) translator, and it cannot detect moving or two-handed signs.**
> It recognizes only **still, one-handed hand shapes** that you record yourself. Do not rely on it for real communication, especially in medical or emergency situations.

---

## 💡 How it works

```
📷 Camera → ✋ MediaPipe hand landmarks → 🧠 match against your taught letters
        → 🔤 letters → words → 🌐 backend builds a sentence → 🔊 text-to-speech
```

1. **Hand detection:** MediaPipe finds 21 points on your hand, on the phone.
2. **Teaching:** open **Teach**, tap a letter, and hold its hand shape in view. It records 5 samples per tap. Samples are stored on the device.
3. **Matching:** hand shapes are compared using distances between landmarks, divided by palm size, so hand size and position don't matter. A letter is added after the shape is held for about half a second.
4. **Typing:** tap **Start word**, show letters one at a time, use **Space** between words, and tap **Complete word** when done.
5. **Sentence:** the completed words go to the Node.js backend. Gemini (optional) can polish the sentence, and a validator rejects any output that adds or changes words. If the backend is off, the app builds a plain sentence itself.
6. **Speech:** the phone's built-in voice reads the sentence in English.

Only the typed words are sent to the backend. Camera frames never leave the phone.

---

## 🧰 Tech stack (all free to use)

| Part | Technology |
|---|---|
| 📱 App | Flutter + Dart (**Android only**) |
| 📷 Camera | `camera` |
| ✋ Hand tracking | `hand_landmarker` (MediaPipe, MIT license) |
| 🔊 Speech | `flutter_tts` (on-device voice) |
| 💾 Storage | `shared_preferences` (on the phone) |
| 🧭 Navigation / state | `go_router`, `flutter_riverpod` |
| 🖥️ Backend | Node.js + Express |
| 🤖 AI (optional) | Google Gemini API, free tier |
| 🔁 Future AI | OpenAI (empty stub only, not implemented, and it is paid) |

There is **no database**. Letter samples, history and settings are stored on the phone. The backend keeps no data.

---

## 📊 Status

✅ = seen working · 🧪 = written, not yet confirmed · ❌ = not done

| Feature | Status |
|---|---|
| 🌊 Splash screen | ✅ Working |
| ✋ Camera and hand detection | ✅ Working (emulator webcam) |
| 🖥️ Backend `/sentence` with fallback | ✅ Working (plain sentence without a key) |
| 🔤 Teach letters A-Z | 🧪 Written, not yet confirmed |
| ▶️ Start word / Space / Complete word | 🧪 Written, not yet confirmed |
| 🎯 Letter matching | 🧪 Written (the earlier word-matching version worked) |
| 📝 Result screen (edit, copy, speak) | 🧪 Written, not yet confirmed |
| 🏠 Home with recent translations | 🧪 Written, not yet confirmed |
| 🕘 History with replay | 🧪 Written, not yet confirmed |
| ⚙️ Settings (speech speed, auto-speak) | 🧪 Written, not yet confirmed |
| 🔊 Speech | ❌ Silent on the emulator, cause unknown (see below) |
| 🔄 Skeleton overlay alignment | ⚠️ Looked rotated on the emulator, debug buttons added |
| 🤖 Gemini-written sentences | 🧪 Needs a free API key, untested |
| 📱 Testing on a real phone | ❌ Not done |
| 🤟 Real sign-language alphabet or ISL | ❌ Not done |
| 👋 Moving or two-handed signs | ❌ Not supported |
| 🌗 Light theme, 🍎 iOS, OpenAI | ❌ Out of scope |

---

## 📁 Project structure

```
KOE/
├── mobile/            📱 Flutter app
│   └── lib/
│       ├── core/      theme, router, services (api, tts, history, settings)
│       ├── shared/    reusable widgets (reserved, empty)
│       └── features/  splash, home, recognition, translation, history, settings
├── backend/           🖥️ Node.js API
│   └── src/           config, routes, controllers, services/ai, middleware
├── docs/              📚 PROJECT_CONTEXT.md, PROGRESS.md
└── README.md
```

---

## 🚀 Run it locally

**Requirements:** Flutter (stable), Node.js 20+, Android Studio, and an Android emulator or phone.

### 🖥️ 1. Backend (optional)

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
2. Tap **Teach**, tap a letter, and hold its hand shape in view. Repeat about twice per letter for 10 samples. A mint border means 5 or more.
3. Close the panel, tap **Start word**, and show letters one at a time.
4. Use **Space** between words, then **Complete word**.
5. Tap **Translate**, then **Speak**.

Start small: teach only A to E, then spell a short word.

### 🔌 Backend address

| Where you run | Base URL (`mobile/lib/core/services/api_service.dart`) |
|---|---|
| Android emulator | `http://10.0.2.2:3000` (default) |
| Real phone over USB | `http://localhost:3000`, after running `adb reverse tcp:3000 tcp:3000` |

### 🎥 Emulator with your webcam

```powershell
& "$env:LOCALAPPDATA\Android\Sdk\emulator\emulator.exe" -avd YOUR_EMULATOR_ID -camera-front webcam0
```

---

## 🔤 How letters work

You choose the hand shape for each letter. The shapes are **whatever you teach**, and they are not verified sign-language letters. For best results:

- Use **one-handed, still** shapes that look clearly different from each other.
- Move your hand slightly while a letter is recording, and record about 10 samples per letter.
- Watch the grey `closest ... distance` line on the live screen. If two letters keep swapping, record more samples or change one shape.
- To type a double letter (the LL in HELLO), lower your hand for a second between them.

---

## 🔐 Security notes

- 🔑 API keys live **only** in `backend/.env`, which is git-ignored. Never commit it. Check `git status` before pushing.
- 🛡️ `usesCleartextTraffic` is enabled in `AndroidManifest.xml` for **local development only**. Remove it before any release.
- 🚫 The AI validator rejects sentences that add or drop words, and the app falls back to a plain sentence.

---

## ⚠️ Known limitations

- **Android only**, because `hand_landmarker` supports Android.
- **One hand, still shapes only.** Letters from a two-handed or moving alphabet chart will not work, and neither will letters that differ mainly by hand direction (the matcher ignores rotation).
- Hand landmarks do not capture facial expressions or body movement, which carry meaning in real sign languages.
- Accuracy is untested with other people. Samples recorded by one person may not work for another.
- The matching threshold (`maxDistance` in `sign_matcher.dart`) is a first guess and needs tuning.
- On the emulator, the skeleton overlay can look rotated, and speech can be silent (no speech engine). A real phone usually fixes both.
- Emulator storage can fill up (`INSTALL_FAILED_INSUFFICIENT_STORAGE`). Wipe the emulator's data or use a real phone.
- Free-tier Gemini limits and terms may apply. Check Google's terms before relying on it.

---

## 🗺️ Next steps

1. 🧪 Confirm the Teach, Start word, Complete word, Translate and Result flow end to end.
2. 🔊 Diagnose speech (the `TTS ...` log lines), or test on a real phone.
3. 📱 Test on a real Android phone.
4. 🎚️ Tune the matching threshold with real distance data.
5. 🤖 Add a free Gemini key and test AI-written sentences.

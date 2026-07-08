# MindJournal AI — Journal to Mental Health Insights Generator


🔗 **GitHub Repository:** [github.com/Divya408/journal-mood-ai-app](https://github.com/Divya408/journal-mood-ai-app)

A Flutter + Node.js third year engineering project that lets users journal
their thoughts and receive AI-assisted mood analysis, recommendations,
motivational quotes, and wellness suggestions — with full offline fallback
so it always works, even without an OpenAI key or internet connection.

---

## Tech Stack

- **Frontend:** Flutter (Material 3, Provider, Hive local storage, fl_chart, google_fonts, flutter_animate, glassmorphism)
- **Backend:** Node.js + Express
- **AI:** OpenAI API (optional) with automatic local rule-based fallback
- **Storage:** Hive (on-device, no external database required)

---

## Setup

### 1. One-time step — generate native platform folders

This zip ships the complete Flutter **source** (`lib/`, `pubspec.yaml`,
assets folders) but intentionally does **not** include the generated native
`android/`, `ios/`, `web/`, `windows/` project folders. Those folders are
tied to the exact Flutter/Android SDK/Xcode versions on your machine, and
shipping stale or hand-written copies is far more likely to break your
build than to help. Generate them fresh with your own installed Flutter SDK:

```bash
cd journal_mood_ai_app
flutter create .
```

This safely fills in the missing platform folders **without** touching your
existing `lib/`, `pubspec.yaml`, or assets.

### 2. Install Flutter dependencies

```bash
flutter pub get
```

### 3. Install and run the backend

```bash
cd backend
npm install
cp .env.example .env
# Optional: open .env and paste your OPENAI_API_KEY to enable real AI analysis.
# Leave it blank to use the built-in local mood detector — the app works either way.
npm start
```

The backend runs at `http://localhost:5000`.

### 4. Run the Flutter app

```bash
cd ..
flutter run
```

- On an **Android emulator**, the app is pre-configured to reach the backend
  at `10.0.2.2:5000` (the emulator's alias for your machine's localhost) —
  see `lib/services/api_service.dart`.
- On a **physical device**, iOS simulator, or web, change `baseUrl` in
  `lib/services/api_service.dart` to your machine's LAN IP or deployed
  backend URL.
- If the backend isn't running at all, the app automatically uses its
  **on-device** mood detector, so it still fully works for a demo.

---

## Project Structure

```
journal_mood_ai_app/
  lib/
    models/          # JournalEntry, MoodResult
    providers/        # AuthProvider, JournalProvider, ThemeProvider
    database/          # Hive box setup
    services/          # ApiService, local MoodDetectorService, QuoteService
    screens/           # Splash, Login, Signup, Home, History, Trends, Wellness, Settings
    widgets/            # GlassCard, GradientBackground, MoodResultCard, JournalEntryTile
    utils/              # Theme, constants
    main.dart
  assets/
    images/  animations/  fonts/   # empty — see note below
  backend/
    index.js
    routes/analyze.js, history.js
    controllers/analyzeController.js, historyController.js
    services/openaiService.js, localMoodService.js, storageService.js
    package.json
    .env.example
```

## Note on assets

The `assets/images`, `assets/animations`, and `assets/fonts` folders are
present but empty. Every screen is built with Flutter's own widgets
(gradients, icons, `google_fonts`, custom animated containers) so the app
looks polished and **compiles with zero missing-asset errors** out of the
box. If you'd like to drop in your own Lottie JSON files or background
images later, just add them to those folders and reference them in the
relevant widget — the folders are already wired into `pubspec.yaml`.

## API Endpoints (Backend)

| Method | Route              | Description                          |
|--------|---------------------|--------------------------------------|
| POST   | `/api/analyze`       | Analyze journal text → mood result   |
| POST   | `/api/save`          | Save a journal entry                 |
| GET    | `/api/history`       | Fetch all saved entries              |
| PUT    | `/api/update/:id`    | Update an existing entry              |
| DELETE | `/api/delete/:id`    | Delete an entry                       |

Note: the Flutter app's primary data store is **Hive**, on-device — the
backend history/save/update/delete endpoints are provided as a complete,
working reference implementation (e.g. if you want to add a shared/cloud
history later), and `/api/analyze` is the one actively called by the app.

## Supported Moods

Happy · Sad · Angry · Anxious · Calm · Fear · Stress · Excited · Hopeful · Lonely · Neutral

## License

Built for academic/third-year project use.

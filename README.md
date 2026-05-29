# 🌟 Al-Quran Player
### *A Premium Spiritual Audio Streaming Application*

Al-Quran Player is a high-fidelity, beautifully crafted mobile audio player built with **Flutter**, **GetX**, and **just_audio**. It streams high-quality recitations of the 114 Surahs from the Holy Quran, featuring a premium design inspired by modern streaming apps like Spotify, blended with elegant Islamic art style elements.

---

## 🎨 Visual Design & Theme System

The user interface follows a **Midnight Emerald & Royal Gold** dark-themed palette, tailored specifically to convey a premium, serene, and modern spiritual experience:

*   **Background & Splash:** Linear gradient blending from deep space navy-black (`#070B0E`) to deep forest emerald black (`#0A1F17`). Includes a native splash screen (`splash.png`) fully configured with a deep emerald backdrop (`#02170f`) and a premium custom launcher icon (`app.png`).
*   **Primary Highlights:** Vibrant Emerald Green (`#00B074`) representing life and peace.
*   **Accents:** Royal Gold (`#D4AF37`) representing divinity, quality, and precision.
*   **Glassmorphic Cards:** Translucent containers (`#1F352E` at `12%` opacity) with delicate emerald borders (`#2B00B074`) and soft shadows, making the interface feel multi-dimensional and alive.
*   **Clean UI Layout:** Surah list items have been refined to omit the Arabic script for a clean, minimalist typography, showing English titles, translations, and metadata.

---

## 🏗️ Architectural Design (Clean Architecture + GetX)

The application is structured following strict **Clean Architecture** guidelines combined with the **GetX Pattern** to ensure complete separation of concerns, easy testability, and clean readability:

```
lib/
├── app/
│   ├── data/
│   │   ├── models/            # Domain Entities: JSON Parsing & Data Formats
│   │   │   ├── surah_model.dart
│   │   │   └── edition_model.dart
│   │   ├── providers/         # Network Client: Dio integrations & Error mapping
│   │   │   └── quran_api_provider.dart
│   │   ├── repositories/      # Repository Layer: Mediatess API queries & Caching
│   │   │   └── quran_repository.dart
│   │   └── services/          # Service Layer: Audio controller wrapping just_audio
│   │       └── audio_service.dart
│   ├── modules/
│   │   ├── home/              # Main Screen Module
│   │   │   ├── bindings/      # Dependency injection bindings
│   │   │   │   └── home_binding.dart
│   │   │   ├── controllers/   # Presentation Logic: Search & Event handling
│   │   │   │   └── home_controller.dart
│   │   │   └── views/         # Screen layout & Custom premium components
│   │   │       ├── home_view.dart
│   │   │       └── widgets/
│   │   │           ├── mini_player.dart
│   │   │           ├── player_bottom_sheet.dart
│   │   │           ├── qari_selector.dart
│   │   │           └── surah_list_item.dart
│   │   └── routes/            # Routes & Pages routing tables
│   │       ├── app_pages.dart
│   │       └── app_routes.dart
│   └── theme/                 # Branding Styles, Gradients & Colors
│       └── app_theme.dart
└── main.dart                  # Application entry point
```

### Separation of Concerns:
1.  **Data Layer:** `QuranApiProvider` makes REST queries to the `api.alquran.cloud` API using background isolates (`compute`) to prevent main-thread UI lag. `QuranRepository` acts as a single point of truth, combining in-memory caching with **GetStorage persistent local caching** to save downloaded data. This ensures instant app loads on subsequent startups without any network loading delays.
2.  **Service Layer:** `AudioService` is an app-wide `GetxService` wrapping `just_audio`. It handles the raw player instance, buffering states, duration tracking, repeat/shuffle logic, and URL formatting.
3.  **Presentation Layer:** `HomeController` manages search filters and handles button events. `HomeView` and its widgets construct the visual interface.

---

## ✨ Features & UX Micro-optimizations

### 1. Advanced Local Search (Debounced)
Allowing users to search for tracks (**Title**) or singers (**Artist**) easily. The search features a **300ms debounce worker** to optimize UI performance, searching across:
*   English Surah Name / Title (e.g., *Al-Fatiha*)
*   English Meaning Translation (e.g., *The Opening*)
*   Surah Index Number (e.g., *1*)
*   Qari's English/Arabic names & Identifiers.

### 2. Tab Navigation & Intuitive Terminology
The interface uses intuitive, user-friendly music app terminology:
*   **Title Tab:** Displays the 114 Surahs (Quran) with clear playback states.
*   **Artist Tab:** Displays the list of available Reciters (Qaris) to customize your audio experience.

### 3. Shimmer Skeleton Loading
We've replaced standard spinner indicators with custom **Shimmer Skeleton Cards** during initial app loading. This mimics modern high-end applications, giving users a smooth, high-fidelity experience from the very first frame.

### 4. Seamless Reciter (Qari) Hot-switching
When playing a Surah, users can change the active reciter (Qari) at any time. The app captures the current duration, pauses, loads the new reciter's URL, seeks to the exact millisecond, and resumes playing seamlessly.

### 5. Playback Speed & Time Stretching
Custom playback speeds tailored for study and memorization:
*   Includes **0.5x, 0.75x, Normal, 1.25x, 1.5x, and 2.0x** speeds.
*   Enables time-stretching without modifying the pitch of the holy recitation.

### 6. Tactile Volume Controller
Allows precise, responsive volume adjustments directly within the fullscreen player sheet, separate from system hardware volume buttons.

### 7. Interactive Pulsing Visualizer Mandala
The center of the full player sheet displays a series of layered geometric shapes representing an Islamic mandala pattern. When audio is active, the mandala slowly rotates and **pulses (scales up and down) in sync with the audio state**, providing a gorgeous visual wow factor.

### 8. Animated Soundwave Tracking
Surah list items display a small trailing play button. When the item is active and playing, it morphs into a **4-bar animated soundwave** that scales heights continuously, mimicking real-time active audio frequencies.

### 9. Full Playback Controller Suite
*   **Seeking:** Smooth interactive slider linked to positions.
*   **Controls:** Tactical gold Play/Pause button, Skip Previous, Skip Next, Shuffle Queue, and Repeat/Loop modes.
*   **Offline/Error State:** Elegant warning card with a tactile "Try Again" reload action.

---

## 🧪 Testing Strategy

The project features a comprehensive set of unit and repository tests inside the `test/` directory to ensure high stability:

1.  **Model Verification:** Validates standard and edge-case JSON serialization/deserialization for both `SurahModel` and `EditionModel`.
2.  **Local Caching Verification:** Validates that `QuranRepository` correctly caches API queries in local persistent storage, avoiding duplicate network hits.
3.  **Debounced Search Algorithm Verification:** Simulates live searches on both Surahs and Qaris and ensures the correct matches are filtered dynamically.

To execute tests:
```bash
flutter test
```

---

## 🚀 Getting Started

### Prerequisites
*   Flutter SDK (v3.10.x or newer)
*   Dart SDK (v3.x)

### Installation & Run
1.  Clone this repository to your local workspace.
2.  Install dependencies:
    ```bash
    flutter pub get
    ```
3.  Generate the **App Launcher Icons** and **Native Splash Screen** assets:
    ```bash
    dart run flutter_launcher_icons
    dart run flutter_native_splash:create
    ```
4.  Launch the application on an emulator or physical device:
    ```bash
    flutter run
    ```

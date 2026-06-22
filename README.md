# NCE – No Cheating Exams 🎓
### Flutter Mobile Application | University Graduation Project

---

## 🚀 Getting Started in VS Code

### Prerequisites
1. Install [Flutter SDK](https://flutter.dev/docs/get-started/install) (≥ 3.0.0)
2. Install [VS Code](https://code.visualstudio.com/)
3. Install VS Code extensions:
   - **Flutter** (Dart-Code.flutter)
   - **Dart** (Dart-Code.dart-code)

### Run the app
```bash
# 1. Open this folder in VS Code
code .

# 2. Install dependencies
flutter pub get

# 3. Connect a device or start an emulator, then run
flutter run

# OR press F5 in VS Code (uses .vscode/launch.json)
```

---

## 📁 Project Architecture

```
nce_app/
├── lib/
│   ├── main.dart
│   ├── core/
│   │   ├── constants/        # App-wide constants, enums, mock data
│   │   ├── models/           # Data models (Exam, Student, Monitor, Report…)
│   │   ├── routes/           # Named route registry (AppRoutes)
│   │   ├── theme/            # Colors, text styles, theme config
│   │   └── widgets/          # Reusable widgets (GradientBackground, NceButton…)
│   └── features/
│       ├── splash/           # Splash screen
│       ├── auth/             # Login screen (Student / Monitor / Dean)
│       ├── error/            # Login error screen
│       ├── dashboard/        # Student dashboard
│       ├── exam/             # Exam instructions + full exam interface
│       ├── warnings/         # Warning banner + exam terminated screen
│       ├── results/          # Exam degree / results screen
│       ├── monitor/          # Monitor dashboard, violation log, reports
│       └── dean/             # Dean dashboard, course + exam type selection, reports
├── assets/
│   └── images/
│       └── logo.png          # ← Replace with the real PROCTOR.AI logo
├── test/
│   └── widget_test.dart
├── .vscode/
│   ├── launch.json           # Run configs (Debug + Release)
│   ├── settings.json         # Format on save, rulers, Dart settings
│   └── extensions.json       # Recommended extensions
├── pubspec.yaml
└── analysis_options.yaml
```

---

## 🗺️ Role-Based Navigation

```
Login
├── Student  → Student Dashboard → Exam Instructions → Exam
│                                                    ↘ Results Screen
│                                                    ↘ Exam Terminated (3 warnings)
├── Monitor  → Monitor Dashboard → Violation Log (Live) → Get Report
│                                                       → Total / Normal / Suspicious
│                                                       → Warning Detail Timeline
└── Dean     → Dean Dashboard (Choose Course)
                   └── Choose Test (Quiz / Midterm / Final)
                           └── Report Overview
                                   → Total / Normal / Suspicious
                                   → Warning Detail Timeline
```

---

## 📦 Dependencies

| Package | Version | Purpose |
|---|---|---|
| `google_fonts` | ^6.2.1 | Rajdhani + Inter typography |

---

## 🖼️ Logo Asset

Replace the placeholder logo at:
```
assets/images/logo.png
```
With the real **PROCTOR.AI** circular logo image.

---

## 🔌 Backend Integration Points

| Feature | File | How to connect |
|---|---|---|
| Login auth | `login_screen.dart` | Replace `MockCredentials.validate()` with API call |
| Exam questions | `question_model.dart` | Replace `MockExamQuestions.questions` with API response |
| Warning trigger | `exam_screen.dart` | Call `_triggerWarning()` from method channel / WebSocket |
| Violation feed | `violation_log_screen.dart` | Replace `_entries` with `Stream<List<ViolationEntry>>` |
| Student results | `results_screen.dart` | Pass real answers map from backend |
| Report data | `report_model.dart` | Replace `MockReportData.report` with API response |

---

## 🎨 Design System

| Token | Value |
|---|---|
| Primary gradient | `#1A5F6A → #2E9B9B → #F0F4F4` (top-left → bottom-right) |
| Brand color | `#2E9B9B` teal |
| Dark accent | `#1A5F6A` dark teal |
| Heading font | **Rajdhani** (Google Fonts) |
| Body font | **Inter** (Google Fonts) |
| Card radius | `16–22px` |
| Button radius | `30px` pill |

---

*Built with Flutter · NCE University Project · 2025*

<div align="center">

<img src="assets/readme-banner.svg" alt="Questie — A To-Do List That Grows with You" width="100%">

<br>

<p>
  <strong>A student-focused productivity app with a little companion energy.</strong>
  <br>
  Organize academic tasks, take on group quests, and watch your virtual pet grow as you make progress.
</p>

<p>
  <img src="https://img.shields.io/badge/BUILT_WITH-Flutter-705CB6?style=for-the-badge&logo=flutter&logoColor=white" alt="Built with Flutter">
  <img src="https://img.shields.io/badge/LANGUAGE-Dart-54285E?style=for-the-badge&logo=dart&logoColor=white" alt="Dart">
  <img src="https://img.shields.io/badge/BACKEND-Supabase-B57AC0?style=for-the-badge&logo=supabase&logoColor=white" alt="Supabase">
  <img src="https://img.shields.io/badge/PROJECT-Student%20Project-EDE7F8?style=for-the-badge" alt="Student project">
</p>

<p>
  <a href="#about">About</a> ·
  <a href="#highlights">Highlights</a> ·
  <a href="#tech-stack">Tech Stack</a> ·
  <a href="#getting-started">Getting Started</a> ·
  <a href="#project-structure">Structure</a>
</p>

</div>

---

## About

**Questie** is a gamified mobile to-do list and group task tracker for students. It brings academic organization and virtual-pet progression into one experience: manage subjects, keep track of exams and group work, and earn experience for your companion as you complete tasks.

The idea is simple: productivity should feel less like an endless checklist and more like a series of small, achievable quests.

## Highlights

| ✦ | Feature | What it does |
|:--:|---|---|
| 📚 | **Academic organization** | Keep subjects, exams, and school responsibilities organized. |
| 🐾 | **Virtual pet progression** | Raise a virtual companion that gains EXP as you complete tasks. |
| ⭐ | **Experience & evolution** | Make progress visible through your companion's growth and evolution. |
| 👥 | **Group task tracking** | Keep collaborative work and shared responsibilities in view. |
| 🎯 | **Gamified to-do list** | Give everyday tasks a sense of progression and accomplishment. |

## Preview

> **App screenshots coming soon.** Add your screenshots to `assets/screenshots/` and replace this section with a visual walkthrough of the app.

<!-- Suggested layout once screenshots are ready:
<p align="center">
  <img src="assets/screenshots/home.png" width="24%" alt="Questie home screen">
  <img src="assets/screenshots/tasks.png" width="24%" alt="Questie tasks screen">
  <img src="assets/screenshots/pet.png" width="24%" alt="Questie pet screen">
  <img src="assets/screenshots/group-quests.png" width="24%" alt="Questie group quests screen">
</p>
-->

## Tech Stack

| Technology | Role |
|---|---|
| [Flutter](https://flutter.dev/) | Cross-platform app framework |
| [Dart](https://dart.dev/) | Application programming language |
| [Supabase](https://supabase.com/) | Backend services |
| `supabase_flutter` | Supabase integration for Flutter |
| `shared_preferences` | Local key-value preferences |
| `app_links` | App link and authentication redirect handling |
| `image_picker` | Image selection |

## Getting Started

### Prerequisites

Before running the project, make sure you have:

- Flutter SDK (compatible with the Dart SDK constraint in `pubspec.yaml`)
- Git
- Android Studio, VS Code, or another Flutter-compatible IDE
- A Supabase project

### 1. Clone the repository

```bash
git clone https://github.com/shinmieeeee/Questie.git
cd Questie
```

### 2. Install dependencies

```bash
flutter pub get
```

### 3. Configure Supabase

Questie uses Supabase for its backend services.

1. Open your Supabase project.
2. Go to **SQL Editor**.
3. Open `supabase/schema.sql` from this repository, paste its contents into the SQL Editor, and run it.
4. Copy your Supabase **Project URL** and **anon key**.
5. Add the credentials to `lib/config.dart`.

**Important:** Do not commit private credentials, service-role keys, or other secrets to a public repository.

### 4. Configure the authentication redirect

In your Supabase dashboard, open **Authentication → URL Configuration** and add:

```text
io.supabase.questie://login-callback/
```

Then configure the matching URL scheme in the platform files:

- **Android:** Add the required deep-link intent filter inside the `<activity>` in `android/app/src/main/AndroidManifest.xml`.
- **iOS:** Add a `CFBundleURLTypes` entry with the URL scheme `io.supabase.questie` in `ios/Runner/Info.plist`.

For the exact configuration snippet, see [`SETUP.md`](SETUP.md).

### 5. Run the app

```bash
flutter run
```

Choose a connected device or running emulator when prompted.

## Project Structure

```text
Questie/
├── android/             # Android platform configuration
├── assets/              # App assets
│   ├── icons/
│   └── images/
├── ios/                 # iOS platform configuration
├── lib/                 # Flutter application source
│   └── config.dart      # Supabase configuration
├── linux/               # Linux platform configuration
├── macos/               # macOS platform configuration
├── supabase/            # Supabase schema and setup
├── web/                 # Web platform configuration
├── windows/             # Windows platform configuration
├── SETUP.md             # Additional Supabase setup instructions
├── pubspec.yaml         # Dependencies and project metadata
└── README.md
```

## Development Notes

- Keep Supabase credentials out of version control.
- Run `flutter pub get` after changing dependencies.
- Test authentication redirects on the target platform.
- Keep screenshots and other project assets organized under `assets/`.

## Roadmap

The following are potential documentation and presentation improvements, not claims about already implemented functionality:

- [ ] Add an in-app screenshot gallery.
- [ ] Add a short demo of the task-to-EXP progression.
- [ ] Document the task and group-quest workflows.
- [ ] Add contribution guidelines and a license if the project needs them.

## Contributing

Suggestions, bug reports, and feedback are welcome. If you find an issue or have an idea that could improve Questie, open an issue in the repository with enough detail to reproduce or understand the suggestion.

## Project

**Questie** is a student-developed software project built around a simple belief: every small step counts.

<div align="center">

### Make progress. Complete quests. Grow together. ♡

<sub>Made with care for students, one quest at a time.</sub>

</div>

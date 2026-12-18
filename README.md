<div align="center">

<img src="assets/questie-banner.svg" alt="Questie — A To-Do List That Grows with You" width="100%">

<h3>A To-Do List That Grows with You.</h3>

<p><em>Make progress. Complete quests. Grow together.</em></p>

<p>
  <img src="https://img.shields.io/badge/Flutter-App-705CB6?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter">
  <img src="https://img.shields.io/badge/Dart-Language-54285E?style=for-the-badge&logo=dart&logoColor=white" alt="Dart">
  <img src="https://img.shields.io/badge/Supabase-Backend-B57AC0?style=for-the-badge&logo=supabase&logoColor=white" alt="Supabase">
  <img src="https://img.shields.io/badge/Platform-Mobile-EDE7F8?style=for-the-badge" alt="Mobile">
</p>

<p>
  <strong>Personal productivity meets cooperative quests.</strong><br>
  Organize responsibilities, grow a virtual companion, and work toward shared goals with your group.
</p>

</div>

---

## ✦ Overview

**Questie** is a gamified mobile productivity and collaboration application developed with Flutter and Dart. It combines personal task management with virtual companion progression, experience points, rewards, and group-based quests.

Users can organize responsibilities, subjects, schedules, and deadlines while raising a cat or dog companion that grows as they complete tasks. For collaborative work, users can create or join groups, assign cooperative tasks, monitor contributions, and help a shared group companion level up.

Questie's central idea is simple: productivity is more rewarding when progress is visible — and even better when it is shared.

## ✦ Core Features

### Personal productivity

- **Task management** — Create, edit, delete, and complete tasks.
- **Task details** — Organize tasks with a subject, deadline, priority, and notes.
- **Subject organization** — Group responsibilities by subject and monitor subject progress.
- **Calendar** — Review deadlines and scheduled responsibilities.
- **Daily Focus** — Keep track of daily priorities, task completion, overdue work, and upcoming deadlines.
- **Dashboard** — View companion level and XP, daily progress, overdue responsibilities, active group quests, and upcoming deadlines.

### Virtual companions

- **Choose your companion** — Select a cat or dog and give it a personalized name.
- **Earn experience** — Completing a personal task for the first time awards 40 XP and 10 coins.
- **Level up** — Every 500 XP advances the companion by one level.
- **Visual growth** — Companion sprites evolve across progression stages.
- **Dynamic mood** — Happy, idle, and sad states reflect task status and daily focus.
- **Achievements and titles** — Recognize individual milestones and accomplishments.

### Groups and cooperative quests

- **Create or join groups** — Collaborate using a group code.
- **Cooperative quests** — Create shared goals with assigned tasks, deadlines, and priorities.
- **Task assignments** — Make individual responsibilities clear to each group member.
- **Contribution monitoring** — Review assigned work, completion status, and overall group progress.
- **Shared companion** — Group activity contributes XP to a companion shared by members.
- **Group pet room** — Unlock and equip room decorations as the shared companion levels up.
- **Group titles** — Celebrate collective achievements and milestones.

### Personalization

- Choose **light**, **dark**, or **system** appearance.
- The selected appearance preference is stored locally.

## ✦ Reward System

Questie uses individual and group rewards to make progress tangible.

| Activity | Personal reward | Group reward |
|---|---:|---:|
| Complete a personal task for the first time | 40 XP + 10 coins | — |
| Complete your assigned group task | 40 XP + 10 coins | 40 XP |
| Complete an entire group quest | 30 coins to the acting user | 100 XP |
| Group companion levels up | — | One available room decoration is unlocked |

## ✦ Companion Progression

Each 500 XP advances a companion by one level. Its appearance changes as it grows.

| Level | Visual stage |
|---|---|
| 1–3 | Pup or Kitty |
| 4–7 | Puppies or Kitten |
| 8–9 | Dog and Cat |
| 10+ | Final visual stage with crown and cape |

The companion's mood also responds to productivity:

| Condition | Mood |
|---|---|
| An incomplete task or quest is overdue | Sad |
| No Daily Focus is set, or there are no tasks | Idle |
| Tasks are on track and Daily Focus is present | Happy |

## ✦ Group Pet Room

Every group has a shared companion and a shared room. When the group companion levels up, one room decoration is automatically unlocked. Members can equip or unequip decorations in predetermined positions.

Decorations are cosmetic rewards. The room system does not use a separate furniture currency or shop.

## ✦ Tech Stack

| Technology | Purpose |
|---|---|
| **Flutter** | Mobile application framework |
| **Dart** | Application programming language |
| **Supabase** | Backend services and data storage |
| **Supabase Auth** | User registration and authentication |
| **Shared Preferences** | Local storage for appearance preferences |

## ✦ Getting Started

### Prerequisites

- Flutter SDK
- Dart SDK compatible with the project's Flutter version
- Git
- Android Studio or Visual Studio Code
- A Supabase account and project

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

1. Create or open your Supabase project.
2. Open the **SQL Editor** in the Supabase dashboard.
3. Run the schema in `supabase/schema.sql`.
4. Copy the project's URL and anon/publishable key.
5. Configure the credentials in `lib/config.dart`.

> **Security note:** Never commit service-role keys, private credentials, or other secrets to a public repository. Use only the client-side key intended for the app, with appropriate Row Level Security policies enabled.

### 4. Configure authentication redirects

In Supabase, open **Authentication → URL Configuration** and add the redirect URI:

```text
io.supabase.questie://login-callback/
```

Ensure the matching deep-link scheme is configured for the target platform. Refer to [`SETUP.md`](SETUP.md) for the project's platform-specific setup instructions.

### 5. Run Questie

```bash
flutter run
```

Select a connected device or running emulator when prompted.

## ✦ Repository Structure

```text
Questie/
├── android/             # Android platform configuration
├── assets/              # Application assets
├── ios/                 # iOS platform configuration
├── lib/                 # Flutter and Dart source code
│   └── config.dart      # Supabase configuration
├── linux/               # Linux platform files
├── macos/               # macOS platform files
├── supabase/            # Database schema and backend setup
├── web/                 # Web platform files
├── windows/             # Windows platform files
├── SETUP.md             # Additional setup instructions
├── pubspec.yaml         # Dependencies and project metadata
└── README.md
```

## ✦ Application Screens

The project documentation identifies the following main screens:

1. Welcome
2. Login and registration
3. Companion selection
4. Home dashboard
5. Personal tasks and subject organization
6. Calendar and Daily Focus
7. Group management and cooperative quests
8. Group progress and shared pet room
9. Achievements and settings

> Add screenshots captured from the final running application here. The repository README should show the real Questie interface rather than illustrative or recreated screens.

<!--
Example once real screenshots are added:

<div align="center">
  <img src="assets/screenshots/home.png" width="24%" alt="Home dashboard">
  <img src="assets/screenshots/tasks.png" width="24%" alt="Personal tasks">
  <img src="assets/screenshots/companion.png" width="24%" alt="Virtual companion">
  <img src="assets/screenshots/group-room.png" width="24%" alt="Group pet room">
</div>
-->

## ✦ Project Scope

Questie focuses on personal task management, subject-based organization, calendar views, groups, virtual companions, achievements, and room decorations.

Advanced pet interactions, push notifications, and complex multiplayer gameplay are outside the current project scope.

## ✦ The Idea Behind Questie

A to-do list can tell you what needs to get done. Questie adds a companion to the journey.

Every completed task contributes to personal progress. Every cooperative quest helps a group move forward. Whether you're working independently or alongside friends, each small accomplishment becomes part of something that grows.

<div align="center">

### One task at a time. One quest at a time. ♡

<sub>Questie — A To-Do List That Grows with You.</sub>

</div>

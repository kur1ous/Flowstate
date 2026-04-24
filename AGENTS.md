# agents.md — Codex Build Spec for **Flow**

## Purpose
Build **Flow**, a polished Flutter **Android-first** focus timer app.

Core loop: the user completes focus sessions, and a vessel fills with water over the course of the day. The app should feel calm, rewarding, and reliable.

This file is an **execution spec for Codex**, not a brainstorm document. Optimize for:
- shipping a stable v1 quickly
- minimal dependencies
- clean architecture
- maintainable code
- a strong first-pass implementation

If there is any conflict between “nice to have” behavior and shipping a stable v1, choose the simpler, more reliable implementation.

---

## Product principles
- Core features must work offline.
- No ads.
- No analytics SDK.
- No account system.
- No manipulative upsells.
- No paywall on core focus functionality.
- The app should feel premium even in the free version.

---

## Execution rules for Codex
1. **Build in milestones. Do not implement everything at once.**
2. **Do not add packages beyond those listed here unless clearly justified.**
3. **Do not implement premium purchases in Milestone 1.** Stub them cleanly.
4. **Prefer simple, conventional Flutter patterns over clever abstractions.**
5. **Keep business logic out of widgets.**
6. **After each milestone:**
   - run `flutter analyze`
   - run `flutter test`
   - summarize changed files
7. **Do not leave TODO-only placeholders for core functionality.**
8. **If Android platform code is required, isolate it behind a service interface.**
9. **If a feature is risky or likely to stall implementation, defer it to a later milestone instead of half-building it.**
10. **Preserve a clean upgrade path for future premium features, but do not entangle v1 with monetization logic.**

---

## Milestones

### Milestone 1 — ship the core app
Implement only:
- focus timer
- start / pause / resume / abandon / complete flows
- vessel fill visualization
- local session history
- settings persistence
- dark mode
- onboarding

This milestone is the priority.

### Milestone 2 — improve polish
Implement:
- completion overlay
- weekly stats
- local notifications
- better motion polish

### Milestone 3 — Android strict mode enhancement
Implement:
- Android-only foreground app detection for strict mode
- platform channel integration
- session abandonment when user leaves Flow during strict sessions

### Milestone 4 — premium foundations
Implement:
- entitlement abstraction
- premium-only vessel styles
- export history as CSV
- billing integration
- home screen widget

Do not work on Milestones 2 to 4 until Milestone 1 is stable.

---

## Tech stack
| Concern | Choice |
|---|---|
| Framework | Flutter (stable channel) |
| Language | Dart |
| Target platform | Android first |
| Package name | `com.flow.focustimer` |
| State management | `flutter_riverpod` |
| Local persistence | `hive` + `hive_flutter` |
| Navigation | `go_router` |
| Notifications | `flutter_local_notifications` |
| Animations | built-in Flutter animations first; optional `flutter_animate` only if needed |
| Testing | `flutter_test` + `mocktail` |

### Platform targets
- `minSdkVersion 21`
- `targetSdkVersion 34`

### Explicitly excluded from v1
- Firebase
- remote sync
- ads SDKs
- analytics SDKs
- login / auth
- iOS / web support

---

## Architecture
Use **feature-first** structure with clear separation between presentation, domain logic, and persistence.

### Required architecture rules
- Widgets render UI only.
- Providers coordinate UI state and call repositories/services.
- Repositories own data persistence.
- Services wrap platform APIs, notifications, and lifecycle-sensitive operations.
- Aggregate values like vessel fill and today session count should be **derived**, not independently persisted.

### Recommended structure
```text
lib/
  main.dart
  app.dart
  core/
    theme/
      app_theme.dart
      app_colors.dart
    constants/
      app_constants.dart
    utils/
      date_utils.dart
      duration_utils.dart
    services/
      notification_service.dart
      lifecycle_service.dart
      focus_lock_service.dart      # stub in M1, real Android implementation in M3
  features/
    onboarding/
      presentation/
        onboarding_screen.dart
      application/
        onboarding_controller.dart
    session/
      presentation/
        session_screen.dart
        session_complete_overlay.dart
        widgets/
          timer_display.dart
          session_controls.dart
          progress_dots.dart
      application/
        session_controller.dart
        session_state.dart
      data/
        session_repository.dart
    vessel/
      presentation/
        vessel_widget.dart
        vessel_painter.dart
        droplet_overlay.dart
    history/
      presentation/
        history_screen.dart
        widgets/
          weekly_chart.dart
          session_list.dart
      application/
        history_controller.dart
        history_stats.dart
      data/
        history_repository.dart
    settings/
      presentation/
        settings_screen.dart
      application/
        settings_controller.dart
      data/
        settings_repository.dart
  models/
    session_model.dart
    settings_model.dart
    adapters/
      hive_adapters.dart
```

---

## Core data models

### SessionModel
Persist completed and abandoned sessions.

```dart
@HiveType(typeId: 0)
class SessionModel {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final DateTime startedAt;

  @HiveField(2)
  final int plannedDurationSeconds;

  @HiveField(3)
  final int actualDurationSeconds;

  @HiveField(4)
  final bool completed;

  @HiveField(5)
  final String label;
}
```

### SettingsModel
```dart
@HiveType(typeId: 1)
class SettingsModel {
  @HiveField(0)
  int sessionDurationMinutes;

  @HiveField(1)
  int sessionsPerVessel;

  @HiveField(2)
  bool strictMode;

  @HiveField(3)
  bool soundEnabled;

  @HiveField(4)
  String vesselStyle; // bowl | vase | cup

  @HiveField(5)
  bool notificationsEnabled;

  @HiveField(6)
  String? dailyReminderTime; // HH:mm

  @HiveField(7)
  bool onboardingComplete;
}
```

### Persistence rules
- Hive box names must be constants.
- Register Hive adapters in one dedicated place.
- Use local time for all “today” calculations.
- Do not persist `todaySessionCount`.
- Do not persist `vesselFillPct`.
- Derive daily progress from sessions completed on the current local date.

---

## State management
Use `flutter_riverpod` consistently.

### Rule
Use **Notifier / AsyncNotifier style providers only**. Do not mix provider styles unless there is a strong reason.

### Session state
```dart
enum SessionStatus {
  idle,
  running,
  paused,
  completed,
  abandoned,
}

class SessionState {
  final SessionStatus status;
  final int totalSeconds;
  final int remainingSeconds;
  final String label;
  final bool strictMode;
  final bool isBusy;

  // Derived display values can be exposed here for convenience,
  // but must be computed from source data.
  final int todayCompletedCount;
  final int sessionsPerVessel;
  final double vesselFillPct;
}
```

### Session rules
- A running session counts down once per second.
- A completed session is persisted with `completed = true`.
- An abandoned session is persisted with `completed = false` only if enough state exists to make it useful in history.
- `actualDurationSeconds` should reflect real focused time.
- The current session should survive rebuilds while the app remains alive.
- Midnight rollover should update derived daily progress cleanly.

---

## Strict mode semantics
This section is authoritative.

### In Milestone 1
Strict mode means:
- If the app goes to background during a running session, the session is immediately abandoned.
- The vessel should animate back to its pre-session fill state.
- No credit is awarded for the abandoned session.

Flexible mode means:
- If the app goes to background during a running session, pause the timer.
- Resume when the app returns to foreground.

### In Milestone 3
Enhance strict mode on Android:
- Detect when the user leaves `com.flow.focustimer` during a running strict session.
- Abandon the session.
- Post a notification: “You left Flow — session abandoned. Tap to restart.”

### Important
Do **not** use overlay / draw-over-apps permission.
Do **not** build app-blocking overlays.
The consequence is session abandonment, not aggressive device control.

---

## Timer implementation
Use a reliable one-second ticking mechanism.

Behavior requirements:
- `startSession()` initializes countdown from settings.
- `pauseSession()` is allowed in flexible mode and optional in strict mode.
- `resumeSession()` continues countdown.
- `abandonSession()` stops countdown, records session if appropriate, restores vessel state.
- `completeSession()` stops countdown, records success, triggers completion UI.

Codex may choose the internal implementation, but it must be easy to test.

---

## Vessel visualization
The vessel is the visual centerpiece, but v1 implementation should stay practical.

### Milestone 1 requirements
- Implement vessel as a reusable widget.
- Use `CustomPainter` for the vessel outline and water fill.
- Animate fill changes smoothly.
- Show percent full and “X of Y sessions” inside or below the vessel.
- Support dark mode.

### Shape requirements
Start with **one polished default style**: `bowl`.
Do not implement additional vessel styles in Milestone 1 unless there is spare time after stability is achieved.

### Water fill requirements
- Fill amount is based on completed sessions today divided by `sessionsPerVessel`.
- Water animation should feel satisfying but not distracting.
- Prefer a simple fill tween first.
- Optional wave animation can wait until Milestone 2.

### Droplet animation
Milestone 1:
- lightweight completion animation only
- can be a simple falling droplet or splash accent

Milestone 2:
- refine droplet + ripple sequence

---

## Screens

### 1. Onboarding
Show only on first launch.

Three screens:
1. Explain the mechanic: complete sessions to fill the vessel.
2. Choose mode: strict or flexible.
3. Set goal: sessions per vessel.

Requirements:
- Skip is always visible.
- Save onboarding completion to local settings.
- Never show onboarding again after completion.

### 2. Session screen
Primary home screen.

Layout:
- top bar: app name left, settings icon right
- vessel widget
- large timer display
- editable session label
- slim progress bar
- row of progress dots for today’s completed sessions
- main action button
- secondary controls for mode and pause/resume where applicable
- bottom navigation to Session / History / Settings

### 3. History screen
Milestone 1:
- list of past sessions grouped by date
- row-level data: label, duration, time of day, completed/abandoned badge
- swipe to delete

Milestone 2:
- weekly chart
- streak
- total focus hours
- longest session

### 4. Settings screen
Required settings:
- session duration: 5 to 90 minutes in steps of 5
- sessions per vessel: 3 to 12
- strict mode toggle
- vessel style selector
- sound on complete toggle
- notifications toggle
- daily reminder time
- reset today’s vessel button with confirmation

---

## Navigation
Use `go_router`.

Required routes / shells:
- onboarding
- main shell with bottom navigation:
  - session
  - history
  - settings

Completion UI should be an overlay or modal layer, not a separate long-lived route.

---

## Notifications
Use `flutter_local_notifications`.

### Milestone 1
Only implement daily reminder if notifications are enabled.

Message:
- “Time to flow. Your vessel is waiting.”

### Milestone 2
Add:
- session complete background notification
- streak at risk notification
- vessel full notification

Store enough state to update or cancel reminders when settings change.

---

## Theme
Use a calm, minimal visual style.

### Colors
```dart
const Color flowBlue = Color(0xFF185FA5);
const Color flowBlueMid = Color(0xFF378ADD);
const Color flowBlueLight = Color(0xFFB5D4F4);
const Color flowBluePale = Color(0xFFE6F1FB);
```

### Light theme
- bright, clean, airy
- white surfaces
- pale blue secondary surfaces

### Dark theme
- fully supported in Milestone 1
- avoid pure black
- maintain clear vessel contrast

### Typography
Use `Inter` if straightforward.
If font setup adds friction, use the system font first and swap later.

Timer numerals should use tabular figures if feasible.

---

## Premium plan: architecture only in early phases
Premium exists, but should not complicate the first build.

### Free tier
- all session durations
- all history and stats
- strict and flexible modes
- bowl vessel style
- core motivational messages

### Premium tier later
- more vessel styles
- more phrase sets
- custom labels beyond a simple baseline
- CSV export
- home screen widget

### Implementation rule
In Milestone 1:
- create a tiny entitlement abstraction
- default all premium entitlements to false
- do not implement billing UI or purchase flow yet

---

## Android-specific focus lock
This is deferred until Milestone 3.

### Design
- Create `FocusLockService` interface in Milestone 1.
- Use a no-op implementation in Milestone 1.
- Add Android platform channel implementation in Milestone 3.

### Milestone 3 behavior
- detect foreground package while a strict session is active
- if package is not `com.flow.focustimer`, abandon the session
- send local notification

Polling, if used, should be conservative and battery-aware.

---

## Testing requirements
### Milestone 1 required tests
#### Unit tests
- session countdown logic
- complete session flow
- abandon session flow
- flexible mode background pause behavior
- strict mode background abandonment behavior
- derived vessel fill calculation
- midnight daily reset behavior

#### Repository tests
- save and load settings
- save and load sessions
- grouped history retrieval

#### Widget tests
- vessel widget renders at 0%, 50%, 100%
- session screen action button states
- onboarding flow basic rendering

### Milestone 2 tests
- history stats calculations
- completion overlay behavior

Run with:
```bash
flutter test
```

---

## Build commands
```bash
flutter run --debug
flutter analyze
flutter test
flutter build apk --release --target-platform android-arm64
flutter build appbundle --release
```

---

## What not to build
- no social features
- no friend systems
- no cloud sync
- no login
- no ads
- no full-screen upsells
- no aggressive anti-user lockouts
- no forced update dialogs
- no rate prompts before 7 days of use
- no widget in Milestone 1
- no premium billing in Milestone 1
- no extra vessel styles in Milestone 1 unless the rest of the app is already stable

---

## Definition of done for Milestone 1
The app is ready for the next milestone only when all of the following are true:
- [ ] onboarding works and is only shown once
- [ ] user can start, pause, resume, abandon, and complete sessions reliably
- [ ] vessel fill reflects today’s completed sessions accurately
- [ ] vessel animates cleanly on session completion and abandonment
- [ ] settings persist across restarts
- [ ] session history persists across restarts
- [ ] dark mode is functional
- [ ] no crashes in normal use
- [ ] app passes `flutter analyze`
- [ ] required tests pass

---

## First task for Codex
When beginning implementation, follow this exact order:
1. scaffold the project structure
2. set up theme, routing, and local persistence bootstrap
3. implement settings repository
4. implement onboarding flow
5. implement session domain logic and tests
6. implement vessel widget
7. implement session screen
8. implement history list
9. wire settings screen
10. run analyze and tests, then summarize

Do not skip to premium, advanced strict mode, or polish work before the core loop is stable.

# HabitPilot

A habit tracking iOS app built with SwiftUI. Helps users build good habits and track their progress.

## Build status

This public snapshot is incomplete. The iOS app target references missing types including `Challenge`, `UserPreferences`, and `ThemeManager`. Its API client contains placeholder sign-in methods. The feature list below describes the intended app.

The Swift models build independently. With Swift 5.9 or later installed, run the model tests from the repository root.

```sh
swift test
```

## What it does

- Track daily habits with streak counters
- Set goals and monitor progress
- Create and organize tasks
- Connect with friends and share progress
- Get notifications for habit reminders
- Works offline
- Dark mode support

## How it's built

The app uses MVVM architecture:

- **Models** - Data structures for habits, goals, etc.
- **ViewModels** - Business logic and state management
- **Views** - SwiftUI components organized by feature
- **Services** - API calls and external integrations

Code is organized into folders by feature:
- Authentication (login/signup)
- Habits (habit tracking)
- Goals (goal management)
- Tasks (task lists)
- Challenges (social challenges)
- Social (friends and sharing)
- Settings (app preferences)
- Components (reusable UI parts)
- Utilities (helper functions)

## Tech stack

- SwiftUI for the UI
- Combine for reactive programming
- UserDefaults for the local habit, goal, and task caches
- UserNotifications for scheduled reminders
- StoreKit for in-app purchases

## iOS project

Open `HabitPilot.xcodeproj` in Xcode 16 or later to inspect the app source. The app target specifies iOS 18.0.

## License

MIT
# Purple Tasks

An animated black and purple to-do app. Add a task with a start and end time, and the phone rings an alarm when the task starts and when it ends.

## Features
- Add tasks with a name, date, start time and end time
- Alarm at the start time and at the end time (uses your phone's alarm sound and repeats until you open it)
- Tap the circle to mark a task done (its alarms are cancelled)
- Swipe a task left to delete it, with undo
- Day strip to see tasks for other days, with a progress ring for each day
- Works offline; tasks are saved on the phone

## How the APK is built
Every time code is pushed to the `main` branch, GitHub Actions (`.github/workflows/build.yml`):
1. Sets up Flutter
2. Creates the standard Android files with `flutter create`
3. Adds alarm permissions with `tool/patch_android.py`
4. Builds the APK and publishes it on the repository's **Releases** page

## Installing on your phone
1. Open the repository's **Releases** page on your phone and download `PurpleTasks.apk`.
2. Open it. If Android asks, allow installing apps from your browser or file manager.
3. Open Purple Tasks and allow **notifications** and **alarms & reminders** when asked.

Tip: for alarms to ring reliably, set Purple Tasks to "Unrestricted" or "No restrictions" under Settings > Apps > Purple Tasks > Battery.

# Student Manager

Lab 4: Local Storage with Flutter. A small app that keeps a list of students
(name, age, major) and remembers it after the page is refreshed.

## Features

- Add, edit and delete students (swipe a row to delete it)
- The list is saved as JSON in local storage, under the key `students`
- Sort by name or by age; the choice is saved under the key `sortBy`
- A message is shown when the age is not a number

## Run

```bash
flutter pub get
flutter run -d chrome --web-port 8080
```

To test the storage, refresh the page in the same Chrome window. A new
`flutter run` opens a new temporary Chrome profile, so it starts with an empty list.

## Test

```bash
flutter analyze
flutter test
```

## Files

| File | What it does |
| --- | --- |
| `lib/student_model.dart` | The `Student` class, with `toMap` / `fromMap` |
| `lib/student_provider.dart` | Holds the list, saves it, loads it and sorts it |
| `lib/edit_student_screen.dart` | The form for adding or editing a student |
| `lib/home_screen.dart` | The student list, the sort menu and the + button |
| `lib/main.dart` | Opens local storage and starts the app |

The code imports `package:material_ui/material_ui.dart` because
`package:flutter/material.dart` is deprecated in Flutter 3.50.

## Screenshots

| File (in `screenshots/`) | Shows |
| --- | --- |
| `1_memory_before_refresh.png` | Without storage, before a refresh |
| `2_memory_after_refresh_empty.png` | Without storage, after a refresh: the list is empty |
| `3_storage_after_refresh.png` | With storage, after a refresh: the list is still there |
| `4_local_storage_devtools.png` | The saved entries in Chrome DevTools |
| `5_bad_age_message.png` | The message for a bad age |
| `6_sorted_by_name.png` | Sorted by name |
| `7_sorted_by_age_after_refresh.png` | Sorted by age, restored after a refresh |

Lab content adapted from an IBM Skills Network lab (Apache 2.0).

# Secure Notes

A cross-platform mobile app built with Flutter that performs full CRUD operations against an **AES-256 encrypted local database**. Users can write notes, organise them by category, search them, and attach files that are stored privately on the device.

## Features

- **CRUD**: create, view, edit, and delete notes
- **Encrypted local storage**: notes are stored in Hive using AES-256 encryption
- **Secure key management**: the encryption key is generated on first launch and kept in the device keystore
- **Data entry with validation**: title, category, and note body, with form validation
- **File attachments**: files are copied into the app's private storage; replacing or removing an attachment, or deleting a note, also deletes the file
- **Search and category filter**: filter notes by text and by category
- **Responsive UI**: list layout on phones, grid layout on wide screens
- **Clean, minimal design**: soft indigo theme, colour-coded category labels, empty states, snackbar feedback, and delete confirmation

## Tech Stack

| Purpose | Package |
|---|---|
| Framework | Flutter (Dart) |
| State management | `provider` |
| Local database | `hive`, `hive_flutter` |
| Encryption key storage | `flutter_secure_storage` |
| File picking | `file_picker` |
| File paths | `path_provider`, `path` |
| Unique IDs | `uuid` |
| Date formatting | `intl` |

## Project Structure

```
lib/
├── main.dart
├── models/
│   └── note_model.dart          # Note model + Hive adapter
├── services/
│   ├── encryption_service.dart  # Generates/reads the AES key
│   ├── database_service.dart    # Opens encrypted box, CRUD operations
│   └── file_service.dart        # Attachment pick/copy/delete
├── providers/
│   └── notes_provider.dart      # ChangeNotifier: state, search, filter
├── screens/
│   ├── notes_list_screen.dart
│   └── note_form_screen.dart    # Create and edit
├── widgets/
│   ├── note_card.dart
│   └── empty_state.dart
└── utils/
    ├── constants.dart
    ├── validators.dart
    └── app_theme.dart
```

## How the Encryption Works

1. On first launch, `EncryptionService` generates a 256-bit key using `Hive.generateSecureKey()`.
2. The key is saved through `flutter_secure_storage`, which uses the Android Keystore.
3. `DatabaseService` opens the notes box with `HiveAesCipher(key)`, so all stored values are encrypted on disk.
4. On later launches, the same key is read back and used to decrypt the box.

### How it was verified

1. A note containing a unique test string was saved in the app.
2. The raw database file was pulled from the emulator with `adb`:
   ```
   adb exec-out run-as com.example.secure_notes_app1 cat app_flutter/notes_box.hive
   ```
3. The file grew in size after the note was added (1648 to 1854 bytes), showing the new data was written.
4. Searching the raw file for the test string returned no matches, so the stored content is not readable as plain text.

> Note: attachments are stored as plain files in the app's private directory, which other apps cannot access. Only the notes database is encrypted.

## Getting Started

### Requirements

- Flutter SDK
- Android Studio or VS Code with the Flutter extension
- An Android emulator or device (Android `minSdk` 23)

### Run

```bash
flutter pub get
flutter run
```

Run on an Android emulator or device. Attachments and secure key storage are designed for mobile and do not work properly on Chrome/web.

### Build a release APK

```bash
flutter build apk --release
```

The APK is created at `build/app/outputs/flutter-apk/app-release.apk`.

## Testing Checklist

| Area | Check |
|---|---|
| Validation | Empty title/note and short titles show error messages |
| Create | A new note appears at the top of the list |
| Read | Cards show title, category, and date |
| Update | Editing a note updates its content and moves it to the top |
| Delete | Swipe left and confirm; cancelling keeps the note |
| Attachments | Attach, replace, and remove a file; deleting a note removes its file |
| Search and filter | Search text and category chips filter the list together |
| Persistence | Notes remain after fully closing and reopening the app |
| Responsive | The layout switches to a grid on wide screens |
| Encryption | The raw `.hive` file contains no readable note text |

## Known Limitations

- Tested on the Android emulator. iOS uses the same code but has not been tested.
- Hive is append-only, so deleted records can remain in the file until it is compacted. They stay encrypted.
- Attachments are not encrypted.
- Light theme only.

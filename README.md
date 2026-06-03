# Rumour

Anonymous room-code chat app built with Flutter and Firebase Cloud Firestore.

## Links

- APK: [release/rumour-release.apk](release/rumour-release.apk)
- GitHub: pending final upload
- Firebase App Distribution: pending
- Demo video: pending

APK SHA-256:

```text
9982dbbad76a182ea3618ac971f6db7360a5d28c8782eb76ffe82323071b1c52
```

## What It Does

- Join or create rooms using short room codes.
- Generates a random anonymous identity per room using `https://randomuser.me/api/`.
- Reuses the same identity when the same device rejoins a room.
- Sends realtime text messages through Firestore.
- Shows generated sender names, server timestamps, date separators, and paginated history.
- Keeps previously loaded messages available offline through a local SQLite cache.
- Supports system, dark, and light theme modes.
- Registers Firebase Cloud Messaging tokens for room members.

## Project Structure

```text
lib/
  main.dart
  firebase_options.dart
  src/
    app.dart
    notifications/
    theme/
    domain/
    data/
    features/
      room/
      chat/
      shared/

assets/
  fonts/
  images/

firestore.rules
release/rumour-release.apk
```

Main areas:

- `src/data` contains Firebase, identity, recent-room, and SQLite cache code.
- `src/domain` contains app models.
- `src/notifications` contains Firebase Cloud Messaging setup.
- `src/theme` contains app themes and the persisted theme controller.
- `src/features/room` contains room entry and identity reveal.
- `src/features/chat` contains chat UI, message list, composer, and bubbles.

## Firestore Structure

```text
rooms/{roomCode}
  code
  createdAt
  updatedAt
  lastMessagePreview

rooms/{roomCode}/messages/{messageId}
  senderId
  senderName
  avatarUrl
  text
  createdAt
  clientCreatedAt

rooms/{roomCode}/members/{identityId}
  id
  name
  avatarUrl
  fcmTokens
  notificationsEnabled
  joinedAt
  lastSeenAt
  lastTokenUpdatedAt
```

Rules are in [firestore.rules](firestore.rules).

## Notifications

The app requests notification permission and stores each device FCM token under the room member document. A Firebase backend trigger can use those `fcmTokens` to send push notifications when new messages are written to `rooms/{roomCode}/messages`.

## Offline

Firestore persistence is enabled. Loaded messages are also stored in SQLite by room code, so reopening a previously loaded room works without connectivity. If a room has no cached messages and the device is offline, the chat shows a connection message.

## Theme

The entry screen has a small theme control that cycles system, dark, and light modes. The selected mode is saved locally.

## Run

```sh
flutter pub get
flutter run
```

## Build

```sh
flutter build apk --release
```

The submitted APK is kept at:

```text
release/rumour-release.apk
```

## Check

```sh
flutter analyze
flutter test
```

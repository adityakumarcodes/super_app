## Contents

- [Architecture](#architecture)
- [Roadmap](#roadmap)
- [Run the project](#run-the-project)
- [Screenshots](#screenshots)

## Architecture

![1](/high-level.png)

## Roadmap

- Update backend dependency
- Prisma upgrade
- Admin can control the user visible mini-apps.
- Explore single env use

### Notes
1. **Rich Text Editor** – Create and format notes with text, headings, lists, and checklists.
2. **Folders & Organization** – Organize notes using nested folders, favorites, and search.
3. **Attachments & Media** – Add images, PDFs, and other files to notes.
4. **Offline Sync** – Access notes offline and sync changes to the cloud.

### Chat
1. **Private & Group Chats** – Support one-to-one and group conversations.
2. **Messaging Features** – Send text, images, files, and voice messages.
3. **Chat Management** – Manage conversations, mute chats, and customize groups.
4. **Real-time Communication** – Enable instant message delivery, read receipts, and online status.

https://medium.com/@balajibal/super-apps-the-operating-system-of-everyday-life-38706471a94b
https://github.com/itsmbaqer/mini-programs-guidelines

## Run the project

Run Aloha & Belle:

```bash
pnpm web
```

Run Milo:

```bash
flutter run --dart-define=API_BASE_URL=http://localhost:3000/api
```

Optional: Build a production APK and install it

```bash
flutter build apk --release && adb install -r build/app/outputs/flutter-apk/app-release.apk
```

Launch Widgetbook:

```bash
cd milo && flutter run -t lib/widgetbook.dart
```

## Screenshots

[View designs in Figma](https://www.figma.com/design/eiX1oGqpM6nwSStXc9DAKI/super_app?node-id=0-1&t=9jL8qlVwC9BJwii9-1)

## Contents

- [Architecture](#architecture)
- [Roadmap](#roadmap)
- [Run the project](#run-the-project)
- [Screenshots](#screenshots)

## Architecture

![1](images/high-level.png)

## Roadmap

- ✅Darkmode
- ✅Why authenticated user can see the login register routes
- ✅Integrate milo
- ✅Email OTP login.
- ✅Migrate to Bloc state management
- ✅delete image should delete from storage also
- ✅Build apk automatically on any changes in the milo
- ✅Notes CRUD
- Update backend dependency
- Prisma upgrade
- Admin can control the user visible mini-apps.
- Replace screenshot with figma url
- Explore single env use

https://medium.com/@balajibal/super-apps-the-operating-system-of-everyday-life-38706471a94b
https://github.com/itsmbaqer/mini-programs-guidelines

## Run the project

Start frontend & backend (from repo root):

```bash
pnpm web
```

Start mobile:

```bash
adb connect <ip> && dart format lib && flutter run --dart-define=API_BASE_URL=http://192.168.1.11:3000/api
```

Optional: Build a production APK and install it with one command

```bash
flutter build apk --release && adb install -r build/app/outputs/flutter-apk/app-release.apk
```

Launch Widgetbook in Flutter Web:

```bash
cd milo && flutter run -t lib/widgetbook.dart
```

## Screenshots

[View designs in Figma](https://www.figma.com/design/eiX1oGqpM6nwSStXc9DAKI/super_app?node-id=0-1&t=9jL8qlVwC9BJwii9-1)

<!-- Render deploy trigger test -->

# Dwaneeq

An offline-first personal finance app for Android and Windows, in Arabic and English. It is made for irregular income, many small daily purchases and money spread over several wallets.

**Status:** early development. The first phone screens work, but the app is not ready for real data yet. The full plan is in [docs/SPEC.md](docs/SPEC.md).

## Build

You need Flutter (stable), the Android SDK, and Visual Studio with the C++ desktop tools.

```
flutter pub get
flutter test
(cd packages/dwaneeq_core && dart test)
flutter run -d windows
```

After cloning, turn on the check that stops private files from being committed:

```
git config core.hooksPath .githooks
```

## Licence

Copyright (C) 2026 Ziad Ashraf Mostafa

Dwaneeq is free software under the [GNU General Public License](LICENSE), version 3 only. It comes with no warranty. The name "Dwaneeq" and its icon are not covered by this licence.

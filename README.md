# Dwaneeq

An offline-first personal finance app for Android and Windows, in Arabic and English. It is made for irregular income, many small daily purchases and money spread over several wallets.

**Status:** early development. Everything in the plan's phases has a first version, but sync is still being tested. The full plan is in [docs/SPEC.md](docs/SPEC.md).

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

## Use your own server

Sync needs a free [Supabase](https://supabase.com) project with Google sign-in. Run the file in `supabase/migrations` in its SQL Editor, then add yourself as the owner:

```
insert into public.members (email, is_owner) values ('you@example.com', true);
```

Put the project's address, public key and Google web client ID in `lib/data/server_config.dart`, and add `http://localhost:43110/` to the project's redirect URLs. The server's tests run without any account: `cd supabase/tests && npm ci && npm test`.

## Licence

Copyright (C) 2026 Ziad Ashraf Mostafa

Dwaneeq is free software under the [GNU General Public License](LICENSE), version 3 only. It comes with no warranty. The name "Dwaneeq" and its icon are not covered by this licence.

# The platform's administration in this app

The app holds a second part besides the shop's: the administration of the platform. A build shows nothing of it unless it was made with it.

## Three switches, all off as shipped

| | Where | Who |
|---|---|---|
| The part is in the build | `--dart-define=GCC_PLATFORM_ADMIN_ENABLED=true` when the app is built. Read in `lib/features/platform_admin/platform_admin_config.dart`, whose default stays `false` | Whoever builds the app |
| The API answers | `GCC_PLATFORM_ADMIN_ENABLED=true` on the server of that shop | Whoever runs the server |
| A person has access | A grant and a second factor, made with the `gcc:platform-admin:*` commands, or on the page "phone access" of the panel once `GCC_PLATFORM_ADMIN_ACCESS_FROM_PANEL=true` | The main administrator |

Each shop builds its own app, so the first switch is set per shop: give it to `flutter build` together with that shop's other settings, for example

```
flutter build appbundle --dart-define=GCC_PLATFORM_ADMIN_ENABLED=true
flutter build ipa --dart-define=GCC_PLATFORM_ADMIN_ENABLED=true
```

and leave it out for a shop that wants the app of its sellers alone. Nothing in the code is changed for either, and the version number has nothing to do with it.

## What a permission opens

Every act has a permission of its own, and a grant has only those that were written into it. Marking an order delivered, cancelling one, appointing a rider, confirming a transfer and answering a customer came last and are off for everybody.

## The lock

- After five minutes out of sight (`PlatformAdminController.backgroundGrace`) the second factor is asked for before anything is shown again, also when the phone closed the app meanwhile. What was open is still there behind the lock.
- The app has no package that reads a fingerprint or a face, so there is no unlocking by either.
- On Android no screenshot or recording can be taken while the part is open, and it is blank among the open apps (`PlatformAdminScreenGuard`, `MainActivity.kt`). An iPhone offers no such switch.

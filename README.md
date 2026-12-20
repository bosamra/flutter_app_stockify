# Stockify

Stockify is an offline Flutter prototype for inventory, sales, and purchase
order workflows.

## What works

- Sign-up and sign-in for one local account on each device.
- Product search, low-stock filtering, sorting, add/edit/delete, and inventory.
- Sales checkout with stock validation and automatic inventory reduction.
- Purchase-order creation and receiving with stock updates.
- Local notification preference, dashboard metrics, and tab navigation.
- Product, order, sale, and account data persist on the device.

The initial catalog and transactions are demo data. Report charts and period
totals are illustrative sample analytics; they are not yet calculated from
recorded sales.

## Architecture

- `lib/model/` contains domain and display data models.
- `lib/controller/` owns validation, local persistence, and screen state.
- `lib/view/` renders the interface and forwards user actions to controllers.

## Run and verify

```sh
flutter pub get
flutter run
flutter analyze
flutter test
```

## Build an Android handover APK

```sh
flutter build apk --release
```

The APK is written to `build/app/outputs/flutter-apk/app-release.apk`.
The current Android application ID is the Flutter template ID, and the
release build uses the debug signing key. Set the final application ID and
private release signing key before publishing to an app store.

## Prototype limitations

This is not a production-connected service: local accounts and data stay on
one device and do not sync or have cloud backups. Passwords are salted and
hashed locally, but this is not a substitute for server-side authentication.
Social sign-in, password recovery, payment processing, and live reporting need
their respective production services. The one-account local sign-up is intended
for demonstrations, not multi-user access control.

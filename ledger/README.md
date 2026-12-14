# Ledger (Flutter)

Local-only personal expense tracker for **iOS and Android**. Dark UI, INR defaults, India-friendly dates. Data stays on device (Hive). No accounts, no backend, no fake OAuth for Paytm/GPay/Slice.

## Features

- Add / edit / delete expenses (amount, category, note, date, optional source)
- Charts: daily, weekly, monthly spend (`fl_chart`)
- Monthly salary + optional extra income
- Fixed monthly costs (PG rent, allowance, etc.)
- Savings guidance: income − fixed − variable
- First-run setup for salary + fixed costs
- CSV / statement import from Files + paste, with review-before-save

## Requirements

- Flutter **3.22+** (tested with 3.38)
- For iOS: macOS with Xcode 15+, CocoaPods, an iPhone or Simulator
- For Android: Android Studio / SDK, emulator or device

## Run

```bash
cd ledger
flutter pub get
flutter run
```

### iOS (device or simulator)

```bash
cd ledger
flutter pub get
cd ios && pod install && cd ..
flutter devices
flutter run -d ios
# or pick a simulator / device id from `flutter devices`
```

Open in Xcode if you prefer:

```bash
open ios/Runner.xcworkspace
```

Select your Team under **Signing & Capabilities**, then Run.

### Android

```bash
cd ledger
flutter pub get
flutter run -d android
```

## Imports (honest limits)

Ledger **cannot** open Paytm, GPay, Slice, PhonePe, or bank apps. There is no supported local API, and the app will not fake login/OAuth.

You export a CSV/statement from those apps, then:

1. Save it to **Files** / Downloads (or Share → Save to Files on iOS)
2. In Ledger → **Import** → **Choose export file**
3. Or paste rows / tab-separated text
4. Review categories and toggle rows, then save

Parsers cover common UPI / Paytm / GPay / Slice / bank CSV shapes (date + amount/debit + narration). Odd exports may need paste cleanup. Screenshots are not supported.

## Privacy

All data is stored locally with **Hive** in the app sandbox. Clearing app data or uninstalling deletes your ledger. Nothing is uploaded.

## Project layout

```
lib/
  main.dart
  theme.dart
  models/          # Expense, FixedExpense, AppSettings + Hive adapters
  data/            # LedgerStore
  services/        # INR/date formatters, CSV import
  screens/         # Setup, home shell, expenses, charts, budget, import, settings
  widgets/
```

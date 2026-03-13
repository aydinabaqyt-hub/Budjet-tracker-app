# Budget Tracker

A polished, local-first Flutter fintech app for tracking income/expenses, budgets, savings goals, and analytics.

## Stack
- Flutter (Material 3)
- Riverpod for state management
- Hive for local data persistence (transactions, budgets, goals)
- SharedPreferences for app settings and onboarding state
- fl_chart for analytics charts
- flutter_local_notifications for daily reminders

## Features
- Splash + animated onboarding flow
- Stateful bottom navigation: Home, Transactions, Budget, Goals, Settings
- Transaction CRUD (income/expense) with validation, search, filter, sort, grouped history, swipe delete
- Monthly and category budgets with progress and warning/exceeded states
- Saving goals with progress, deadlines, contribution flow, edit/delete
- Real analytics derived from stored transactions:
  - expenses by category (pie)
  - income vs expense trends (bar)
  - top category, biggest expense, average daily spend, month-over-month change
- Theme modes (light/dark/system), currency, reminder time, notifications
- CSV export of transactions to local file
- First-run sample data seeding and reset from settings

## Run
```bash
flutter pub get
flutter run
```

## Quality checks
```bash
flutter analyze
flutter test
```

# Doctor Appointment Booking App (Flutter)

University case study project demonstrating:
- REST API integration (`http`)
- Navigation with named routes
- Forms + validation
- DatePicker
- Local storage (`SharedPreferences`) for appointment history

## Prerequisites
- Flutter SDK (stable)
- A running backend (optional but recommended): see `../backend/README.md`

## Run the app

```bash
cd frontend
flutter pub get
flutter run
```

## Backend connection (recommended)

The app fetches doctors from your local backend first (`GET /users`) and falls back
to JSONPlaceholder if the backend is unreachable.

### Default behavior
- **Android emulator**: `http://10.0.2.2:3000/users`
- **iOS simulator / macOS / Linux / Windows**: `http://localhost:3000/users`

### Override backend URL (works for real devices too)

```bash
cd frontend
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:3000
```

Examples:
- Android emulator: `http://10.0.2.2:3000`
- iOS simulator: `http://localhost:3000`
- Real device on same Wi‑Fi: `http://<your-laptop-lan-ip>:3000`

## Notes
- Appointment booking is saved locally using `SharedPreferences` (per the case study requirement).

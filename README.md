# Doctor Appointment Booking App

A university case-study Flutter project demonstrating REST API integration, form validation, local storage, and clean navigation.

---

## Project Structure

```
case_project_18/
├── backend/                   ← Node.js / Express mock REST API
│   ├── server.js
│   ├── package.json
│   └── README.md
│
└── frontend/                  ← Flutter mobile application
    ├── pubspec.yaml
    └── lib/
        ├── main.dart
        ├── models/
        │   ├── doctor_model.dart
        │   └── appointment_model.dart
        ├── services/
        │   ├── api_service.dart
        │   └── storage_service.dart
        ├── screens/
        │   ├── splash_screen.dart
        │   ├── login_screen.dart
        │   ├── home_screen.dart
        │   ├── doctor_list_screen.dart
        │   ├── doctor_detail_screen.dart
        │   ├── book_appointment_screen.dart
        │   ├── appointment_success_screen.dart
        │   └── appointment_history_screen.dart
        └── widgets/
            ├── doctor_card.dart
            ├── custom_button.dart
            └── input_field.dart
```

---

## Tech Stack

| Layer     | Technology                        |
|-----------|-----------------------------------|
| Frontend  | Flutter (Dart), Material 3        |
| HTTP      | `http` package                    |
| Storage   | `shared_preferences`              |
| Backend   | Node.js + Express (mock API)      |
| API Data  | JSONPlaceholder / local server    |

---

## Running the Backend

```bash
cd backend
npm install
npm start          # http://localhost:3000
```

## Running the Flutter App

```bash
cd frontend
flutter pub get
flutter run
```

> **Android emulator:** API URL is `http://10.0.2.2:3000`  
> **iOS simulator:** Change to `http://localhost:3000` in `api_service.dart`  
> **Fallback:** If local backend is unreachable, the app automatically falls back to `https://jsonplaceholder.typicode.com/users`

---

## Features

| #  | Feature                                   | Implementation                        |
|----|-------------------------------------------|---------------------------------------|
| 1  | REST API integration                      | `http` package → `ApiService`         |
| 2  | Doctor list with `ListView.builder`       | `DoctorListScreen` + `DoctorCard`     |
| 3  | DatePicker for appointment scheduling     | `showDatePicker` in `BookAppointmentScreen` |
| 4  | Form validation                           | `GlobalKey<FormState>` + validators   |
| 5  | Named route navigation                    | `MaterialApp.routes` in `main.dart`   |
| 6  | SharedPreferences local storage           | `StorageService`                      |
| 7  | 8 complete screens                        | Splash → Login → Home → … → History  |
| 8  | Doctor search filter                      | `DoctorListScreen` inline filter      |

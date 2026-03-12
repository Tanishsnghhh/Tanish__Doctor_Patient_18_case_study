# Backend – Doctor Appointment Booking API

A lightweight **Node.js / Express** mock REST API that serves doctor and appointment data to the Flutter frontend.

## Folder Structure
```
backend/
├── server.js       ← Main Express server
├── package.json    ← Dependencies
└── README.md       ← This file
```

## Prerequisites
- Node.js ≥ 16

## Setup & Run

```bash
# 1. Install dependencies
cd backend
npm install

# 2. Start the server
npm start          # production
npm run dev        # development (auto-restart with nodemon)
```

Server starts on **http://localhost:3000**

## API Endpoints

| Method | Endpoint          | Description              |
|--------|-------------------|--------------------------|
| GET    | `/users`          | List doctors (JSONPlaceholder-compatible) |
| GET    | `/doctors`        | List all doctors         |
| GET    | `/doctors/:id`    | Get single doctor by ID  |
| POST   | `/appointments`   | Book an appointment      |
| GET    | `/appointments`   | List all appointments    |
| DELETE | `/appointments`   | Clear all appointments   |
| GET    | `/health`         | Server health check      |

## POST /appointments – Request Body

```json
{
  "doctorName":  "Dr. Alice Sharma",
  "patientName": "John Doe",
  "date":        "2026-04-15",
  "time":        "10:00 AM",
  "symptoms":    "Chest pain"
}
```

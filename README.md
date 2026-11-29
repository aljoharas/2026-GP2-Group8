# 2026-GP2-Group8 — loadout

Combined repository for the loadout project.

loadout is a cross-platform gaming activity tracker and analytics application designed to help gamers organize, analyze, and reflect on their gaming history in one centralized platform. The application allows users to log games, track achievements and playtime, manage personal game libraries, interact with friends, and receive personalized game recommendations and gameplay insights.

---

## Introduction

Modern gamers often play across multiple platforms such as PlayStation, Xbox, Steam, Nintendo,
and mobile devices. Since each platform stores player progress separately, gaming data becomes
fragmented and difficult to manage.

loadout addresses this by providing a centralized platform where users can:

- Track gameplay activity across multiple platforms
- Manage achievements and trophies
- Record playtime and progress
- Create custom game lists
- Rate and review games
- Receive personalized game recommendations
- View yearly gaming summaries and player insights
- Interact with friends through activity feeds


---

# Technologies Used

## Frontend
- Flutter
- Dart

## Backend
- Node.js
- Express.js

## Recommender & Analytics
- Python
- Scikit-learn
- Pandas
- NumPy

## Database & Cloud Services
- Supabase (PostgreSQL)
- Firebase Authentication
- Firebase Storage
- Cloudinary

## External APIs
- RAWG API
- IGDB API
- OpenAI API / LLaMA

## Development Tools
- GitHub
- Visual Studio Code
- Android Studio

---

# Project Structure

```bash
.
├── backend/     Node.js + Express API with Python recommender service
├── flutter/     Flutter mobile application
├── models/      Player archetype model files and model card
├── notebooks/   Archetype model training and figure scripts
└── docs/        Archetype documentation and figures
```

---

# Launch Instructions

## 1. Clone the Repository

```bash
git clone https://github.com/aljoharas/2026-GP2-Group8.git
cd 2026-GP2-Group8
```

---

# Backend Setup

## Install Dependencies

```bash
cd backend
npm install
```

## Start Backend Server

```bash
npm start
```

## Required Local Files

The following files are required locally and are not included in the repository:

```bash
backend/.env
backend/serviceAccountKey.json
backend/recommender/.env
```

---

# Recommender Service Setup (Python)

## Navigate to Recommender Directory

```bash
cd backend/recommender
```

## Create Virtual Environment

```bash
python3 -m venv .venv
```

## Activate Virtual Environment

### macOS/Linux

```bash
source .venv/bin/activate
```

### Windows

```bash
.venv\Scripts\activate
```

## Install Requirements

```bash
pip install -r requirements.txt
```

## Start Recommender Service

```bash
uvicorn main:app --host 127.0.0.1 --port 8000 --reload
```

The recommender has no authentication of its own: Node verifies the Firebase token and
passes the uid. It must only be reachable by the Node backend, so bind it to `127.0.0.1`
(or a private network shared only with Node), never `0.0.0.0` on a public machine.

---

# Flutter Application Setup

## Navigate to Flutter Project

```bash
cd flutter
```

## Install Dependencies

```bash
flutter pub get
```

## Run the Application

```bash
flutter run
```

By default the app talks to `http://10.0.2.2:3000`, the Android emulator's address for your computer.
To point it at another backend (for example the deployed one, or your computer's IP from a physical phone):

```bash
flutter run --dart-define=API_BASE_URL=http://<host>:3000
```

## Required Local Files

```bash
flutter/lib/firebase_options.dart
flutter/ios/Runner/GoogleService-Info.plist

flutter/android/app/google-services.json
```

---

# Hosting the backend (Render)

The backend runs on Render as one Docker service (`Dockerfile`, `start.sh`): the Node API is public, and the Python
recommender listens only on `127.0.0.1:8000` inside the same container, so only Node can reach it.

1. In Render, create a **Web Service** from this repository with **Language: Docker**, branch `main`, the root directory
   left empty, and the **Free** instance type.
2. Add the environment variables from `backend/.env` (set `STEAM_CALLBACK_ORIGIN` to the service's Render URL).
3. Under **Environment > Secret Files**, add `serviceAccountKey.json` with the Firebase Admin key.
4. Set the health check path to `/`. After deploying, `https://<service>.onrender.com/` returns
   `{"message":"Loadout API is running"}`.

Free services sleep after 15 minutes without requests. An uptime monitor (e.g. UptimeRobot) requesting `/` every
10 minutes keeps it awake.

# Alternative: hosting from a local computer (ngrok)

The released APK talks to the backend through a fixed ngrok address, `https://fog-dwindling-entire.ngrok-free.dev`,
which forwards to the Node API on this computer. The Python recommender stays on `127.0.0.1:8000` and isn't exposed.
The backend computer must stay on, awake and running all three of these while the app is being used:

```bash
# Terminal 1: recommender
cd backend/recommender && source .venv/bin/activate
uvicorn main:app --host 127.0.0.1 --port 8000

# Terminal 2: Node API
cd backend && npm start

# Terminal 3: tunnel (needs the ngrok account that owns this domain)
ngrok http 3000 --url=https://fog-dwindling-entire.ngrok-free.dev
```

On macOS, `caffeinate -dims` in a fourth terminal keeps the computer from sleeping.

Opening the address in a browser shows ngrok's warning page first; the app's requests aren't affected.

# Building the APK

```bash
cd flutter
flutter build apk --release --dart-define=API_BASE_URL=https://fog-dwindling-entire.ngrok-free.dev
```

The APK is written to `flutter/build/app/outputs/flutter-apk/app-release.apk`.

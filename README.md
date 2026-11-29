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

# Deployment (Render)

The backend runs on Render as one Docker service (`Dockerfile`, `start.sh`, `render.yaml`): the Node API is public
on Render's port, and the Python recommender listens only on `127.0.0.1:8000` inside the same container, so only Node
can reach it.

1. In Render, choose **New > Blueprint** and select this repository. It reads `render.yaml`.
2. Enter the secret values when asked (the same keys as `backend/.env`). Set `STEAM_CALLBACK_ORIGIN` to the service's
   Render URL.
3. Under the service's **Environment > Secret Files**, add `serviceAccountKey.json` with the Firebase Admin key.
4. Deploy, then check that `https://<service>.onrender.com/` returns `{"message":"Loadout API is running"}`.

On the free plan the service sleeps after 15 minutes without requests; the first request after that takes about a
minute.

# Building the APK

```bash
cd flutter
flutter build apk --release --dart-define=API_BASE_URL=https://<service>.onrender.com
```

The APK is written to `flutter/build/app/outputs/flutter-apk/app-release.apk`.

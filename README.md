# loadout

loadout is a cross-platform gaming activity tracker and analytics application designed to help gamers organize,
analyze, and reflect on their gaming history in one centralized platform. Users can log games and playtime, track
achievements and trophies, build game lists, follow friends, get personalized game recommendations, and see their
player archetype and yearly gaming summary.

**Team (Group 8):** Aljohara Alsultan, Aljudi Altorkistani, Norah Aljayan, Ghada Alqahtani
**Supervisor:** Dr. Arwa Alsultan

---

## Features

Modern gamers often play across multiple platforms such as PlayStation, Xbox, Steam, Nintendo, and mobile devices.
Since each platform stores player progress separately, gaming data becomes fragmented and difficult to manage.
loadout brings it together so users can:

- Track gameplay activity across multiple platforms
- Manage achievements and trophies
- Record playtime and progress
- Create custom game lists
- Rate and review games
- Receive personalized game recommendations
- View yearly gaming summaries (Endgame) and player archetypes
- Interact with friends through activity feeds

## Technologies

| Area | Technologies |
| --- | --- |
| Frontend | Flutter, Dart |
| Backend | Node.js, Express.js |
| Recommender & analytics | Python, FastAPI, scikit-learn, pandas, NumPy |
| Database & cloud services | Supabase (PostgreSQL), Firebase Authentication, Firebase Storage, Cloudinary, Render |
| External APIs | RAWG API, IGDB API, Steam Web API, OpenAI API |
| Development tools | GitHub, Visual Studio Code, Android Studio |

## Project structure

```
.
├── backend/     Node.js + Express API, with the Python recommender service in backend/recommender/
├── flutter/     Flutter mobile application
├── models/      Player archetype model files and model card
├── notebooks/   Archetype model training and figure scripts
├── docs/        Archetype documentation and figures
├── Dockerfile   Backend container (Node API + recommender) used for hosting
├── start.sh     Starts both backend services inside the container
└── render.yaml  Render hosting configuration
```

---

## Getting started

### Prerequisites

- Flutter 3.41 (Dart 3.11)
- Node.js 20 or newer
- Python 3.11
- An Android emulator or phone

### Required local files

These files hold secrets and are not committed. Add them before running:

```
backend/.env
backend/serviceAccountKey.json
backend/recommender/.env
flutter/lib/firebase_options.dart
flutter/android/app/google-services.json
flutter/ios/Runner/GoogleService-Info.plist   (iOS only)
```

### Clone the repository

```bash
git clone https://github.com/aljoharas/2026-GP2-Group8.git
cd 2026-GP2-Group8
```

### Backend (Node.js API)

```bash
cd backend
npm install
node index.js                  # http://localhost:3000
```

### Recommender service (Python)

```bash
cd backend/recommender
python3 -m venv .venv
source .venv/bin/activate      # Windows: .venv\Scripts\activate
pip install -r requirements.txt
uvicorn main:app --host 127.0.0.1 --port 8000 --reload
```

The recommender has no authentication of its own: Node verifies the Firebase token and passes the user ID. It must
only be reachable by the Node backend, so bind it to `127.0.0.1` (or a private network shared only with Node), never
`0.0.0.0` on a public machine.

### Flutter app

```bash
cd flutter
flutter pub get
flutter run
```

By default the app talks to `http://10.0.2.2:3000`, the Android emulator's address for your computer. To point it at
another backend, such as the hosted one or your computer's IP from a physical phone:

```bash
flutter run --dart-define=API_BASE_URL=https://loadout-bs3e.onrender.com
flutter run --dart-define=API_BASE_URL=http://<your-computer-ip>:3000
```

---

## Building the APK

```bash
cd flutter
flutter build apk --release --dart-define=API_BASE_URL=https://loadout-bs3e.onrender.com
```

The APK is written to `flutter/build/app/outputs/flutter-apk/app-release.apk`. A prebuilt APK is available in
[Google Drive](https://drive.google.com/drive/folders/1P23zr9zsTZiU1M2SY1-SKEMSMYJrYPKh?usp=drive_link).

## Running tests

```bash
cd backend && npm test                                                      # Node.js API
cd backend/recommender && pip install -r requirements-dev.txt && pytest     # recommender
cd flutter && flutter test                                                  # Flutter app
```

---

## Deployment

The backend is hosted on Render at [https://loadout-bs3e.onrender.com](https://loadout-bs3e.onrender.com/) as one
Docker service (`Dockerfile`, `start.sh`): the Node API is public, and the Python recommender listens only on
`127.0.0.1:8000` inside the same container, so only Node can reach it.

1. In Render, create a **Web Service** from this repository with **Language: Docker**, branch `main`, the root
   directory left empty, and the **Free** instance type.
2. Add the environment variables from `backend/.env`, plus `PORT=10000`. Set `STEAM_CALLBACK_ORIGIN` to the service's
   Render URL.
3. Under **Environment > Secret Files**, add `serviceAccountKey.json` with the Firebase Admin key.
4. Set the health check path to `/`. After deploying, `https://<service>.onrender.com/` returns
   `{"message":"Loadout API is running"}`.

Free services sleep after 15 minutes without requests. An uptime monitor (e.g. UptimeRobot) requesting `/` every
10 minutes keeps it awake.

# Group 8 — loadout

loadout is a cross-platform gaming activity tracker and analytics application designed to help gamers organize,
analyze, and reflect on their gaming history in one centralized platform. Users can log games and playtime, track
achievements and trophies, build game lists, follow friends, get personalized game recommendations, and see their
player archetype and yearly gaming summary.

**GitHub repository:** [https://github.com/aljoharas/2026-GP2-Group8](https://github.com/aljoharas/2026-GP2-Group8)

**Team:** Aljohara Alsultan, Aljudi Altorkistani, Norah Aljayan, Ghada Alqahtani
**Supervisor:** Dr. Arwa Alsultan

---

## Contents

1. [Submission package](#1-submission-package)
2. [Installing and running the app](#2-installing-and-running-the-app-no-emulator-needed)
3. [Testing information](#3-testing-information)
4. [About the project](#4-about-the-project)
5. [Running from source](#5-running-from-source)
6. [Building the APK](#6-building-the-apk)
7. [Automated tests](#7-automated-tests)
8. [Hosting the backend](#8-hosting-the-backend)

---

## 1. Submission package

| Item | What it is |
| --- | --- |
| `Group8_loadout_Executable.apk` | The Android app, ready to install on a phone (also on [Google Drive](https://drive.google.com/drive/folders/1P23zr9zsTZiU1M2SY1-SKEMSMYJrYPKh?usp=drive_link)) |
| `Group8_loadout_Software/` | Full source code (Flutter app, Node.js backend, Python recommender), with this README |
| `Group8_loadout_UserGuide.pdf` | User guide |
| `Group8_loadout_VideoDemo.mp4` | Video demo of the app |

---

## 2. Installing and running the app (no emulator needed)

Requirements: an Android phone (Android 7.0 or newer) with an internet connection.

**Download the APK:** [Google Drive folder](https://drive.google.com/drive/folders/1P23zr9zsTZiU1M2SY1-SKEMSMYJrYPKh?usp=drive_link)

1. On the phone, open the Google Drive link above and download `Group8_loadout_Executable.apk`. (Alternatively, copy
   the APK from this submission package to the phone by email or a USB cable.)
2. On the phone, open the file (from the **Files** app or the download notification).
3. If Android says it can't install apps from this source, tap **Settings**, turn on **Allow from this source**, go
   back and tap **Install**.
4. If Google Play Protect warns about an unknown app, tap **More details → Install anyway**. This appears for any app
   that isn't from the Play Store.
5. Open **loadout** and log in with the test account below, or tap **Get Started** to create a new account.

The app connects to our hosted backend automatically; nothing needs to be configured on the phone.

---

## 3. Testing information

**Test account:** the login details are provided in the submission package's README (they are not published here).
The login screen accepts an email or a username.

The test account has enough data to show every feature straight away:

- **Endgame (yearly summary):** the account has early access, so its Endgame summary can be viewed now.
- **Player archetype:** enough games are logged for the archetype to be assigned.
- **Friends:** friends are already added, so the friends activity feed and friend profiles have content.

A newly created account starts empty: the recommendations and archetype appear after at least 5 games are logged.

**Backend URL:** [https://loadout-bs3e.onrender.com](https://loadout-bs3e.onrender.com/)
Opening it in a browser shows `{"message":"Loadout API is running"}` when the server is up. It is hosted on a free
plan; if it has been idle, the first request can take up to a minute while it wakes up.

---

## 4. About the project

Modern gamers often play across multiple platforms such as PlayStation, Xbox, Steam, Nintendo, and mobile devices.
Since each platform stores player progress separately, gaming data becomes fragmented and difficult to manage.

loadout addresses this by providing a centralized platform where users can:

- Track gameplay activity across multiple platforms
- Manage achievements and trophies
- Record playtime and progress
- Create custom game lists
- Rate and review games
- Receive personalized game recommendations
- View yearly gaming summaries and player insights
- Interact with friends through activity feeds

### Technologies used

| Area | Technologies |
| --- | --- |
| Frontend | Flutter, Dart |
| Backend | Node.js, Express.js |
| Recommender & analytics | Python, FastAPI, scikit-learn, pandas, NumPy |
| Database & cloud services | Supabase (PostgreSQL), Firebase Authentication, Firebase Storage, Cloudinary, Render |
| External APIs | RAWG API, IGDB API, OpenAI API |
| Development tools | GitHub, Visual Studio Code, Android Studio |

### Project structure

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

## 5. Running from source

The APK uses the hosted backend, so this section is only needed to build or run the project yourself.

**Prerequisites:** Flutter 3.41 (Dart 3.11), Node.js 20 or newer, Python 3.11, and an Android emulator or phone.

**Secret files (not included).** For security, these files are not in this folder or the GitHub repository; the
team can provide them on request:

```
backend/.env
backend/serviceAccountKey.json
backend/recommender/.env
flutter/lib/firebase_options.dart
flutter/android/app/google-services.json
flutter/ios/Runner/GoogleService-Info.plist   (iOS only)
```

To get the code from GitHub instead of this folder:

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

By default the app talks to `http://10.0.2.2:3000`, the Android emulator's address for your computer (the local
backend above). To point it at another backend, such as the hosted one or your computer's IP from a physical phone:

```bash
flutter run --dart-define=API_BASE_URL=https://loadout-bs3e.onrender.com
flutter run --dart-define=API_BASE_URL=http://<your-computer-ip>:3000
```

---

## 6. Building the APK

```bash
cd flutter
flutter build apk --release --dart-define=API_BASE_URL=https://loadout-bs3e.onrender.com
```

The APK is written to `flutter/build/app/outputs/flutter-apk/app-release.apk`.

---

## 7. Automated tests

```bash
cd backend && npm test                                                      # Node.js API
cd backend/recommender && pip install -r requirements-dev.txt && pytest     # recommender
cd flutter && flutter test                                                  # Flutter app
```

---

## 8. Hosting the backend

The backend runs on Render as one Docker service (`Dockerfile`, `start.sh`): the Node API is public, and the Python
recommender listens only on `127.0.0.1:8000` inside the same container, so only Node can reach it.

1. In Render, create a **Web Service** from the repository with **Language: Docker**, branch `main`, the root
   directory left empty, and the **Free** instance type.
2. Add the environment variables from `backend/.env`, plus `PORT=10000`. Set `STEAM_CALLBACK_ORIGIN` to the service's
   Render URL.
3. Under **Environment > Secret Files**, add `serviceAccountKey.json` with the Firebase Admin key.
4. Set the health check path to `/`. After deploying, `https://<service>.onrender.com/` returns
   `{"message":"Loadout API is running"}`.

Free services sleep after 15 minutes without requests. An uptime monitor (e.g. UptimeRobot) requesting `/` every
10 minutes keeps it awake.

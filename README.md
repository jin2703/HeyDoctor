# Hey Doctor

Hey Doctor is a Flutter + FastAPI MVP for short-term foreign visitors who need clinic guidance in Korea.

## What is included

- Flutter Material 3 app with signup/login, language selection, symptom selection, sorting, and hospital detail views
- SQLite-backed signup/login with PBKDF2 password hashing and bearer-token protected language updates
- Feature-first Flutter structure using Riverpod for search state and GoRouter for auth/search routing
- Android GPS permission flow through a Flutter MethodChannel, with a Seoul City Hall fallback for unsupported platforms
- FastAPI endpoints for `/auth/signup`, `/auth/login`, `/hospitals`, `/hospital/{id}`, and `/health`
- Kakao local search integration with resilient fallback sample clinics
- HIRA hospital profile integration through `hospInfoServicev2/getHospBasisList`
- HIRA-style price range matching with string similarity and department average fallback
- Korean/English language setting for account flow and core search UI

## Run the backend

```bash
cd backend
python -m venv .venv
.venv\Scripts\activate
pip install -r requirements.txt
uvicorn app.main:app --host 127.0.0.1 --port 8000 --reload
```

## Run the Flutter app

```bash
flutter pub get
flutter run
```

Android emulators call the backend through `http://10.0.2.2:8000`; web, Windows, macOS, and Linux use `http://127.0.0.1:8000`.

## Environment

Backend secrets live in `backend/.env` and are ignored by git.

```env
KAKAO_REST_API_KEY=your-kakao-rest-api-key
HIRA_API_KEY=your-hira-api-key
HIRA_ENDPOINT=https://apis.data.go.kr/B551182/hospInfoServicev2
JWT_SECRET=replace-with-a-random-secret
DATABASE_URL=sqlite:///./hey_doctor.db
ALLOWED_ORIGINS=http://localhost:3000,http://127.0.0.1:3000
```

## Verification

```bash
dart analyze
flutter test
flutter build apk --debug
```

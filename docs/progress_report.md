# Hey Doctor 진행상황 정리

작성일: 2026-05-10

## 1. 프로젝트 개요

Hey Doctor는 한국 의료 시스템에 익숙하지 않은 단기 외국인 방문자가 증상을 선택하면 가까운 병원과 예상 진료비 범위를 확인할 수 있는 Flutter + FastAPI 기반 MVP입니다.

현재 구현은 다음 흐름을 기준으로 진행되었습니다.

1. 앱 실행
2. 회원가입/로그인 또는 게스트 진입
3. 진료과/증상 선택
4. 위치 수집
5. 백엔드 병원 검색 API 호출
6. 카카오맵 기반 병원 데이터와 HIRA 스타일 가격 데이터 병합
7. 거리순/가격순 정렬
8. 병원 목록 및 상세 정보 표시

## 2. 현재 프로젝트 구조

프로젝트 루트:

```text
C:\Users\Leesa\Documents\New project
```

주요 폴더:

```text
lib/        Flutter 앱 코드
backend/    FastAPI 백엔드 코드
android/    Android 실행/권한/네이티브 채널 코드
ios/        iOS 설정
test/       Flutter 위젯 테스트
docs/       프로젝트 문서
```

Android Studio에서는 `pubspec.yaml`이 있는 프로젝트 루트 폴더를 열면 됩니다.

## 3. 구현 완료 항목

### Flutter 앱

- Material 3 기반 UI 구성
- `GoRouter` 기반 화면 라우팅 구성
  - `/auth`
  - `/search`
- `Riverpod` 기반 병원 검색 상태 관리
- 회원가입/로그인 화면 구현
- 회원가입 시 언어 선택 UI 구현
- 게스트 진입 기능 구현
- 진료과 아이콘 기반 홈 화면 구현
- 증상 체크박스 선택 UI 구현
- 증상 최대 3개 선택 제한 구현
- 병원 찾기 버튼 구현
- 거리순/가격순 정렬 UI 구현
- 병원 목록 카드 UI 구현
- 병원 상세 bottom sheet 구현
- 백엔드 `/hospitals`, `/hospital/{id}` API 연동

### 위치 기능

- Android 위치 권한 설정 추가
- Flutter `MethodChannel` 기반 Android 위치 요청 구현
- Android에서 최근 GPS/network 위치 조회
- 위치 수집 실패 또는 미지원 플랫폼에서는 서울시청 좌표 fallback 적용

현재 Android Emulator에서는 백엔드 접속 주소로 `http://10.0.2.2:8000`을 사용합니다.

### FastAPI 백엔드

- `/health` 상태 확인 API 구현
- `/auth/signup` 회원가입 API 구현
- `/auth/login` 로그인 API 구현
- `/hospitals` 병원 목록 조회 API 구현
- `/hospital/{id}` 병원 상세 조회 API 구현
- 증상 코드에서 진료과로 매핑하는 핵심 로직 구현
- 카카오맵 Local Search API 연동 구조 구현
- 카카오 API 키가 없거나 요청 실패 시 fallback 병원 데이터 반환
- HIRA 스타일 가격 범위 서비스 구현
- 병원명 문자열 유사도 기반 가격 데이터 매칭 구현
- 병원별 정확 매칭 실패 시 진료과 평균 가격 fallback 적용
- 거리순/가격순 정렬 구현

## 4. 증상-진료과 매핑

현재 백엔드 기준 매핑:

```text
tooth_pain   -> 치과
skin_rash    -> 피부과
fever        -> 내과
eye_pain     -> 안과
ear_pain     -> 이비인후과
sore_throat  -> 이비인후과
stomachache  -> 내과
headache     -> 내과
cough        -> 내과
sprain       -> 정형외과
```

## 5. 주요 파일

Flutter:

```text
lib/app.dart
lib/main.dart
lib/features/auth/presentation/auth_screen.dart
lib/features/auth/data/auth_api_client.dart
lib/features/search/presentation/search_screen.dart
lib/features/search/application/search_controller.dart
lib/features/search/data/hospital_api_client.dart
lib/features/search/data/location_service.dart
lib/features/search/models/hospital_result.dart
lib/features/hospital/presentation/hospital_detail_sheet.dart
lib/features/symptoms/data/symptom_catalog.dart
```

Backend:

```text
backend/app/main.py
backend/app/api/auth.py
backend/app/api/hospitals.py
backend/app/models/schemas.py
backend/app/services/departments.py
backend/app/services/hospital_service.py
backend/app/services/kakao_service.py
backend/app/services/hira_service.py
backend/app/services/pricing_service.py
```

Android:

```text
android/app/src/main/AndroidManifest.xml
android/app/src/main/kotlin/com/example/hey_doctor/MainActivity.kt
```

## 6. 실행 방법

### 백엔드 실행

Android Studio 터미널 또는 PowerShell에서:

```powershell
cd "C:\Users\Leesa\Documents\New project\backend"
.\.venv\Scripts\python.exe -m uvicorn app.main:app --host 127.0.0.1 --port 8000 --reload
```

상태 확인:

```text
http://127.0.0.1:8000/health
```

정상 응답:

```json
{
  "status": "ok"
}
```

### Android Studio에서 앱 실행

1. Android Studio 실행
2. `C:\Users\Leesa\Documents\New project` 폴더 열기
3. `pubspec.yaml`이 보이는지 확인
4. Android Emulator 실행
5. 상단 기기 선택에서 Android Emulator 선택
6. `lib/main.dart` 실행

터미널에서 실행할 수도 있습니다.

```powershell
cd "C:\Users\Leesa\Documents\New project"
flutter pub get
flutter run
```

## 7. 검증 완료

다음 검증을 완료했습니다.

```powershell
flutter pub get
dart analyze
flutter test
flutter build apk --debug
```

결과:

- `dart analyze`: No issues found
- `flutter test`: All tests passed
- `flutter build apk --debug`: 성공
- FastAPI `/health`: 정상
- FastAPI `/hospitals`: 정상
- FastAPI `/hospital/{id}`: 정상

Android Emulator에도 debug APK 설치 및 실행까지 확인했습니다.

## 7-1. 2026-05-10 추가 진행: HIRA 병원정보 API 실제 연동

건강보험심사평가원 병원정보서비스 v2를 백엔드에 연결했습니다.

사용 endpoint:

```text
https://apis.data.go.kr/B551182/hospInfoServicev2/getHospBasisList
```

구현 내용:

- `HIRA_ENDPOINT` 환경변수 추가
- HIRA XML 응답 파서 구현
- `getHospBasisList` 응답의 병원명, 주소, 전화번호, 좌표, 거리, 요양기호 수집
- 진료과별 HIRA 진료과목 코드 매핑 추가
- HIRA 병원정보를 병원 목록의 우선 데이터 소스로 사용
- 카카오 병원정보는 HIRA 결과와 문자열 유사도 기반으로 병합
- HIRA 결과가 없거나 API 호출이 실패하면 카카오/fallback 데이터로 대체
- API 응답에 `data_source` 필드 추가
  - `hira`
  - `kakao`
  - `merged`
  - `fallback`
- Flutter 병원 카드와 상세 화면에 병원정보 출처 표시 추가

주의:

- 현재 연결한 `hospInfoServicev2`는 병원 기본정보 API입니다.
- 이 endpoint 자체는 병원별 진료비를 직접 제공하지 않습니다.
- 따라서 병원 기본정보는 실제 HIRA API를 사용하고, 가격은 기존처럼 HIRA 스타일 가격 매칭 또는 진료과 평균 가격 범위로 안내합니다.

추가 검증:

```powershell
dart analyze
flutter test
flutter build apk --debug
```

결과:

- HIRA 실 API 호출 정상
- `/hospitals`에서 `data_source: hira` 병원 목록 반환 확인
- `/hospital/{id}` 상세 조회 정상
- Flutter 분석 및 테스트 통과
- Android debug APK 빌드 성공

## 7-2. 2026-05-10 추가 진행: 회원가입/로그인 및 언어 설정 구현

기존 인증 기능은 API 응답 형태만 있는 MVP mock에 가까웠습니다. 이번 단계에서 실제 저장과 검증이 가능한 형태로 보강했습니다.

구현 내용:

- SQLite 기반 사용자 저장소 추가
- 회원가입 시 이메일, 비밀번호 해시, salt, 선호 언어 저장
- 비밀번호는 PBKDF2-HMAC-SHA256 방식으로 해시 처리
- 이메일 중복 가입 시 409 응답 반환
- 로그인 시 저장된 비밀번호 해시 검증
- 잘못된 비밀번호 로그인 시 401 응답 반환
- Bearer token 생성 및 검증
- `/auth/me` API 추가
- `/auth/me/language` API 추가
- 지원 언어를 영어(`en`)와 한국어(`ko`)로 제한
- Flutter 인증 상태를 Riverpod으로 관리
- 로그인 후 계정 화면에서 언어 설정 변경 가능
- 게스트 진입 시에도 현재 앱 언어 상태 반영
- 검색 화면 핵심 문구와 증상/진료과 표시를 영어/한국어에 맞게 전환

검증:

```powershell
dart analyze
flutter test
flutter build apk --debug
```

추가 API 스모크 테스트 결과:

- 회원가입 200
- 로그인 200
- 잘못된 비밀번호 로그인 401
- 로그인 토큰 기반 언어 변경 200

## 8. 현재 한계

- HIRA 병원 기본정보 API는 실제 연동되었습니다.
- 병원별 정확 진료비 API는 아직 별도 endpoint 조사가 필요합니다.
- 현재 가격은 HIRA 스타일 mock price record와 진료과 평균 가격 fallback을 사용합니다.
- 인증은 SQLite 기반으로 동작하지만, 운영용 DB/PostgreSQL 전환과 refresh token 저장은 아직 구현 전입니다.
- Android 위치는 최근 위치를 조회하는 방식입니다. 실시간 단일 위치 업데이트는 다음 단계에서 보강할 수 있습니다.
- 실물 Android 기기에서 실행하려면 백엔드 base URL을 PC의 LAN IP로 바꾸거나 별도 네트워크 설정이 필요합니다.

## 9. 다음 개발 추천 순서

1. 병원별 진료비를 제공하는 HIRA 또는 비급여 진료비 API endpoint 조사 및 연동
2. 병원명 정규화 및 문자열 유사도 매칭 고도화
3. 운영용 PostgreSQL 기반 사용자 계정 저장
4. 로그인 토큰 로컬 저장 및 자동 로그인
5. 다국어 UI 리소스 분리
6. 병원 상세 화면에 지도 열기 기능 추가
7. 실제 GPS 단일 업데이트 방식으로 위치 정확도 개선
8. API 에러 상태별 사용자 메시지 정리
9. 화면별 위젯 테스트 추가
10. 배포용 Android applicationId 변경

## 10. 요약

현재 Hey Doctor는 MVP 기준으로 앱 실행, 인증 진입, 증상 선택, 위치 기반 병원 검색, 가격 범위 표시, 정렬, 상세 조회까지 연결된 상태입니다.

백엔드와 Flutter 앱 모두 실행 가능한 상태이며, Android Emulator에서 설치 및 실행도 확인했습니다.

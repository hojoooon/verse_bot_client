# 성경 구절 추천 챗봇 (Verse Bot Client)

Flutter로 개발된 성경 구절 추천 및 성경 읽기 모바일 애플리케이션입니다. AI 기반 성경 구절 추천 기능과 한글 성경 전체를 읽을 수 있는 기능을 제공합니다.

## 주요 기능

### 1. AI 성경 구절 추천
- 사용자의 현재 상황이나 고민을 입력하면 AI가 적절한 성경 구절을 추천
- 실시간 채팅 인터페이스로 대화형 상담 제공
- 추천 구절에 대한 설명과 함께 제공
- 채팅 기록 초기화 기능

### 2. 성경 읽기
- 구약/신약 구분된 성경 66권 전체 제공
- 장별 구절 읽기 기능
- 오늘의 말씀 (랜덤 구절) 기능
- 성경 전체 검색 기능
- 책별, 장별 네비게이션

### 3. 검색 기능
- 키워드 기반 성경 구절 검색
- 검색 결과에서 바로 해당 구절로 이동 가능
- 최대 100개 결과 표시

## 기술 스택

### Frontend (Flutter)
- **Flutter SDK**: ^3.9.0
- **상태 관리**: Provider (^6.1.5+1)
- **HTTP 통신**: http (^1.5.0)
- **UI**: Material Design

### Architecture
- **MVVM 패턴** 사용
  - Model: [bible_verse.dart](lib/model/bible_verse.dart), [message.dart](lib/model/message.dart), [bible_book.dart](lib/model/bible_book.dart)
  - View: [chat_screen.dart](lib/screen/chat_screen.dart), [bible_reader_screen.dart](lib/screen/bible_reader_screen.dart), [main_screen.dart](lib/screen/main_screen.dart)
  - ViewModel: [chat_viewmodel.dart](lib/viewmodel/chat_viewmodel.dart), [bible_viewmodel.dart](lib/viewmodel/bible_viewmodel.dart)

### Backend API
- Flask 기반 REST API (별도 서버 필요)
- 엔드포인트: `http://127.0.0.1:8000/recommend_verse`

## 프로젝트 구조

```
lib/
├── main.dart                          # 앱 진입점
├── model/                             # 데이터 모델
│   ├── bible_book.dart               # 성경 책 모델
│   ├── bible_verse.dart              # 성경 구절 모델
│   └── message.dart                  # 채팅 메시지 모델
├── screen/                            # 화면
│   ├── main_screen.dart              # 메인 화면 (네비게이션)
│   ├── chat_screen.dart              # 구절 추천 채팅 화면
│   ├── bible_reader_screen.dart      # 성경 읽기 메인 화면
│   ├── chapter_list_screen.dart      # 장 목록 화면
│   └── bible_chapter_screen.dart     # 장 읽기 화면
├── viewmodel/                         # 비즈니스 로직
│   ├── chat_viewmodel.dart           # 채팅 뷰모델
│   └── bible_viewmodel.dart          # 성경 뷰모델
├── service/                           # 서비스 레이어
│   ├── api_service.dart              # API 통신 서비스
│   └── bible_service.dart            # 성경 데이터 서비스
└── components/                        # 재사용 가능한 컴포넌트
    ├── message_bubble.dart           # 채팅 말풍선
    ├── bible_search_tab.dart         # 검색 탭
    └── random_verse_dialog.dart      # 랜덤 구절 다이얼로그

assets/
└── data/
    └── korean_bible.json             # 한글 성경 전체 데이터
```

## 설치 및 실행

### 사전 요구사항
- Flutter SDK 3.9.0 이상
- Dart 3.9.0 이상
- iOS Simulator 또는 Android Emulator
- Backend API 서버 (별도 설정 필요)

### 설치 방법

1. 저장소 클론
```bash
git clone <repository-url>
cd verse_bot_client
```

2. 의존성 설치
```bash
flutter pub get
```

3. Backend API 서버 설정
- [api_service.dart](lib/service/api_service.dart) 파일에서 `baseUrl`을 실제 서버 주소로 변경
```dart
static const String baseUrl = 'http://your-server-url:port';
```

4. 앱 실행
```bash
flutter run
```

### 플랫폼별 실행

iOS:
```bash
flutter run -d ios
```

Android:
```bash
flutter run -d android
```

## 주요 화면 설명

### 메인 화면 (MainScreen)
- 하단 네비게이션 바를 통해 두 개의 주요 기능 간 전환
- 구절 추천 탭
- 성경 읽기 탭

### 구절 추천 화면 (ChatScreen)
- 채팅 인터페이스로 사용자 입력 받음
- API를 통해 AI 추천 구절 받음
- 메시지 버블로 대화 표시
- 로딩 상태 표시

### 성경 읽기 화면 (BibleReaderScreen)
- 3개 탭: 구약, 신약, 검색
- 성경 66권 목록 표시
- 오늘의 말씀 (랜덤 구절) 기능
- 책 선택 시 장 목록으로 이동

### 장 읽기 화면 (BibleChapterScreen)
- 선택한 장의 모든 구절 표시
- 절 번호와 함께 본문 표시
- 이전/다음 장 네비게이션

## API 명세

### POST /recommend_verse
성경 구절 추천 요청

**Request:**
```json
{
  "message": "오늘 힘든 일이 있었어요"
}
```

**Response:**
```json
{
  "result": {
    "book_name": "요한복음",
    "chapter": "14",
    "section": "27",
    "verse": "평안을 너희에게 끼치노니...",
    "explanation": "이 구절은 어려움 속에서도..."
  }
}
```

## 데이터 구조

### BibleBook (성경 책)
```dart
{
  "id": 1,
  "name": "창세기",
  "shortName": "창",
  "chapters": 50,
  "testament": 1  // 1: 구약, 2: 신약
}
```

### BibleVerse (성경 구절)
```dart
{
  "book": 1,
  "chapter": 1,
  "verse": 1,
  "text": "태초에 하나님이 천지를 창조하시니라"
}
```

### Message (채팅 메시지)
```dart
{
  "id": "timestamp",
  "content": "메시지 내용",
  "type": MessageType.user / MessageType.bot,
  "timestamp": DateTime,
  "bibleSuggestion": BibleSuggestion?
}
```

## 주요 기능 설명

### 상태 관리 (Provider)
- `ChatViewModel`: 채팅 메시지 관리, API 통신, 로딩 상태
- `BibleViewModel`: 성경 데이터 로드, 검색, 장 네비게이션

### 로컬 데이터
- [korean_bible.json](assets/data/korean_bible.json): 한글 성경 전체 데이터
- 앱 시작 시 메모리에 로드하여 빠른 접근 제공
- 오프라인 성경 읽기 지원

### UI/UX 특징
- Material Design 기반
- 브라운 계열 컬러 테마
- 반응형 UI
- 부드러운 애니메이션
- 로딩 인디케이터
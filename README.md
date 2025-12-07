# 학습 플래너 & 타이머 앱

학습 계획 기반 플래너와 집중 타이머를 통합한 Flutter 앱입니다.

## 주요 기능

- **학습 계획 관리**: 계획 생성, 편집, 삭제 (과목별/날짜별)
- **뽀모도로 타이머**: 집중/휴식 모드, 반복 기능
- **학습 통계 시각화**: 주간/월간 학습 시간 그래프
- **알림 기능**: 타이머 종료 알림, 학습 리마인더

## 기술 스택

- **프레임워크**: Flutter 3.x
- **상태관리**: Riverpod 2.x
- **데이터베이스**: 
  - 로컬: SQLite (sqflite)
  - 클라우드: Firebase Firestore
- **주요 패키지**:
  - fl_chart: 차트 시각화
  - freezed: 불변 데이터 클래스
  - intl: 날짜/시간 포맷팅
  - table_calendar: 캘린더 위젯
  - flutter_local_notifications: 로컬 알림

## 프로젝트 구조

```
lib/
├── models/              # 데이터 모델 (Plan, TimerSession, UserStats)
├── data_sources/        # 데이터 소스 (SQLite, Firestore)
│   └── local/
├── repositories/        # Repository 인터페이스 및 구현체
├── providers/           # Riverpod Provider/Notifier
├── screens/             # 화면 (UI)
├── services/            # 서비스 (알림 등)
├── utils/               # 유틸리티 함수
└── constants/           # 상수 정의
```

## 아키텍처

4계층 구조로 설계되었습니다:

1. **UI (Screen/Widget)**: 사용자 인터페이스
2. **State (Riverpod Provider/Notifier)**: 상태 관리
3. **Repository (Interface)**: 데이터 접근 추상화
4. **Data Source (SQLite, Firestore)**: 실제 데이터 저장소

## 설치 및 실행

1. 의존성 설치:
```bash
flutter pub get
```

2. 코드 생성 (Freezed 파일):
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

3. 앱 실행:
```bash
flutter run
```

## 데이터 모델

### Plan (학습 계획)
- id, title, subject, date, targetTime, actualTime

### TimerSession (타이머 기록)
- id, startTime, endTime, mode (focus/break), planId

### UserStats (사용자 통계)
- weeklyTotal, monthlyTotal, streak

## 라이선스

이 프로젝트는 개인 학습 목적으로 제작되었습니다.

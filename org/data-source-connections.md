---
type: org
slug: data-source-connections
aliases: ['원본 데이터 소스 연동', '데이터 소스 연동', '커넥터 연동']
tags: ['agent']
updated: 2026-12-02
---

# 원본 데이터 소스 연동

회사의 기존 히스토리가 담긴 원본 데이터 소스 — 슬랙, 노션, 구글 드라이브, 메일,
구글 캘린더 — 를 에이전트가 검색할 수 있도록 각자의 환경에 연동하는 방법을
정리하는 페이지. 무엇이 어디에 있고 어떻게 검색하는지는
[[org/data-source-search]]가 다루고, 이 페이지는 그 전제가 되는 연동 절차만 다룬다.

연동은 각 사용자의 계정으로 직접 해야 하는 1회성 셋업이다. 접근 범위는 인증한
계정의 권한 그대로다. 본인이 볼 수 없는 워크스페이스·메일·파일은 에이전트도 볼 수
없다.

## State

- Status: active — Claude의 슬랙·노션·구글 워크스페이스 연동 방법 기재 완료.
  Codex의 일반 커넥터 연동 방법은 기재 예정.

## 공통 사전 요구사항

- 회사 데이터 소스에는 개인 계정이 아니라 회사 계정으로 로그인한다.
- Team·Enterprise 환경에서는 조직 관리자가 커넥터를 먼저 허용해야 할 수 있다.
- 연동 후 에이전트에게 실제 검색을 한 번 요청해 올바른 계정·워크스페이스가
  선택됐는지 확인한다.
- 커넥터는 사용자의 기존 권한을 그대로 상속한다. 커넥터 연동으로 새로운
  문서·채널 권한이 생기지는 않는다.

## 슬랙

- 연동 방법 (클로드): 노션과 같다 — 클로드 데스크톱 앱(또는 claude.ai 웹)에서
  설정 → 커넥터(Connectors) → Slack 추가 → OAuth로 회사 슬랙 워크스페이스에
  로그인해 허용한다.
- 연동 방법 (코덱스): (기재 예정)

## 노션

- Claude 또는 Claude Desktop에서 `Customize → Connectors`로 이동해 Notion
  커넥터를 추가하고 OAuth 인증을 진행한다.
- OAuth 화면에서 개인 워크스페이스가 기본 선택될 수 있으므로 반드시 **회사
  워크스페이스**를 선택한다.
- 연결 후 새 대화에서 “현재 연결된 Notion 워크스페이스를 확인해줘”라고 요청해
  회사 워크스페이스가 맞는지 검증한다. 개인 워크스페이스로 연결됐다면 그대로
  사용하지 않고 연결을 해제한 뒤 다시 인증한다.
- 원격 커넥터는 Claude·Claude Desktop·Claude Code 등 지원되는 Claude 환경에서
  같은 계정으로 사용할 수 있다.
- 인증 오류가 발생하면 `Customize → Connectors`에서 Notion을 재연결한다.

공식 안내:
[Notion Connector](https://claude.com/connectors/notion) ·
[Claude 커넥터 시작하기](https://claude.com/docs/connectors/getting-started)

## 구글 드라이브

- 연동 방법 (클로드): 클로드 데스크톱 앱(또는 claude.ai 웹)에서 설정 →
  커넥터(Connectors) → Google Drive 추가 → 구글 OAuth. 계정 선택 화면에서 개인
  계정이 아니라 **회사 계정(@<회사 도메인>)**을 선택한다.
- 연동 방법 (코덱스): (기재 예정)

## 메일

- Claude 또는 Claude Desktop에서 `Customize → Connectors`로 이동해 Google
  Workspace의 Gmail 커넥터를 추가하고 Google OAuth 인증을 진행한다.
- 계정 선택 화면에서는 개인 Gmail이 아니라 **회사 계정(@<회사 도메인>)**을
  선택한다.
- Team·Enterprise에서는 Owner 또는 Primary Owner가 조직 수준에서 Google
  Workspace 커넥터를 먼저 활성화해야 할 수 있다.
- `Access blocked` 오류가 발생하면 Google Workspace 관리자가 Claude를 신뢰할 수
  있는 OAuth 앱으로 허용해야 한다.
- Claude는 메일 검색·본문 읽기·라벨 및 스레드 조회·초안 작성을 지원한다. 첨부파일은
  메타데이터까지만 보이고 내용은 직접 읽을 수 없을 수 있으므로, 첨부 원본이
  필요하면 Gmail이나 Drive에서 별도로 확인한다.
- Claude가 작성한 메일은 초안이며 직접 발송하지 않는다.
- 인증 오류가 발생하면 `Customize → Connectors`에서 Google 연결을 해제한 뒤
  재인증한다.

공식 안내:
[Google Workspace 커넥터](https://support.claude.com/en/articles/10166901-use-google-workspace-connectors)

## 구글 캘린더

- 연동 방법 (클로드): 클로드 데스크톱 앱(또는 claude.ai 웹)에서 설정 →
  커넥터(Connectors) → Google Calendar 추가 → 구글 OAuth. 드라이브·메일과
  마찬가지로 **회사 계정(@<회사 도메인>)**을 선택한다.
- 연동 방법 (코덱스): (기재 예정)

## Open Threads

- Codex 등 Claude 외 도구에서의 연동 방법을 기재한다.
- `@<회사 도메인>`을 실제 회사 메일 도메인으로 바꾼다.

## See Also

- [[org/data-source-search]]

---

## Timeline

- 2026-12-02 — 생성. 참조 워크스페이스의 연동 문서에서 회사 고유 정보(워크스페이스
  이름, 메일 도메인, 사내 전용 도구 연동)를 걷어내고 Claude 커넥터 연동 절차만
  옮김. 연동 절차 자체는 원 문서에서 2026-08-06~08-10에 Claude 공식 커넥터 문서로
  확인된 내용이다. [Source: user]

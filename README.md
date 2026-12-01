# npartners

npartners는 TBD에 집중하는 VC입니다. 어떤 회사를 왜 검토했고, 누구를 만나 무슨
이야기를 들었고, 어떤 근거로 판단했는지 — 일에 필요한 컨텍스트가 노션, 슬랙, 메일, 그리고
각자의 머릿속에 흩어져 있습니다. 그래서 에이전트에게 일을 맡길 때마다 배경 설명을 처음부터
다시 해줘야 했고, 그렇게 모아 준 컨텍스트는 일이 끝나면 대화와 함께 사라졌습니다.

`npartners`는 이 문제를 풀기 위한 사내 공용 저장소입니다. 일하며 얻는 지식을 마크다운
페이지로 이곳에 모으고, 구성원 모두가 함께 읽고 갱신합니다.

이렇게 모아 두면 순환이 생깁니다. 어떤 AI 도구를 쓰든 — Claude Code, Codex, 터미널,
Obsidian — 에이전트는 여기 쌓인 컨텍스트에서 일을 시작하고, 일하며 새로 알게 된 사실을
기록 규칙에 따라 다시 여기에 남깁니다. 다음 업무는 그 위에서 시작합니다. 이렇게 쓸수록
컨텍스트가 복리로(compounding) 쌓이는 지식 체계를 만드는 것이 이 저장소의 목적입니다.

쌓이는 것은 지식만이 아닙니다. 에이전트에게 일을 시키는 방식도 스킬로 쌓입니다. 누군가
다듬은 워크플로우가 `.claude/skills/`에 공용 스킬로 들어오고, 저장소를 pull 하면 누구나
같은 스킬로 일할 수 있습니다.

## 사용 방법

이 저장소는 기본적으로 에이전트를 통해 사용합니다. 에이전트가 따르는 원칙과 절차는
[CLAUDE.md](CLAUDE.md)에 있습니다(`AGENTS.md`는 같은 파일을 가리키는 심링크입니다).
페이지를 어느 폴더에 두는지는 [RESOLVER.md](RESOLVER.md), 페이지의 형식은
[schema.md](schema.md)가 정의합니다.

## Git Autopilot

Git Autopilot은 팀원이 별도의 Git 조작 없이 저장소를 양방향으로 동기화하게 해주는
백그라운드 작업입니다. macOS는 launchd, Windows는 작업 스케줄러를 사용합니다. 권장
설정은 10분마다 다음을 실행합니다.

1. 로컬 변경(`.gitignore` 대상 제외)을 모두 커밋합니다. 커밋 메시지는
   `autopilot: <컴퓨터 이름> <시각>`입니다.
2. `git pull --rebase --autostash origin main`으로 원격 변경을 받습니다.
3. 원격에 없는 커밋을 `git push origin main`으로 올립니다.

따라서 저장소에 저장된 파일은 최대 10분 안에 팀 전체에 공유됩니다. 공유하면 안 되는
파일은 저장소 밖에 두거나 `.gitignore`에 넣어야 합니다.

### 설치

에이전트에게 다음과 같이 요청합니다.

> npartners를 최신화한 뒤 Git Autopilot 설치 상태를 확인해줘. 미설치이거나 실행
> 주기가 10분이 아니면 10분 주기로 설치해줘.

macOS에서 직접 설치하려면 저장소 루트에서 다음 명령을 실행합니다.

```bash
./scripts/git-autopilot install 600
```

설치하면 macOS의 launchd에 등록되며 로그인 후에도 10분마다 자동으로 실행됩니다.

Windows에서는 Git for Windows를 설치하고 해당 저장소의 Git 인증을 마친 뒤,
저장소 루트의 PowerShell에서 다음 명령을 실행합니다.

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\git-autopilot.ps1 install 600
```

현재 Windows 사용자의 작업 스케줄러에 등록되어 로그인 중에 동작하며, 실행 창은
숨겨집니다. 첫 실행은 1분 이내, 이후 10분 간격이며 다시 로그인할 때도 실행합니다.
5분 간격이 필요하면 `600` 대신 `300`을 지정합니다. Windows 스크립트의 기본값은
600초입니다. 재실행하면 해당 저장소의 기존 작업을 갱신합니다.

`main`이 아닌 브랜치에서는 자동 동기화를 건너뜁니다. 충돌, 진행 중인 rebase·merge·
cherry-pick 등이나 Git 잠금 파일이 있으면 push하지 않고 작업을 멈춘 뒤 상태에 기록합니다.
Windows 충돌 알림은 한 번 표시하며, Windows 알림 설정에 따라 보이지 않을 수 있으므로
`status`에서도 확인할 수 있습니다. 인증이 만료되면 백그라운드 로그인 창을 띄우지 않고
실패를 기록합니다. 자세한 내용은 [Windows 사용법](scripts/git-autopilot-windows.md)을 참고하세요.

Git이 자동으로 병합할 수 있는 변경은 별도 알림 없이 반영합니다. 같은 부분을 서로 다르게
수정해 자동 병합할 수 없으면 다음 알림이 표시됩니다.

> 앱에서 “Git Autopilot 충돌 해결해줘”라고 요청하세요.

상태 확인과 제거는 다음 명령을 사용합니다.

```bash
./scripts/git-autopilot status
./scripts/git-autopilot uninstall
```

Windows:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\git-autopilot.ps1 status
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\git-autopilot.ps1 uninstall
```

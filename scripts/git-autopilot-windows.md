# Git Autopilot for Windows

Windows 10/11, Windows PowerShell 5.1 이상, Git for Windows가 필요합니다.
GitHub 인증은 본인 계정으로 미리 완료해야 합니다. 별도 Python 설치는 사용에 필요하지 않습니다.

## 설치

저장소 루트에서:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\git-autopilot.ps1 install 600
```

기본값은 600초(10분), 최소 60초, 최대 86400초입니다. 5분이면 300을 사용합니다.
macOS 기존 스크립트는 기본값 300초이며 README의 권장 명령은 600초입니다.
Windows는 README 권장 주기를 기본값으로 사용합니다.

도구를 따로 내려받았다면 대상 저장소 경로를 지정합니다.

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\git-autopilot.ps1 install 600 -Repo 'C:\work\npartners'
```

대상은 저장소 최상위 폴더여야 합니다. Git 경로를 찾지 못하면 `-GitPath`로 git.exe의
절대 경로를 지정할 수 있습니다. 설치 시 origin/main을 읽을 수 있는지 확인합니다.
현재 사용자 권한으로 실행되며 비밀번호를 저장하지 않습니다. 조직 정책에 따라 작업
스케줄러 등록이 제한되면 정책 담당자의 확인이 필요할 수 있습니다.

작업 스케줄러는 설치 당시 스크립트와 Git의 절대 경로를 사용합니다. 파일을 옮기거나
Git 설치 경로를 바꿨다면 재설치하세요. 개발 브랜치의 스크립트를 등록한 후 다른
브랜치로 전환해 파일이 사라지면 실행되지 않으므로, 유지되는 위치의 스크립트로 설치하세요.

## 동작과 상태

- 현재 사용자 로그인 중, 1분 이내 첫 실행 후 지정 주기로 반복하고 다음 로그인 때도 실행합니다.
- 절전·로그아웃 중에는 실행하지 않으며 다시 실행 가능한 시점에 작업 스케줄러가 재개합니다.
- `main`에서만 동작하며, 매 주기마다 다음 순서로 실행합니다.
  1. 로컬 변경(미추적 파일 포함, `.gitignore` 대상 제외)을 모두 `git add -A` 후
     `autopilot: <컴퓨터 이름> <시각>` 메시지로 커밋합니다. 변경이 없으면 커밋하지 않습니다.
  2. `git pull --rebase --autostash origin main`으로 원격 변경 위에 내 커밋을 올립니다.
  3. `origin/main`에 없는 커밋이 있으면 `git push origin main`을 실행합니다.
- feature 브랜치 또는 detached HEAD이면 건너뜁니다.
- 중복 실행은 작업 스케줄러 설정과 저장소별 파일 잠금으로 방지합니다.
- 충돌 및 진행 중인 Git 작업·index.lock은 자동 해결하지 않습니다. 충돌이 나면 push하지
  않고 멈추며, 해결된 뒤 다음 주기에 push합니다.
- reset·충돌 해소·stash 삭제·force push를 하지 않습니다.
- 자동 커밋에는 git `user.name`/`user.email` 설정이 필요합니다.
- 사용자가 동시에 Git 작업을 실행하는 상황까지 잠그지는 않습니다. Git 작업 중에는
  필요하면 예약을 제거하고 마친 후 다시 설치하세요.
- 네트워크·인증 오류 시 다음 주기에 재시도하며 인증 UI를 띄우지 않습니다.
- Git 명령별 제한은 120초입니다. 시간 초과 시 프로세스 트리를 종료하며 작업 상태를 확인해야 합니다.
- 충돌 알림은 한 번만 표시합니다. 집중 지원 등으로 가려질 수 있으며 status가 기준입니다.

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\git-autopilot.ps1 status
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\git-autopilot.ps1 tick
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\git-autopilot.ps1 uninstall
```

별도 배포 파일에서는 각 명령에 동일한 `-Repo`를 지정합니다. `status`는 등록 상태,
주기, 다음 실행, 작업 스케줄러 결과와 마지막 동기화 결과를 JSON으로 출력합니다.
마지막 성공 시각과 최근 실행 시각은 구분되어, 브랜치 전환으로 건너뛴 경우를 알 수 있습니다.
충돌이면 에이전트에게 “Git Autopilot 충돌 해결해줘”라고 요청하세요.
인증·네트워크 실패는 터미널에서 수동 Git 명령으로 원인을 확인합니다.

상태는 `%LOCALAPPDATA%\npartners\git-autopilot\<저장소 경로 해시>`에 저장됩니다.
저장소마다 다른 작업 이름을 사용합니다. uninstall은 예약만 제거하고 로그와 작업
파일은 유지하며, 실행 중인 pull이 있으면 강제 종료하지 않습니다.
인증정보가 들어갈 수 있는 Git 원본 출력은 상태 파일에 보관하지 않습니다.

## 테스트

로컬 bare remote와 격리된 clone을 만들어 실제 Git 동작을 검증하는 테스트가 있습니다.
GitHub의 실제 저장소에는 연결하지 않으며 테스트 폴더를 지우지 않아 사후 확인이 가능합니다.
테스트를 실행하려면 Python 3이 필요합니다.

```powershell
python .\scripts\test-git-autopilot.py --scratch "$env:TEMP\npartners-autopilot-tests"
# 격리된 테스트 clone에 작업을 잠시 등록하고 제거하는 검증 포함:
python .\scripts\test-git-autopilot.py --scratch "$env:TEMP\npartners-autopilot-tests" --scheduler
```

스케줄 설정만 출력하려면 `taskxml` 명령을 사용합니다. 등록이나 pull은 하지 않습니다.

근거: 기존 `scripts/git-autopilot`, README의 600초 설정,
[Microsoft Task Scheduler](https://learn.microsoft.com/en-us/windows/win32/taskschd/task-scheduler-start-page).

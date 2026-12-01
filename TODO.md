# TODO

- [ ] 커밋 메시지를 게시할 Slack 채널 정하기 — 정해지면 [CLAUDE.md](CLAUDE.md) 원칙 16의 `TBD`를 실제 채널명으로 바꾼다.
- [ ] 회사 소개 문구 확정 — [README.md](README.md) 3행의 회사명(`npartners`)과 투자 포커스(`TBD`)를 채운다.
- [ ] Windows Git Autopilot 검증 — 자동 커밋·푸시를 넣은 `scripts/git-autopilot.ps1`을 Windows에서 `python .\scripts\test-git-autopilot.py --scratch "$env:TEMP\npartners-autopilot-tests"`로 돌려 본다. macOS에는 PowerShell이 없어 실행해 보지 못했다.

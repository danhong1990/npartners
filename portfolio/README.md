# portfolio

A company the firm has invested in goes here.

## Frontmatter

```yaml
---
type: company
slug: 001-example-labs
company_id: '001'
funds: ['[[funds/example-fund-i]]']
aliases: []
tags: []
updated: 2026-08-05
---
```

## Conventions

- Move a company page here from `companies/` when its first investment deal closes.
- Keep the company page here after an exit because the historical investment relationship remains true.
- A follow-on investment review creates a linked page in `deals/`; the company page remains here.
- Funds and other investment vehicles do not belong here; they go in `funds/`.
- File name is the slug plus `.md`. The slug is `<관리번호>-<약식 한글명>` (NFC-normalized), e.g. `002-예시랩스`; use the lowercase English name when the short name is originally English, e.g. `001-example-labs`. 관리번호 체계는 저장소를 운영하는 회사가 정한다.
- Frontmatter holds two machine-readable index fields: `company_id` (회사 관리번호, 본문 기본정보와 동일값), `funds` (투자를 집행한 조합의 `funds/` 페이지 링크 목록). 하드 데이터(금액·조건)는 여전히 `investments/`가 진실의 원천이다.
- Each page has a `## 회사 기본정보` section holding registry facts (관리번호, status, managers, CEO, founding date, registration numbers, etc.), each with a source link.
- Flip or stock-swap entities (and their alternate 관리번호) do not get their own page; absorb them into the main company page as aliases plus a `대체 법인` line in 기본정보.
- Search existing pages and aliases before creating a new one; update in place if it already exists.

## 자본·라운드 이력

회사 페이지 본문에 두는 표다. `## 회사 기본정보` 아래, `## State` 위에 둔다. 신주발행,
구주거래, 전환 같은 자본 변동이 동의 요청이나 체크인으로 확인될 때마다 한 줄 더한다.
우리가 집행한 투자의 하드 데이터는 여전히 `investments/`가 진실의 원천이고, 이 표는 우리
참여 여부와 무관하게 회사의 라운드를 시간순으로 보기 위한 것이다.

| 시점 | 라운드·안건 | 투자자 | 증권 | 단가 | 프리/포스트 | 우리 참여 | 출처 |
|---|---|---|---|---|---|---|---|
| 2026-09 | 시리즈 B 신주발행 | 예시캐피탈, 예시파트너스 | RCPS | 10,000원 | Pre 300억 | 불참 | [Gmail 2026-09-11] |

- 비는 칸은 비워 둔다. 메일에 없는 값을 추정해 채우지 않는다.
- 출처는 Timeline 항목이 가리키는 메일 제목이나 드라이브 링크와 같게 쓴다.
- 이미 `### 자본 구조` 같은 절이 있는 페이지는 그 절을 유지하고, 이 표를 그 위에 둔다.

See [RESOLVER.md](../RESOLVER.md) for routing and [schema.md](../schema.md) for the page skeleton.

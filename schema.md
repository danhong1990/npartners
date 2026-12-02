# 페이지 형식

모든 페이지는 `---` 줄을 기준으로 두 계층으로 나뉜다.

1. **정제된 사실**(위): 현재 시점의 종합, `## State`, `## Open Threads`, `## See Also`.
   실제로 읽히는 부분이므로 타임라인을 보지 않고도 훑을 수 있게 유지한다.
2. **타임라인**(아래): 시간순 근거 기록. 새 항목은 맨 아래에 덧붙이며, 각 항목에
   날짜와 `[Source: ...]` 출처를 단다.

의미 있는 주장에는 반드시 출처가 붙는다. 타임라인 항목이거나, `sources/` 아래 페이지
또는 `.raw/` 사이드카로 연결되는 링크다.

## frontmatter

`type`, `slug`, `aliases`, `tags`, `updated`는 항상 포함하고, 여기에 폴더 README가
요구하는 필드를 더한다.

```yaml
---
type: concept
slug: example
aliases: []
tags: []
updated: 2026-08-05
---
```

파일명은 `<slug>.md`. 페이지를 수정하면 `updated`를 함께 올린다.

## 링크

링크는 폴더를 포함한 위키 링크로 쓰고, YAML 안에서는 따옴표로 감싼다.

```yaml
related: ['[[portfolio/001-example-labs]]', '[[people/jane-doe]]']
```

## 페이지 뼈대

```markdown
---
type: concept
slug: example
aliases: []
tags: []
updated: 2026-08-05
---

# Example

한 문단짜리 현재 요약.

## State

- Status: draft

## Open Threads

- None.

## See Also

- None.

---

## Timeline

- 2026-08-05 — 생성. [Source: user]
```

어느 폴더에 둘지는 [RESOLVER.md](RESOLVER.md), 폴더별 추가 필드는 각
`<폴더>/README.md`를 따른다.

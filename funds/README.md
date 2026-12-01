# funds

A venture capital fund or other investment vehicle goes here.

## Frontmatter

```yaml
---
type: fund
slug: example-fund-i
aliases: []
tags: []
updated: 2026-08-05
---
```

## Conventions

- Covers the firm's own funds and any external vehicle worth tracking.
- There are no frontmatter link-list fields; fund relationships live in the body as
  wiki links.
- Fund→investment links: keep a `## 투자 목록` body section listing each investment
  page whose `fund_allocations` references this fund, with sources. Investment notes
  belong in `## State` with sources, linking the investment pages. Each investment
  page must link back to this fund via `fund_allocations`.
- LPs are linked in the body `## State`. There is no separate LP folder: each LP
  entry points to the entity's own page in `companies/`, `funds/`, `portfolio/`, or
  `people/`, and that page must link back to this fund. Tag LP entity pages with
  `lp`.
- File name is the slug plus `.md`.
- Search existing pages and aliases before creating a new one; update in place if it already exists.

See [RESOLVER.md](../RESOLVER.md) for routing and [schema.md](../schema.md) for the page skeleton.

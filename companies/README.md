# companies

An operating company, startup, nonprofit, agency, or institution that the firm has not invested in goes here.

## Frontmatter

```yaml
---
type: company
slug: example-labs
aliases: []
tags: []
updated: 2026-08-05
---
```

## Conventions

- Investment reviews and their outcomes belong in linked pages under `deals/`; a company under review remains here.
- When an investment closes, move the company page to `portfolio/` and update its links.
- Funds and other investment vehicles do not belong here; they go in `funds/`.
- File name is the slug plus `.md`.
- Search existing pages and aliases before creating a new one; update in place if it already exists.

See [RESOLVER.md](../RESOLVER.md) for routing and [schema.md](../schema.md) for the page skeleton.

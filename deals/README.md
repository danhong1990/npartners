# deals

A concrete investment review goes here and remains here after its final decision.

## Frontmatter

```yaml
---
type: deal
slug: example-labs-series-a-2026
deal_status: diligence
company: '[[companies/example-labs]]'
resulting_in:
aliases: []
tags: []
updated: 2026-08-05
---
```

## Conventions

- Record sourcing context, diligence, investment committee review, decision rationale, and the final outcome here.
- Use `deal_status` values such as `sourcing`, `diligence`, `ic-review`, `approved`, `invested`, `deferred`, `passed`, `rejected`, or `withdrawn`.
- When an approved deal is executed, link `resulting_in` to the corresponding page in `investments/` and add the inverse link there.
- Keep executed amounts, fund allocations, securities, valuation, and ownership data in `investments/`, not here.
- Link the relevant company page and update that link if the company page moves from `companies/` to `portfolio/` after an investment is executed.
- File name is the slug plus `.md`.
- Search existing pages and aliases before creating a new one; update in place if it already exists.

See [RESOLVER.md](../RESOLVER.md) for routing and [schema.md](../schema.md) for the page skeleton.

# investments

A completed investment's executed terms and hard data go here.

## Frontmatter

```yaml
---
type: investment
slug: example-labs-series-a-2026
company: '[[portfolio/001-example-labs]]'
originating_deal: '[[deals/example-labs-series-a-2026]]'
round: series-a
invested_on: 2026-08-05
currency: KRW
total_amount:
fund_allocations:
  - fund: '[[funds/example-fund-i]]'
    amount:
aliases: []
tags: []
updated: 2026-08-05
---
```

## Conventions

- Record only executed investment facts such as amount, date, security, price, valuation, ownership, and participating funds.
- Link bidirectionally with the originating page in `deals/`.
- Capital split across multiple funds in the same financing round is ONE investment record, with each participating fund and allocation recorded in `fund_allocations`.
- Each fund referenced in `fund_allocations` must link back to this investment page.
- Link the invested company page in `portfolio/`.
- File name is the slug plus `.md`.
- Search existing pages and aliases before creating a new one; update in place if it already exists.

See [RESOLVER.md](../RESOLVER.md) for routing and [schema.md](../schema.md) for the page skeleton.

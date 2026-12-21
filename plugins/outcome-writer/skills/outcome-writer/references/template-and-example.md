# Template, writing rules and worked example

Read this file before you write the outcome.

## Writing rules

Fill in the template exactly, in this order, with these headings. Rules:

- **Name:** a verb, then what, then where. Under 80 characters.
  "Add CSV export to Orders report", not "CSV export issue".
- **Current behaviour:** only for a bug or a change to something that
  already exists. Say what happens today, as the writer described it or as
  the pasted code, logs or screenshots show it. Leave the section out for
  new features and new products.
- **Expected behaviour:** numbered steps in what the user sees: screen
  names, button labels, messages in quotes. A reader who has never seen the
  code must be able to say what should happen.
- **Acceptance criteria:** at least one per main behaviour, plus at least one
  for an error or "not allowed" case. Each one is a Given / When / Then with
  an exact, checkable result: numbers, texts, what is shown or hidden. Never
  write "works properly", "should be fast" or "user-friendly".
- **Rules and edge cases:** roles, validations, limits, the empty state,
  and for money or dates the currency, rounding and time zone. Leave out lines
  that don't apply. Don't write "N/A".
- **Out of scope:** name the nearby things that must not change. This stops
  the builder from doing too much.
- **References:** links must be reachable. If something needs attaching, say
  so: "Attach: checkout-design.png".
- **Decisions already made:** every answer the writer gave you, and every
  assumption they accepted, so nobody asks about them again.
- **Technical notes:** only when the writer gave technical details
  themselves, in chat or in pasted code. Keep it short: name the file,
  function, API or error they pointed to. Don't copy whole code blocks into
  the outcome. Never invent repos, files, APIs or table names.

If the input bundles separate changes and the writer agreed to split it,
write one complete outcome for each part, and say which one goes first if one
depends on another.

## Template

Use exactly these headings, in this order.

```
## Goal
<1–2 sentences: what the user can do after this, and why it matters.>

## Current behaviour (only for a bug or a change to something existing)
<What happens today.>

## Expected behaviour
1. <User goes to …>
2. <User does …>
3. <System shows / saves / sends …>

Exact texts:
- Button: "<…>"
- Success message: "<…>"
- Error message: "<…>"

## Acceptance criteria
- AC1: Given <starting state>, when <action>, then <exact result>.
- AC2: Given <…>, when <…>, then <…>.
- AC3 (error / permission): Given <…>, when <…>, then <…>.

## Rules and edge cases
- Who can do this: <roles>
- Validation and limits: <…>
- Empty / no data: <…>
- Money / dates: <currency, rounding, time zone>

## Out of scope
- <…>

## References
- <link or "Attach: file-name">

## Decisions already made
- <…>

## Technical notes (only if the writer gave them)
- <…>
```

## Example

**Input:** "client wants managers to download orders list as excel/csv from
report page, filters applied"

You'd ask (roles and the row limit are decisions, the file format is
ambiguous):

```
Before I write the outcome, 3 quick questions:

1. File format? A) CSV only (recommended) B) Excel (.xlsx) only C) Both
2. Who can export? A) Manager + Admin (recommended) B) Everyone who can see the report
3. Very large exports? A) Limit to 10,000 rows and ask to narrow filters (recommended) B) No limit

Unless you say otherwise, I'll assume:
- File name: orders-YYYY-MM-DD.csv
- Columns are the same as the table on screen, in the same order
- Error message: "Export failed. Please try again."

Answer what you can. Reply go and I'll use my recommended options for the rest.
```

**After they reply "go", the output looks like this:**

**Copy and paste**

**Outcome name:**
```
Add CSV export to the Orders report page
```

**Description:**
```
## Goal
Managers need to download the filtered orders list to share with the accounts team.

## Expected behaviour
1. Manager opens Reports → Orders.
2. Applies any filters (date range, status).
3. Clicks "Export CSV" (top-right, next to "Refresh").
4. The browser downloads orders-YYYY-MM-DD.csv with exactly the rows the filters show.

Exact texts:
- Button: "Export CSV"
- Error message: "Export failed. Please try again."
- Too many rows: "Too many rows. Narrow the filters and try again."

## Acceptance criteria
- AC1: Given 25 orders match the filters, when the manager clicks "Export CSV", then a CSV with one header row and 25 data rows downloads, with the same columns and order as the table.
- AC2: Given no orders match the filters, when the page loads, then "Export CSV" is disabled.
- AC3: Given more than 10,000 orders match, when the manager clicks "Export CSV", then no file downloads and "Too many rows. Narrow the filters and try again." is shown.
- AC4: Given a user with the Staff role, when they open Reports → Orders, then "Export CSV" is not shown.

## Rules and edge cases
- Who can do this: Manager and Admin only.
- Limit: 10,000 rows per export.
- Money: Total in ₹ with 2 decimals. Dates as DD-MM-YYYY in IST.

## Out of scope
- Excel or PDF export.
- Any change to the report filters or the table.

## Decisions already made
- CSV only. File name format orders-YYYY-MM-DD.csv.
- Manager and Admin only; 10,000-row limit.
```

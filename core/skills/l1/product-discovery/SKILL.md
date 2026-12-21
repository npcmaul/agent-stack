---
name: product-discovery
description: "Validate real market demand before building using the 5-Part Problem Filter, B2B Mom Test (buyer vs user split, recent specific incidents, urgency workarounds), and 1-3 star competitor review mining. Use for new products, features, or PMF checks."
---

# Product Discovery & Demand Validation (`product-discovery`)

Start with painful existing demand, never a solution or tech stack in search of a problem.

## 1. Separate Learning Projects From Paid Products

- **Learning / Sandbox PoC:** Skip heavy demand gates; optimize strictly for fast technical learning.
- **Paid Product / Client Solution:** Require verifiable buying intent and manual workaround evidence BEFORE writing production code.

## 2. Mandatory 5-Part Problem Filter

Score every commercial proposal honestly (`PASS` / `FAIL` / `UNKNOWN`):
1. **Real Pain:** Costs money, wastes recurring time, or requires paid manual labor today.
2. **Reachable Users & Buyers:** Exact communities or accounts where practitioners complain (`Reddit`, `GitHub` issues, `Discord`, reviews, Slack, operational calls).
3. **Existing Workarounds:** Awkward spreadsheets, Notion hacks, copy-paste macros, random scripts, or agencies currently patching the chore.
4. **Pain Worth Paying For:** Consequences of inaction are costly; mistakes cannot be skipped in a slow quarter.
5. **Small Buildable Wedge:** A thin `1-week` version can prove value immediately rather than hiding for 6 months.

## 3. Competition & Gap Mining Protocol

- Treat existing competitors as **demand validation**, not a dead end.
- Mine **1-star, 2-star, and 3-star competitor reviews** for recurring failure modes, missing edge-state ergonomics, enterprise bloat you can simplify for Growcos, or pricing friction.
- Watch for phrases like *"does anyone know a way to"*, *"I wish this could"*, or *"why doesn't this do"*.

## 4. B2B Mom Test Interview & Derisking Rules

- **Separate Buyer vs. User:** Map both the daily operator (pain & workaround owner) and the budget holder (ROI & risk owner) - their incentives differ.
- **Ask About the Last Specific Incident:** Never ask *"would you use/pay for X?"* Ask *"walk me through the last time [failure/task] happened, what it cost, and what you tried to fix it."*
- **Filter on Evidence of Urgency:** Only count people already spending money, time, or active search effort; ignore polite compliments.
- **Fast-Prototype Escape Hatch:** If a narrow solo wedge takes `<= 4` days to design and ship, build a thin live prototype to test real willingness to pay rather than over-interviewing.

## 5. Output Contract

Record validated demand, named real user/buyer, competitor gap, and explicit **Kill Criterion** inside `handoff/BRIEF.md` Section 1 before proceeding to `strategy-offer`.

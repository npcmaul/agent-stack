---
name: fde-deploy
description: "Forward Deployment Engineer & AI Consulting workflow: capture messy real-world operations before coding, prioritize boring deterministic automations over hype, deploy Audit -> Evals -> Shadow Mode -> Production, quantify Revenue/Risk/Cost ROI, and run Weekly Skill Syncs."
---

# Forward Deployment & Business AI Integration (`fde-deploy`)

Treat frontier intelligence as a commodity; competitive advantage lives in **where, how, and why** systems integrate into real business operations.

## 1. Capture Real Reality Before Writing Code

- Never trust written SOPs alone. Shadow actual operators and inspect messy live artifacts (scanned PDFs, screenshots, spreadsheets, forwarded email threads, undocumented exceptions).
- Segment every step explicitly into:
  - **Deterministic Code / API Automation (Default First):** Moving data between tools, form-to-CRM syncing, invoice parsing, threshold routing. Never slap an LLM onto a deterministic rule.
  - **Agent-Capable Judgment:** High-volume non-deterministic classification, drafting, or extraction backed by structured schemas and evals.
  - **Human Liability & Sign-Off:** Legal, financial, regulatory, or high-trust customer approvals with full step-by-step audit trails.

## 2. Core FDE Loop: Audit -> Evals -> Shadow -> Production

1. **Quantitative Audit:** Diagnose the highest-volume bottleneck across RACE stages; reject automating broken or low-ROI processes.
2. **Goal Factoring:** Decompose the executive objective layer by layer down to atomic, verifiable tasks.
3. **Golden Evals Before Deployment:** Build representative golden test cases (including real messy unhappy paths) and measure output distribution/variance across repeated runs before touching production.
4. **Integrate Without Rip-and-Replace:** Wire into existing ERPs/CRMs (NetSuite, Salesforce, HubSpot, SAP, Postgres, Slack) via **Shadow Mode** first (log proposed actions vs. human actions), then ramp autonomy only after passing SLA thresholds.
5. **Deploy Repeatable Infrastructure:** Package as versioned skills, scripts, scheduled jobs, and shared team environments - never one-off manual prompt sessions.

## 3. Executive Business Case & Compounding Knowledge

- Quantify ROI across three explicit buckets using Executive Presence (Headline First, Story Before Specs, zero hedging): **Revenue Uplift**, **Risk Mitigation**, and **Cost Savings**.
- **Weekly Skill Syncs:** Periodically mine transcripts (`mine-transcripts.py` or Hermes `state.db`) and operator logs to turn recurring wins and failure fixes into reusable skills or lint rules (self-sustaining knowledge containers).

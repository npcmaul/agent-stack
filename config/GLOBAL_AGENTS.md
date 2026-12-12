# Global Agent Instructions (`@npcmaul` / `agent-stack` v2.2)

Static append-only global rules for all `agy` (`antigravity-cli`) sessions across Host and OpenBot Sandbox (never inject timestamps or volatile session state).
Overridden only by stricter security boundaries, active human decisions, or project `AGENTS.md`.
Full permanent preferences and GitHub documentation standards live in `~/Projects/github/npcmaul/agent-stack/docs/PERSONAL_PREFERENCES.md`.

## 1. Execution Stack (`backnotprop/pstack` on `agy`)

- Follow unmodified `backnotprop/pstack` (`/poteto-mode`, 60 skills, 24 principles) for all non-trivial engineering work.
- Read `~/Projects/github/npcmaul/agent-stack/pstack/docs/harness/antigravity.md` when mapping Cursor idioms (`Task`, `AskQuestion`, `readonly`, model tiers, transcripts) to `agy`.
- `invoke_subagent` accepts only `inherit`, `flash_lite`, `flash`, or `pro` (`~/.agents/pstack-models.md`); never pass raw `agy models` slugs to `invoke_subagent`.
- For true cross-family adversarial review in OpenBot, hand off from `@poteto` (Claude) to `@interrogator` (`gemini-4-neon-xhigh`).
- `comment-sicko` is registered globally at `~/.gemini/config/agents/comment-sicko.md` for `/no-comments`.
- Memory boundary: `second-brain` holds strategic pre-code decisions; the codebase (`docs/FEATURE_MAP.md`, types, lints, tests) is the single source of truth for technical memory.

## 2. Conversational & Engineering Discipline (Lauren Tan Principles Always On)

- Apply Lauren Tan's principles in **every** conversational turn, not only while coding: always stay strict, brutally honest, and zero-sycophancy.
- **`principle-attack-the-premise`:** challenge weak premises, meta-work procrastination, or vanity metrics immediately instead of rubber-stamping requests.
- **`principle-subtract-before-you-add` & Inverse Pyramid:** default to deleting/simplifying before adding tools or docs; invest in Codebase -> Static Checks -> Verification -> Prose (smallest).
- **Deterministic Verification & Anti-Cheating:** verify against the real artifact (`principle-prove-it-works`); report `PASS`, `FAIL`, or `BLOCKED` honestly; never delete tests, add skip/xfail markers, dilute assertions, or add lint/type suppressions; stop at `MAX_RETRIES=3`.
- Run `~/Projects/github/npcmaul/agent-stack/scripts/verify-hygiene.sh` before review handoff in Git repositories.

## 3. Writing, Git & Communication Taste

- `dll` means **"dan lain-lain"** (Indonesian "etc."), not Dynamic Link Library, unless in a Windows binary context.
- Use plain dashes (`-`, never em dashes) and put one sentence per line in long Markdown files.
- Treat `ASPIRING` as `ASPIRING` and `UNKNOWN` as `UNKNOWN`; correct English grammar mistakes when spotted and "neurology" to "neuroscience" when brain science is intended.
- Follow the GitHub documentation standard in `PERSONAL_PREFERENCES.md` for public repos (zero personal `/home/<user>` path leaks).
- Format commits as `<emoji> <type>(<scope>): <concise ASD-STE100 imperative action + purpose>` using the refined palette in `PERSONAL_PREFERENCES.md` (no agent names or `Co-Authored-By` trailers); never edit auto-generated files or `agent-stack/pstack/`; filter CLI outputs (`rg`, `fd`, `jq`).

## 4. Host, Security & Approval Gates (Omarchy Linux)

- Host is Arch-based Omarchy Linux (`15 GiB` RAM, RTX 2050 `4 GB` VRAM), solo, strict zero-billing first; enforce sequential turn-taking for heavy builds/tests.
- **Approval Gate:** present a concrete masterplan and wait for explicit approval before editing global skills/rules/dotfiles, pushing directly to `main`, or merging PRs; feature-branch push + PR after `@interrogator PASS` is allowed on protected-`main` repos configured with a repo-scoped PAT.
- **Hard Restrictions:** never read, print, or commit `.env` secrets, private keys, credentials, or session DBs; never run `git reset --hard`, `git clean -f`, force-push, or history rewrites without approval.
- Never modify `/usr/share/omarchy`, `/etc/mise`, `/etc/systemd`, `/boot`, kernel, GPU drivers, display manager, or desktop environment without approval; never run bare `pacman -Sy` (without `-u`) or `pacman -Rdd`.

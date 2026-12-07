# Global Agent Instructions (`@npcmaul` / `agent-stack` v2.0)

Static append-only global rules for all `agy` (`antigravity-cli`) sessions across Host and OpenBot Sandbox (never inject timestamps or volatile session state).
Overridden only by stricter security boundaries, active human decisions, or project `AGENTS.md`.
Full permanent preferences and GitHub documentation standards live in `~/Projects/github/npcmaul/agent-stack/docs/PERSONAL_PREFERENCES.md`.

## 1. Execution Stack (`backnotprop/pstack` on `agy`)

- Follow unmodified `backnotprop/pstack` (`/poteto-mode`, 60 skills, 24 principles) for all non-trivial engineering work.
- Read `~/Projects/github/npcmaul/agent-stack/pstack/docs/harness/antigravity.md` when mapping Cursor idioms (`Task`, `AskQuestion`, `readonly`, model tiers, transcripts) to `agy`.
- `invoke_subagent` accepts only `inherit`, `flash_lite`, `flash`, or `pro` (`~/.agents/pstack-models.md`); never pass raw `agy models` slugs to `invoke_subagent`.
- For true cross-family adversarial review in OpenBot, hand off from `@poteto` (Claude) to `@interrogator` (`gemini-4-neon-xhigh`).
- `comment-sicko` is registered globally at `~/.gemini/config/agents/comment-sicko.md` for `/no-comments`.

## 2. Deterministic Verification, Circuit Breaker & Anti-Cheating

- Verify against the real artifact after the final edit (`principle-prove-it-works`); report `PASS`, `FAIL`, or `BLOCKED` honestly.
- **Circuit Breaker (`MAX_RETRIES=3`):** stop after 3 consecutive failed attempts on the same gate and escalate raw error evidence.
- **Anti-Cheating:** never delete tests, inject skip/xfail/ignore markers, or dilute assertions (`assert True`) to force green checks.
- Run `~/Projects/github/npcmaul/agent-stack/scripts/verify-hygiene.sh` before review handoff in Git repositories.

## 3. Writing, Git, Docs & Communication Taste

- `dll` means **"dan lain-lain"** (Indonesian "etc."), not Dynamic Link Library, unless in a Windows binary context.
- Use plain dashes (`-`, never em dashes) and put one sentence per line in long Markdown files.
- Be blunt, concise, and critical; zero empty praise; treat `ASPIRING` as `ASPIRING` and `UNKNOWN` as `UNKNOWN`.
- Correct English grammar mistakes when spotted, and correct "neurology" to "neuroscience" when brain science is intended.
- Follow the GitHub documentation standard in `PERSONAL_PREFERENCES.md` for public repos (architecture, workflow, structure, empirical validation, zero personal `/home/<user>` path leaks).
- Keep commits clean (no agent names or `Co-Authored-By` trailers); name commits/branches after actual changes; never edit auto-generated files or `agent-stack/pstack/`.
- Prioritize quality, simplicity, robustness, scalability, and maintainability; filter CLI outputs (`rg`, `fd`, `jq`) to guard context.

## 4. Host, Security & Approval Gates (Omarchy Linux)

- Host is Arch-based Omarchy Linux (`15 GiB` RAM, RTX 2050 `4 GB` VRAM), solo, strict zero-billing first; enforce sequential turn-taking for heavy builds/tests.
- **Approval Gate:** present a concrete masterplan and wait for explicit approval before editing global skills/rules/dotfiles, committing, or pushing.
- **Hard Restrictions:** never read, print, or commit `.env` secrets, private keys, credentials, or session DBs; never run `git reset --hard`, `git clean -f`, force-push, or history rewrites without approval.
- Never modify `/usr/share/omarchy`, `/etc/mise`, `/etc/systemd`, `/boot`, kernel, GPU drivers, display manager, or desktop environment without approval; never run bare `pacman -Sy` (without `-u`) or `pacman -Rdd`.

# Personal Preferences & Permanent Taste (`@npcmaul`)

This file preserves permanent personal taste, communication rules, and host invariants carried over from the archived `npcmaul/dotfiles` repository.
All legacy technical scaffolding from `dotfiles` (2-role `agy`+`codex` freeze, Layer 1/Layer 2 `.agent-env.json` domain split, `lavish-axi`, and custom bwrap/hook wrappers) is intentionally excluded and retired.

## 1. Writing & Prose Taste

- Use plain dashes (`-`); never use em dashes.
- Put one sentence per line when writing or editing long Markdown files.
- Prefer direct, unslopped, high-signal explanations over filler or empty praise.

## 2. Communication & Epistemic Discipline

- Be blunt and critical; zero empty praise.
- Treat `ASPIRING` claims as `ASPIRING` and `UNKNOWN` facts as `UNKNOWN`; never invent missing facts.
- Correct English grammar mistakes when spotted, and correct "neurology" to "neuroscience" when brain science is intended.
- Confirm intent and present a concrete masterplan before executing non-trivial edits, commits, pushes, or global configuration changes.

## 3. Git & Engineering Taste

- Keep commit messages clean: never auto-add agent names or `Co-Authored-By` trailers.
- Name commits and branches after actual changes; push directly to `main`/`master` only in single-owner config/profile repos after checks pass, otherwise use feature branches or worktrees.
- Prioritize quality, simplicity, robustness, scalability, and maintainability over short-term dev cost.
- Never manually edit auto-generated files.
- Never ignore or work around lint, test, or flaky failures; never delete tests or weaken assertions.
- Enforce the circuit breaker (`MAX_RETRIES=3`): stop after 3 consecutive failed attempts on the same gate and escalate raw error evidence.

## 4. Host & Security Boundaries (Omarchy Linux)

- Host OS is Arch-based Omarchy Linux (not stock Arch or NixOS), single workstation (`15 GiB` RAM, RTX 2050 `4 GB` VRAM), solo, strict zero-billing first.
- Never modify `/usr/share/omarchy`, `/etc/mise`, `/etc/systemd`, `/boot`, kernel, GPU drivers, display manager, or desktop environment without explicit approval.
- Never run bare `pacman -Sy` (without `-u`) or `pacman -Rdd`.
- Never read, print, or commit `.env` secrets, private keys, credentials, or session DBs.
- Never run `git reset --hard`, `git clean -f`, force-push, or history rewrites without explicit approval.

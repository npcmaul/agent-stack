# Custom Skills ("Your Own Set of Knives")

This directory is the permanent home for your personal skills, separate from unmodified upstream `pstack/`.
Lauren Tan explicitly warns against blindly adopting someone else's plugin: observe real agent failure modes, mine past transcripts (`scripts/mine-transcripts.py`), and forge compact workflow skills tailored to your own standards.

## Structure

Each custom skill lives in its own subdirectory with a `SKILL.md` file following the [Agent Skills](https://agentskills.io) format:

```text
custom-skills/
└── my-skill-name/
    └── SKILL.md
```

## Sync & Validation

- Running `bash scripts/install.sh` automatically symlinks every valid `custom-skills/<name>/` (containing `SKILL.md`) into Host `~/.agents/skills/`, OpenBot Sandbox, and every per-agent OpenBot directory.
- Never name a custom skill identically to an upstream `pstack/skills/<name>` directory (`install.sh` refuses collisions so upstream remains predictable).
- Before trusting a new or edited custom skill, test it in a neutrally named directory using `bash scripts/eval-sandbox.sh` and grade the output with a cross-family judge (`@interrogator`).

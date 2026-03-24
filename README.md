# textidote-latex-cycle

Reusable Codex skill for running a TeXtidote lint/fix cycle on LaTeX projects.

## What this repo contains

- `SKILL.md`: skill instructions
- `agents/openai.yaml`: UI metadata for skill lists/chips
- `scripts/install_local_textidote.sh`: local, no-clone installer for TeXtidote + JRE
- `scripts/textidote_report.sh`: UTF-8 clean report generator
- `scripts/summarize_textidote_report.sh`: warning summary extractor

## Install this skill locally

```bash
mkdir -p "$HOME/.codex/skills/textidote-latex-cycle"
cp -R ./* "$HOME/.codex/skills/textidote-latex-cycle/"
```

## Typical usage in a project

```bash
./scripts/install_local_textidote.sh /path/to/project
./scripts/textidote_report.sh /path/to/project "data/*.tex" ".reports/textidote-data.txt"
./scripts/summarize_textidote_report.sh /path/to/project/.reports/textidote-data.txt
```

Then invoke in Codex with:

`Use $textidote-latex-cycle to lint data/*.tex and report warnings.`

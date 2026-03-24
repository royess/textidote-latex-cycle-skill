---
name: textidote-latex-cycle
description: Run TeXtidote grammar/style checks for LaTeX projects, auto-fix low-risk punctuation issues, and produce before/after reports. Use when asked to lint or clean up .tex files (especially data/*.tex) with TeXtidote.
---

# Textidote LaTeX Cycle

Use this skill to execute a repeatable TeXtidote workflow:
1) ensure a local TeXtidote install (no repo clone),
2) lint a target set of `.tex` files,
3) apply safe auto-fixes,
4) re-lint and report what remains.

## Scope and Defaults

- Default target: `data/*.tex`
- Default report paths:
  - `.reports/textidote-data.txt` (before fixes)
  - `.reports/textidote-data-after-fix.txt` (after fixes)
- Do not apply structural/content rewrites automatically.

## Step 1: Ensure Local Tooling (No Clone)

From project root:

```bash
mkdir -p .tools/textidote .tools/jre bin .reports
```

Check existing launcher:

```bash
test -x bin/textidote && bin/textidote --version
```

If missing, install locally:

```bash
curl -L -o .tools/textidote/textidote.jar \
  https://github.com/sylvainhalle/textidote/releases/download/v0.8.3/textidote.jar

curl -L -o .tools/jre/jre.tar.gz \
  https://api.adoptium.net/v3/binary/latest/21/ga/linux/x64/jre/hotspot/normal/eclipse

tar -xzf .tools/jre/jre.tar.gz -C .tools/jre
```

Create launcher `bin/textidote`:

```bash
#!/usr/bin/env bash
set -euo pipefail
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
JAVA_BIN="$ROOT_DIR/.tools/jre/jdk-21.0.10+7-jre/bin/java"
JAR_PATH="$ROOT_DIR/.tools/textidote/textidote.jar"
exec "$JAVA_BIN" -XX:-UsePerfData -jar "$JAR_PATH" "$@"
```

Then:

```bash
chmod +x bin/textidote
bin/textidote --version
```

## Step 2: Lint Target Files

Run TeXtidote across `data/*.tex` (UTF-8, no ANSI colors):

```bash
: > .reports/textidote-data.txt
for f in data/*.tex; do
  printf "### %s\n" "$f" >> .reports/textidote-data.txt
  LC_ALL=C.UTF-8 LANG=C.UTF-8 \
    bin/textidote --no-color --encoding UTF-8 "$f" >> .reports/textidote-data.txt 2>&1 || true
  printf "\n" >> .reports/textidote-data.txt
done
```

Summaries:

```bash
awk '/^Found [0-9]+ warning\(s\)/{sum+=$2} END{print sum+0}' .reports/textidote-data.txt
awk '/^### /{file=$2} /^Found [0-9]+ warning\(s\)/{n=$2+0; if(n>0) printf "%s %d\n", file, n}' .reports/textidote-data.txt
```

## Step 3: Safe Auto-Fix Rules

Apply only low-risk formatting fixes:

- Caption punctuation:
  - Add terminal period for short/simple captions that lack final punctuation.
- Abbreviation punctuation in prose/math-adjacent text:
  - `i.e.` -> `i.e.,`
- Bibliography spacing:
  - `et al.` -> `et al.\ ` (or equivalent LaTeX-safe spacing)

Do not auto-fix these warning classes:

- `sh:seclen` (short section/chapter)
- `sh:stacked` (stacked headings)
- `sh:figref` (unused figure labels)
- `sh:nsubdiv` (single subsection)
- `sh:c:itemix` (citation style consistency)

These should be reported for manual author decisions.

## Step 4: Re-Run and Compare

```bash
: > .reports/textidote-data-after-fix.txt
for f in data/*.tex; do
  printf "### %s\n" "$f" >> .reports/textidote-data-after-fix.txt
  LC_ALL=C.UTF-8 LANG=C.UTF-8 \
    bin/textidote --no-color --encoding UTF-8 "$f" >> .reports/textidote-data-after-fix.txt 2>&1 || true
  printf "\n" >> .reports/textidote-data-after-fix.txt
done
```

Compute delta and remaining classes:

```bash
awk '/^Found [0-9]+ warning\(s\)/{sum+=$2} END{print sum+0}' .reports/textidote-data.txt
awk '/^Found [0-9]+ warning\(s\)/{sum+=$2} END{print sum+0}' .reports/textidote-data-after-fix.txt
rg -o '\[sh:[^]]+\]' .reports/textidote-data-after-fix.txt | sort | uniq -c
```

## Response Format

When reporting results:

- Include paths to before/after reports.
- Include total warnings before and after.
- List remaining files with warning counts.
- Call out that remaining warnings are mainly structural/manual unless explicitly requested otherwise.

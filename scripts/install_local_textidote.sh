#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="${1:-$(pwd)}"
TEXTIDOTE_VERSION="${TEXTIDOTE_VERSION:-v0.8.3}"
JRE_DIR_NAME="${JRE_DIR_NAME:-jdk-21.0.10+7-jre}"

mkdir -p "$ROOT_DIR/.tools/textidote" "$ROOT_DIR/.tools/jre" "$ROOT_DIR/bin"

if [[ ! -f "$ROOT_DIR/.tools/textidote/textidote.jar" ]]; then
  curl -L -o "$ROOT_DIR/.tools/textidote/textidote.jar" \
    "https://github.com/sylvainhalle/textidote/releases/download/${TEXTIDOTE_VERSION}/textidote.jar"
fi

if [[ ! -d "$ROOT_DIR/.tools/jre/${JRE_DIR_NAME}" ]]; then
  curl -L -o "$ROOT_DIR/.tools/jre/jre.tar.gz" \
    "https://api.adoptium.net/v3/binary/latest/21/ga/linux/x64/jre/hotspot/normal/eclipse"
  tar -xzf "$ROOT_DIR/.tools/jre/jre.tar.gz" -C "$ROOT_DIR/.tools/jre"
fi

cat > "$ROOT_DIR/bin/textidote" <<'EOF'
#!/usr/bin/env bash
set -euo pipefail
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
JAVA_BIN="$ROOT_DIR/.tools/jre/jdk-21.0.10+7-jre/bin/java"
JAR_PATH="$ROOT_DIR/.tools/textidote/textidote.jar"
exec "$JAVA_BIN" -XX:-UsePerfData -jar "$JAR_PATH" "$@"
EOF

chmod +x "$ROOT_DIR/bin/textidote"
"$ROOT_DIR/bin/textidote" --version

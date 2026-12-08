#!/usr/bin/env bash
set -euo pipefail

here=$(cd "$(dirname "$0")" && pwd)
fixture=$(mktemp -d)
trap 'rm -rf -- "$fixture"' EXIT
export DOCKER_LOG="$fixture/docker.log"
cat > "$fixture/docker" <<'SH'
#!/usr/bin/env bash
printf '%s\n' "$*" >> "$DOCKER_LOG"
SH
chmod +x "$fixture/docker"
export PATH="$fixture:$PATH"
bash "$here/linux_verify.sh" >"$fixture/trace" 2>&1

grep -q '^run .* ubuntu:20.04 /bin/bash' "$DOCKER_LOG" || exit 1
grep -q '^run .* debian:10 /bin/bash' "$DOCKER_LOG" || exit 1

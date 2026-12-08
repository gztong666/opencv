#!/usr/bin/env bash
set -euo pipefail

root=$(cd "$(dirname "$0")/../../.." && pwd)
fixture=$(mktemp -d)
trap 'rm -rf -- "$fixture"' EXIT
mkdir -p "$fixture/bin"
export EXPECTED_DESTINATION="$fixture/plugin output"
export PATH="$fixture/bin:$PATH"

cat > "$fixture/bin/cmake" <<'SH'
#!/usr/bin/env bash
for arg; do
    if [[ $arg == "-DOPENCV_PLUGIN_DESTINATION=$EXPECTED_DESTINATION" ]]; then
        exit 0
    fi
done
printf 'CMake received a split destination: %s\n' "$*" >&2
exit 37
SH
printf '#!/bin/sh\nexit 0\n' > "$fixture/bin/ninja"
chmod +x "$fixture/bin/"*
cd "$fixture"
bash "$root/modules/videoio/misc/plugin_ffmpeg/build-standalone.sh" "$EXPECTED_DESTINATION" test Release
bash "$root/modules/videoio/misc/plugin_ffmpeg/build-ubuntu.sh" "$EXPECTED_DESTINATION" test Release
bash "$root/modules/videoio/misc/plugin_gstreamer/build.sh" "$EXPECTED_DESTINATION" Release
bash "$root/modules/highgui/misc/plugins/plugin_gtk/build.sh" "$EXPECTED_DESTINATION" test Release

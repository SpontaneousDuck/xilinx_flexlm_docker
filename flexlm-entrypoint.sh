#!/bin/bash
# Unpacks the FlexLM tools from the mounted zip, then runs lmgrd in the foreground (logs go to docker logs).
# Both files are found in /flexlm by extension unless FLEXLM_ZIP / LM_LICENSE_FILE name them.
set -euo pipefail

ZIP=${FLEXLM_ZIP:-$(find /flexlm -maxdepth 1 -name '*.zip' | sort | head -n 1)}
LICENSE=${LM_LICENSE_FILE:-$(find /flexlm -maxdepth 1 -name '*.lic' | sort | head -n 1)}
[ -f "$ZIP" ] || { echo "flexlm: no FlexLM zip in /flexlm" >&2; exit 1; }
[ -f "$LICENSE" ] || { echo "flexlm: no license (*.lic) in /flexlm" >&2; exit 1; }

rm -rf /opt/flexlm && mkdir -p /opt/flexlm /usr/tmp
unzip -q -j "$ZIP" '*/lnx64.o/*' -d /opt/flexlm
chmod +x /opt/flexlm/lmgrd /opt/flexlm/lmutil /opt/flexlm/xilinxd
echo "$LICENSE" > /tmp/license-path

echo "flexlm: using $(basename "$ZIP"), license $LICENSE, host IDs here: $(lmutil lmhostid -n 2>/dev/null)"
exec lmgrd -z -c "$LICENSE"

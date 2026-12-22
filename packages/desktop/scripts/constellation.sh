#!/usr/bin/env bash
# Start Constellation with the offline fixture, or attach to an existing local OpenCode service.
set -euo pipefail
cd "$(dirname "$0")/.."
profile=constellation-preview
args=(--fixture apps/desktop/assets/fixture.json --scene session --constellation open)
if [[ ${1:-} == --live ]]; then
    shift
    profile=constellation-live
    # Only pass the loopback URL. Desktop resolves credentials from its own service registration.
    registration="${XDG_STATE_HOME:-$HOME/.local/state}/opencode/service.json"
    if [[ ${OPENCODE_DESKTOP_SERVER_CHANNEL:-} == local ]]; then
        registration="${registration%/*}/service-local.json"
    fi
    server=$(node - "$registration" <<'JS'
const fs = require("node:fs")
try {
    const url = new URL(JSON.parse(fs.readFileSync(process.argv[2], "utf8")).url)
    if (url.protocol !== "http:" || !url.port || !["localhost", "127.0.0.1", "[::1]"].includes(url.hostname)) {
        throw new Error()
    }
    console.log(url.origin)
} catch {
    console.error("OpenCode has no registered local service. Start OpenCode or omit --live for the offline preview.")
    process.exit(1)
}
JS
)
    args=(--live --server "$server" --constellation sessions)
fi
export RUNE_DIRS_ROOT="${CONSTELLATION_PREVIEW_DIR:-$PWD/target/$profile}"
export OPENCODE_CONFIG_DIR="$RUNE_DIRS_ROOT/config/opencode"
export OPENCODE_RUNE_BUNDLE_I18N=1
unset OPENCODE_SERVER_URL OPENCODE_SERVER_PASSWORD OPENCODE_PASSWORD
mkdir -p "$OPENCODE_CONFIG_DIR"
exec cargo run --locked --profile dev-fast -p opencode-desktop --no-default-features --features knobs -- \
    --no-local-server "${args[@]}" --theme dark --plugin-hot --plugin-dir "$PWD/plugins/constellation" "$@"


#!/usr/bin/env bash

set -euo pipefail

# --------------------------------------------------
# Configuration
# --------------------------------------------------

RELEASE_PREFIX="containers-"
IMAGE_DIR="CONTAINERS/Images"

# --------------------------------------------------
# Locate repository and image directory
# --------------------------------------------------

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
IMAGE_DIR="$SCRIPT_DIR/$IMAGE_DIR"

# --------------------------------------------------
# Check dependencies
# --------------------------------------------------

for cmd in git curl python3 sha256sum; do
    if ! command -v "$cmd" >/dev/null 2>&1; then
        echo "Error: Required command not found: $cmd"
        exit 1
    fi
done

# --------------------------------------------------
# Identify GitHub repository
# --------------------------------------------------

if [ -z "${GITHUB_REPOSITORY:-}" ]; then

    REMOTE_URL="$(git -C "$SCRIPT_DIR" remote get-url origin 2>/dev/null || true)"

    if [ -z "$REMOTE_URL" ]; then
        echo "Error: Could not identify GitHub repository."
        echo "Set GITHUB_REPOSITORY=OWNER/REPOSITORY to specify it."
        exit 1
    fi

    GITHUB_REPOSITORY="$(python3 - "$REMOTE_URL" <<'PY'
import re
import sys
from urllib.parse import urlparse

url = sys.argv[1]

match = re.search(
    r"github\.com[:/]([^/]+/[^/]+?)(?:\.git)?$",
    url
)

if not match:
    sys.exit("Error: Origin is not a recognizable GitHub URL.")

print(match.group(1))
PY
)"

fi

echo "Repository: $GITHUB_REPOSITORY"

# --------------------------------------------------
# Retrieve GitHub releases
# --------------------------------------------------

API_URL="https://api.github.com/repos/$GITHUB_REPOSITORY/releases?per_page=100"

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

echo "Checking available container releases..."

curl -fsSL \
    -H "Accept: application/vnd.github+json" \
    "$API_URL" \
    -o "$TMP_DIR/releases.json"

# --------------------------------------------------
# Identify latest container release
# --------------------------------------------------

python3 - "$TMP_DIR/releases.json" "$RELEASE_PREFIX" \
    > "$TMP_DIR/release_assets.tsv" <<'PY'

import json
import sys

json_file, prefix = sys.argv[1:3]

with open(json_file) as f:
    releases = json.load(f)

if isinstance(releases, dict):
    sys.exit("Error retrieving releases: " +
             releases.get("message", "Unknown API error"))

releases = [
    r for r in releases
    if not r.get("draft")
    and r.get("tag_name", "").startswith(prefix)
]

if not releases:
    sys.exit("Error: No published container releases found.")

release = max(
    releases,
    key=lambda r: r.get("published_at") or ""
)

assets = release.get("assets", [])

images = [
    a for a in assets
    if a["name"].endswith(".sif")
]

checksums = [
    a for a in assets
    if a["name"] == "SHA256SUMS"
]

if not images:
    sys.exit("Error: No .sif files found in the latest container release.")

if not checksums:
    sys.exit("Error: SHA256SUMS not found in the latest container release.")

print(release["tag_name"])

for asset in images + checksums:
    name = asset["name"]

    if name != "SHA256SUMS" and (
        "/" in name or "\\" in name
    ):
        sys.exit("Error: Invalid asset filename: " + name)

    print(name + "\t" + asset["browser_download_url"])

PY

RELEASE_TAG="$(head -n 1 "$TMP_DIR/release_assets.tsv")"

echo "Selected release: $RELEASE_TAG"

# --------------------------------------------------
# Download container images and checksums
# --------------------------------------------------

mkdir -p "$IMAGE_DIR"

tail -n +2 "$TMP_DIR/release_assets.tsv" |
while IFS=$'\t' read -r NAME URL; do

    echo "Downloading: $NAME"

    curl -fL --retry 3 \
        "$URL" \
        -o "$TMP_DIR/$NAME"

done

# --------------------------------------------------
# Verify checksums
# --------------------------------------------------

echo "Verifying container checksums..."

(
    cd "$TMP_DIR"
    sha256sum -c SHA256SUMS
)

# --------------------------------------------------
# Install container images
# --------------------------------------------------

find "$TMP_DIR" -maxdepth 1 -type f -name "*.sif" \
    -exec mv -f {} "$IMAGE_DIR/" \;

echo
echo "Container installation completed successfully."
echo "Release: $RELEASE_TAG"
echo "Location: $IMAGE_DIR"


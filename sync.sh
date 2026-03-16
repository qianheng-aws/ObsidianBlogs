#!/bin/bash
# Sync published Obsidian notes to Quartz content directory
#
# Only copies notes with "publish: true" in their YAML frontmatter.
# Also copies referenced images/resources.
#
# Usage: ./sync.sh [vault_path]

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
VAULT_PATH="${1:-/Users/qianheng/Documents/Obsidian-Vaults/Obs-OpenSearch}"
CONTENT_DIR="$SCRIPT_DIR/content"

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo "Syncing from: $VAULT_PATH"
echo "Target:       $CONTENT_DIR"
echo ""

# Clean previous synced content (keep index.md)
find "$CONTENT_DIR" -name "*.md" -not -name "index.md" -delete 2>/dev/null || true
find "$CONTENT_DIR" -type d -empty -delete 2>/dev/null || true

synced=0
skipped=0

# Scan all markdown files in vault
while IFS= read -r -d '' file; do
    # Get relative path from vault root
    rel_path="${file#$VAULT_PATH/}"

    # Skip hidden dirs and non-content files
    case "$rel_path" in
        .obsidian*|.git*|.claude*|CLAUDE.md|Excalidraw*|index.md)
            continue ;;
    esac

    # Check if file has "publish: true" in YAML frontmatter
    # Frontmatter is between the first two "---" lines
    if head -20 "$file" | awk '/^---$/{if(n++) exit; next} n' | grep -qi '^\s*publish:\s*true\s*$'; then
        # Create target directory
        target_dir="$CONTENT_DIR/$(dirname "$rel_path")"
        mkdir -p "$target_dir"

        # Copy the file
        cp "$file" "$CONTENT_DIR/$rel_path"
        echo -e "  ${GREEN}+${NC} $rel_path"
        synced=$((synced + 1))

        # Find and copy referenced images (Obsidian ![[img]] and markdown ![](img))
        { grep -oE '!\[\[[^]]+\.(png|jpg|jpeg|gif|svg|webp)\]\]|!\[[^]]*\]\([^)]+\.(png|jpg|jpeg|gif|svg|webp)\)' "$file" 2>/dev/null || true; } | \
        sed -E 's/.*!?\[\[([^]]+)\]\].*/\1/; s/.*\]\(([^)]+)\).*/\1/' | while IFS= read -r img; do
            # Search for the image in the vault
            img_path=$(find "$VAULT_PATH" -name "$(basename "$img")" -type f 2>/dev/null | head -1)
            if [ -n "$img_path" ]; then
                img_rel="${img_path#$VAULT_PATH/}"
                img_target_dir="$CONTENT_DIR/$(dirname "$img_rel")"
                mkdir -p "$img_target_dir"
                cp "$img_path" "$CONTENT_DIR/$img_rel"
                echo -e "  ${GREEN}  └─${NC} $img_rel (image)"
            fi
        done
    else
        skipped=$((skipped + 1))
    fi
done < <(find "$VAULT_PATH" -name "*.md" -type f -print0)

echo ""
echo -e "${GREEN}Synced: $synced notes${NC}"
echo -e "${YELLOW}Skipped: $skipped notes (no publish: true)${NC}"
echo ""
echo "Done. Run 'npx quartz build --serve' to preview, or commit & push to deploy."

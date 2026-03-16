#!/bin/sh
# Sync published Obsidian notes to Quartz content directory
#
# Only copies notes with "publish: true" in their YAML frontmatter.
# Also copies referenced images/resources.
#
# Usage: ./sync.sh [vault_path]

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

# Use temp file to list all markdown files (avoids bash-only process substitution)
tmpfile=$(mktemp)
find "$VAULT_PATH" -name "*.md" -type f > "$tmpfile"

synced=0
skipped=0

while IFS= read -r file; do
    # Get relative path from vault root
    rel_path="${file#$VAULT_PATH/}"

    # Skip hidden dirs and non-content files
    case "$rel_path" in
        .obsidian*|.git*|.claude*|CLAUDE.md|Excalidraw*|index.md)
            continue ;;
    esac

    # Check if file has "publish: true" in YAML frontmatter
    if head -20 "$file" | awk '/^---$/{if(n++) exit; next} n' | grep -qi 'publish:.*true'; then
        # Create target directory
        target_dir="$CONTENT_DIR/$(dirname "$rel_path")"
        mkdir -p "$target_dir"

        # Copy the file
        cp "$file" "$CONTENT_DIR/$rel_path"
        printf "  ${GREEN}+${NC} %s\n" "$rel_path"
        synced=$((synced + 1))

        # Find and copy referenced images (Obsidian ![[img]] and markdown ![](img))
        grep -oE '!\[\[[^]]+\.(png|jpg|jpeg|gif|svg|webp)\]\]|!\[[^]]*\]\([^)]+\.(png|jpg|jpeg|gif|svg|webp)\)' "$file" 2>/dev/null | \
        sed -E 's/.*!?\[\[([^]]+)\]\].*/\1/; s/.*\]\(([^)]+)\).*/\1/' | while IFS= read -r img; do
            img_path=$(find "$VAULT_PATH" -name "$(basename "$img")" -type f 2>/dev/null | head -1)
            if [ -n "$img_path" ]; then
                img_rel="${img_path#$VAULT_PATH/}"
                img_target_dir="$CONTENT_DIR/$(dirname "$img_rel")"
                mkdir -p "$img_target_dir"
                cp "$img_path" "$CONTENT_DIR/$img_rel"
                printf "  ${GREEN}  └─${NC} %s (image)\n" "$img_rel"
            fi
        done
    else
        skipped=$((skipped + 1))
    fi
done < "$tmpfile"

rm -f "$tmpfile"

echo ""
printf "${GREEN}Synced: %d notes${NC}\n" "$synced"
printf "${YELLOW}Skipped: %d notes (no publish: true)${NC}\n" "$skipped"
echo ""
echo "Done. Run 'npx quartz build --serve' to preview, or commit & push to deploy."

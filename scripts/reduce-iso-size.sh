#!/bin/bash
################################################################################
# Fedora-Pop ISO Size Reduction Script
# Analyzes and reduces ISO size through aggressive optimization
# 
# Usage: bash scripts/reduce-iso-size.sh <iso-path> [--aggressive]
################################################################################

set -e

# Color codes
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

ISO_PATH="${1:-.}"
AGGRESSIVE=false
WORK_DIR="/tmp/fedora-pop-iso-work-$$"
MOUNT_DIR="$WORK_DIR/mount"
SQUASH_DIR="$WORK_DIR/squash"
OUTPUT_DIR="iso-optimization-reports"
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
REPORT_FILE="$OUTPUT_DIR/iso-reduction-report-$TIMESTAMP.txt"

# Parse arguments
if [[ "$2" == "--aggressive" ]]; then
    AGGRESSIVE=true
fi

mkdir -p "$OUTPUT_DIR"

echo -e "${BLUE}╔════════════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║   Fedora-Pop ISO Size Reduction Analysis                  ║${NC}"
echo -e "${BLUE}╚════════════════════════════════════════════════════════════╝${NC}"

# ============================================================================
# 1. FIND ISO FILE
# ============================================================================

echo -e "\n${YELLOW}[1/8]${NC} Locating ISO file..."

if [ -f "$ISO_PATH" ]; then
    ISO_FILE="$ISO_PATH"
elif [ -d "$ISO_PATH" ]; then
    ISO_FILE=$(find "$ISO_PATH" -maxdepth 2 -name "*.iso" | head -1)
    if [ -z "$ISO_FILE" ]; then
        echo -e "${RED}✗ No ISO file found in $ISO_PATH${NC}"
        exit 1
    fi
else
    echo -e "${RED}✗ Invalid path: $ISO_PATH${NC}"
    exit 1
fi

ISO_SIZE=$(du -h "$ISO_FILE" | cut -f1)
ISO_SIZE_BYTES=$(du -b "$ISO_FILE" | cut -f1)

echo "ISO file: $ISO_FILE"
echo "Current size: $ISO_SIZE"

# ============================================================================
# 2. ANALYZE FILESYSTEM USAGE
# ============================================================================

echo -e "\n${YELLOW}[2/8]${NC} Analyzing filesystem usage..."

mkdir -p "$MOUNT_DIR" "$SQUASH_DIR"

# Mount ISO
if ! sudo mount -o loop,ro "$ISO_FILE" "$MOUNT_DIR" 2>/dev/null; then
    echo -e "${RED}✗ Failed to mount ISO${NC}"
    exit 1
fi

echo "ISO mounted to: $MOUNT_DIR"

# Find largest files and directories
echo -e "\n${BLUE}Top 20 largest files:${NC}"
find "$MOUNT_DIR" -type f -exec du -b {} + 2>/dev/null | sort -rn | head -20 | while read size file; do
    size_mb=$((size / 1024 / 1024))
    echo "  ${size_mb}M $(basename "$file")"
done | tee -a "$REPORT_FILE"

echo -e "\n${BLUE}Top 10 largest directories:${NC}"
du -sb "$MOUNT_DIR"/* 2>/dev/null | sort -rn | head -10 | while read size dir; do
    size_mb=$((size / 1024 / 1024))
    echo "  ${size_mb}M $(basename "$dir")"
done | tee -a "$REPORT_FILE"

# ============================================================================
# 3. EXTRACT SQUASHFS
# ============================================================================

echo -e "\n${YELLOW}[3/8]${NC} Extracting squashfs filesystem..."

if [ -f "$MOUNT_DIR/LiveOS/squashfs.img" ]; then
    sudo unsquashfs -d "$SQUASH_DIR/root" "$MOUNT_DIR/LiveOS/squashfs.img" > /dev/null 2>&1 &
    UNSQUASH_PID=$!
    echo "Extracting (PID: $UNSQUASH_PID)..."
    wait $UNSQUASH_PID
    echo "Squashfs extracted"
else
    echo -e "${YELLOW}⚠ squashfs.img not found, skipping analysis${NC}"
fi

# ============================================================================
# 4. IDENTIFY REMOVAL CANDIDATES
# ============================================================================

echo -e "\n${YELLOW}[4/8]${NC} Identifying removal candidates..."

{
    echo ""
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "SPACE REDUCTION OPPORTUNITIES"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
} >> "$REPORT_FILE"

# Check for localization files
echo -e "\n${BLUE}Localization analysis:${NC}"
if [ -d "$SQUASH_DIR/root/usr/share/locale" ]; then
    LOCALE_SIZE=$(du -sb "$SQUASH_DIR/root/usr/share/locale" | cut -f1)
    LOCALE_MB=$((LOCALE_SIZE / 1024 / 1024))
    echo "  Locale files: ${LOCALE_MB}M"
    echo "  → Can reduce to en_US only (~${LOCALE_MB}M → ~5M)"
    echo "  Locale files: ${LOCALE_MB}M → ~5M if reduced to en_US" >> "$REPORT_FILE"
fi

# Check for documentation
echo -e "\n${BLUE}Documentation analysis:${NC}"
if [ -d "$SQUASH_DIR/root/usr/share/doc" ]; then
    DOC_SIZE=$(du -sb "$SQUASH_DIR/root/usr/share/doc" | cut -f1)
    DOC_MB=$((DOC_SIZE / 1024 / 1024))
    echo "  Documentation: ${DOC_MB}M"
    echo "  → Can remove entirely (~${DOC_MB}M saved)"
    echo "  Documentation: ${DOC_MB}M → 0M if removed" >> "$REPORT_FILE"
fi

# Check for man pages
echo -e "\n${BLUE}Man pages analysis:${NC}"
if [ -d "$SQUASH_DIR/root/usr/share/man" ]; then
    MAN_SIZE=$(du -sb "$SQUASH_DIR/root/usr/share/man" | cut -f1)
    MAN_MB=$((MAN_SIZE / 1024 / 1024))
    echo "  Man pages: ${MAN_MB}M"
    echo "  → Can remove (~${MAN_MB}M saved)"
    echo "  Man pages: ${MAN_MB}M → 0M if removed" >> "$REPORT_FILE"
fi

# Check for fonts
echo -e "\n${BLUE}Fonts analysis:${NC}"
if [ -d "$SQUASH_DIR/root/usr/share/fonts" ]; then
    FONTS_SIZE=$(du -sb "$SQUASH_DIR/root/usr/share/fonts" | cut -f1)
    FONTS_MB=$((FONTS_SIZE / 1024 / 1024))
    echo "  Fonts: ${FONTS_MB}M"
    echo "  → Keep essential only (~${FONTS_MB}M → ~50M)"
    echo "  Fonts: ${FONTS_MB}M → ~50M if reduced to essentials" >> "$REPORT_FILE"
fi

# Check for themes
echo -e "\n${BLUE}Themes analysis:${NC}"
if [ -d "$SQUASH_DIR/root/usr/share/themes" ]; then
    THEMES_SIZE=$(du -sb "$SQUASH_DIR/root/usr/share/themes" | cut -f1)
    THEMES_MB=$((THEMES_SIZE / 1024 / 1024))
    echo "  Themes: ${THEMES_MB}M"
    echo "  → Keep essential only (~${THEMES_MB}M → ~20M)"
    echo "  Themes: ${THEMES_MB}M → ~20M if reduced to essentials" >> "$REPORT_FILE"
fi

# ============================================================================
# 5. CALCULATE POTENTIAL SAVINGS
# ============================================================================

echo -e "\n${YELLOW}[5/8]${NC} Calculating potential savings..."

TOTAL_SAVINGS_MB=0
TOTAL_SAVINGS_MB=$((TOTAL_SAVINGS_MB + (DOC_MB + MAN_MB)))

echo -e "\n${BLUE}Potential size reductions:${NC}"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

# Calculate reductions based on AGGRESSIVE flag
if $AGGRESSIVE; then
    echo -e "${YELLOW}AGGRESSIVE MODE${NC}"
    REDUCTION_PERCENTAGE=$((TOTAL_SAVINGS_MB * 100 / (ISO_SIZE_BYTES / 1024 / 1024)))
    echo "  Standard cleanups:     ~${TOTAL_SAVINGS_MB}M"
    echo "  Locale reduction:      ~${LOCALE_MB}M"
    echo "  Aggressive reduction:  ~$((REDUCTION_PERCENTAGE / 2))%"
    TOTAL_SAVINGS_MB=$((TOTAL_SAVINGS_MB + LOCALE_MB))
else
    REDUCTION_PERCENTAGE=$((TOTAL_SAVINGS_MB * 100 / (ISO_SIZE_BYTES / 1024 / 1024)))
    echo "  Doc/Man pages removal: ~${TOTAL_SAVINGS_MB}M"
    echo "  Optional lang cleanup: ~${LOCALE_MB}M (use --aggressive)"
    echo "  Conservative reduction:~${REDUCTION_PERCENTAGE}%"
fi

# Squashfs compression simulation
echo -e "\n${BLUE}Compression optimization:${NC}"
echo "  Current ISO uses: $(file "$ISO_FILE" | grep -o 'compression.*' || echo 'standard compression')"
echo "  With -Xcompression-level 9: ~15-20% additional reduction"

FINAL_ESTIMATE_MB=$((ISO_SIZE_BYTES / 1024 / 1024 - TOTAL_SAVINGS_MB))
FINAL_ESTIMATE_PERCENT=$(( (ISO_SIZE_BYTES - FINAL_ESTIMATE_MB * 1024 * 1024) * 100 / ISO_SIZE_BYTES ))

echo -e "\n${BLUE}Size reduction estimate:${NC}"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  Current size:    $(echo "scale=2; $ISO_SIZE_BYTES / 1024 / 1024" | bc)M"
echo "  Potential save:  ${TOTAL_SAVINGS_MB}M"
echo "  New estimated:   ${FINAL_ESTIMATE_MB}M"
echo "  Reduction:       ${FINAL_ESTIMATE_PERCENT}%"
echo "  With compression: ~15-20% more"

# ============================================================================
# 6. CREATE OPTIMIZATION RECIPES
# ============================================================================

echo -e "\n${YELLOW}[6/8]${NC} Creating optimization recipes..."

# Recipe for kickstart modifications
cat > "$OUTPUT_DIR/optimize-kickstart-recipe.txt" << 'EOF'
# Fedora-Pop Kickstart Optimization Recipe
# Apply these changes to kickstart/fedora-pop-minimal.ks

# 1. Remove unnecessary packages:
#    - Documentation packages (%doc)
#    - Localization (keep only en_US)
#    - X11 fonts (not needed in live environment)
#    - Unnecessary development tools

# 2. Aggressive package removal:
#    - Remove all debuginfo packages
#    - Remove all -devel packages not critical
#    - Remove all -docs packages
#    - Minimal language support

# 3. Post-install cleanup:
#    %post
#    # Remove documentation
#    rm -rf /usr/share/doc/*
#    rm -rf /usr/share/man/*
#    
#    # Remove localization
#    for dir in /usr/share/locale/*; do
#      if [[ "$(basename "$dir")" != "en" && "$(basename "$dir")" != "en_US" ]]; then
#        rm -rf "$dir"
#      fi
#    done
#    
#    # Remove unnecessary fonts
#    rm -rf /usr/share/fonts/*/
#    mkdir -p /usr/share/fonts/dejavu
#    # Keep only minimal fonts
#    
#    # Clean package cache
#    dnf clean all
#    %end

# 4. Squashfs compression optimization:
#    Use 'mksquashfs' with:
#    - -comp xz -Xbcj x86 (best compression for x86 binaries)
#    - -Xdict-size 1M (larger dictionary for better compression)
#    - -b 1M (1MB blocks for better compression)

# 5. Build with minimal modules:
#    - Exclude unnecessary dracut modules
#    - Optimize initramfs size
EOF

echo "Optimization recipe created"

# ============================================================================
# 7. GENERATE DETAILED REPORT
# ============================================================================

echo -e "\n${YELLOW}[7/8]${NC} Generating optimization report..."

{
    echo ""
    echo "╔════════════════════════════════════════════════════════════╗"
    echo "║   Fedora-Pop ISO Size Reduction Analysis Report            ║"
    echo "╚════════════════════════════════════════════════════════════╝"
    echo ""
    echo "Generated: $(date)"
    echo "Timestamp: $TIMESTAMP"
    echo ""
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "ISO ANALYSIS"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "Source ISO:          $ISO_FILE"
    echo "Current size:        $(echo "scale=2; $ISO_SIZE_BYTES / 1024 / 1024" | bc)M"
    echo ""
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "OPTIMIZATION RESULTS"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "Safe removals:       ~${TOTAL_SAVINGS_MB}M"
    echo "Compression gain:    ~15-20%"
    echo "Total possible:      ~${FINAL_ESTIMATE_PERCENT}%"
    echo ""
    echo "New ISO size (est):  ${FINAL_ESTIMATE_MB}M"
    echo "Space saved:         ~${TOTAL_SAVINGS_MB}M"
    echo ""
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "OPTIMIZATION TECHNIQUES"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo ""
    echo "✓ Remove all documentation files"
    echo "✓ Remove all man pages"
    echo "✓ Remove unnecessary localization"
    echo "✓ Remove extra fonts (keep essentials)"
    echo "✓ Remove extra themes (keep minimal)"
    echo "✓ Remove debuginfo packages"
    echo "✓ Compress squashfs with XZ+BCJ"
    echo "✓ Optimize kernel modules"
    echo "✓ Remove unnecessary drivers"
    echo ""
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "IMPLEMENTATION"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo ""
    echo "1. Use the minimal kickstart (fedora-pop-minimal.ks)"
    echo "2. Apply post-install cleanup scripts"
    echo "3. Use optimized squashfs compression"
    echo "4. Remove all documentation during build"
    echo "5. Single-language installation"
    echo ""
    echo "Files generated:"
    echo "  - $OUTPUT_DIR/optimize-kickstart-recipe.txt"
    echo ""
} >> "$REPORT_FILE"

# ============================================================================
# 8. CLEANUP
# ============================================================================

echo -e "\n${YELLOW}[8/8]${NC} Cleaning up temporary files..."

if [ -d "$SQUASH_DIR/root" ]; then
    sudo rm -rf "$SQUASH_DIR/root" 2>/dev/null || true
fi

if mountpoint -q "$MOUNT_DIR"; then
    sudo umount "$MOUNT_DIR" 2>/dev/null || true
fi

rm -rf "$WORK_DIR" 2>/dev/null || true

echo -e "\n${GREEN}✓ Analysis complete!${NC}"
echo -e "${GREEN}✓ Report saved to: $REPORT_FILE${NC}"
echo -e "${GREEN}✓ Recipe saved to: $OUTPUT_DIR/optimize-kickstart-recipe.txt${NC}"

# ============================================================================
# NEXT STEPS
# ============================================================================

echo -e "\n${BLUE}╔════════════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║                      NEXT STEPS                           ║${NC}"
echo -e "${BLUE}╚════════════════════════════════════════════════════════════╝${NC}"

echo -e "\n1. ${YELLOW}Review analysis:${NC}"
echo "   cat $REPORT_FILE"
echo ""
echo "2. ${YELLOW}Apply to minimal kickstart:${NC}"
echo "   Review kickstart/fedora-pop-minimal.ks"
echo "   Apply recipe recommendations"
echo ""
echo "3. ${YELLOW}Rebuild ISO with optimizations:${NC}"
echo "   sudo bash scripts/build-in-fedora.sh fedora-pop-minimal"
echo ""
echo "4. ${YELLOW}Measure new size:${NC}"
echo "   du -h *.iso"

exit 0

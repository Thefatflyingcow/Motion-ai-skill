#!/usr/bin/env bash
set -e

# ─────────────────────────────────────────────
#  Motion for React — Claude Skill Installer
# ─────────────────────────────────────────────

SKILL_NAME="motion"
INSTALL_DIR="${CLAUDE_SKILLS_DIR:-$HOME/.claude/skills}/$SKILL_NAME"
REPO_URL="https://raw.githubusercontent.com/Thefatflyingcow/Motion-ai-skill/main"

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BOLD='\033[1m'
RESET='\033[0m'

print_step()  { echo -e "\n${BOLD}▸ $1${RESET}"; }
print_ok()    { echo -e "  ${GREEN}✓${RESET} $1"; }
print_warn()  { echo -e "  ${YELLOW}⚠${RESET}  $1"; }
print_error() { echo -e "  ${RED}✗${RESET} $1"; }

# ── Detect install mode ───────────────────────
# Running from a local clone?
if [[ -f "./SKILL.md" && -d "./references" ]]; then
  MODE="local"
  SOURCE_DIR="."
# Running piped from curl?
else
  MODE="remote"
fi

echo ""
echo -e "${BOLD}Motion for React — Claude Skill Installer${RESET}"
echo "────────────────────────────────────────────"

# ── Check for existing install ────────────────
if [[ -d "$INSTALL_DIR" ]]; then
  print_warn "Existing install found at $INSTALL_DIR"
  read -r -p "  Overwrite? [y/N] " confirm
  if [[ ! "$confirm" =~ ^[Yy]$ ]]; then
    echo "  Aborted."
    exit 0
  fi
fi

# ── Create install directory ──────────────────
print_step "Creating $INSTALL_DIR"
mkdir -p "$INSTALL_DIR/references"
print_ok "Directory ready"

# ── Install files ─────────────────────────────
if [[ "$MODE" == "local" ]]; then
  print_step "Installing from local clone"

  cp "$SOURCE_DIR/SKILL.md" "$INSTALL_DIR/SKILL.md"
  print_ok "SKILL.md"

  REF_COUNT=0
  for f in "$SOURCE_DIR"/references/*.md; do
    cp "$f" "$INSTALL_DIR/references/"
    REF_COUNT=$((REF_COUNT + 1))
  done
  print_ok "$REF_COUNT reference files"

else
  print_step "Downloading from GitHub"

  # Check curl is available
  if ! command -v curl &>/dev/null; then
    print_error "curl is required but not installed."
    exit 1
  fi

  # Download SKILL.md
  curl -fsSL "$REPO_URL/SKILL.md" -o "$INSTALL_DIR/SKILL.md"
  print_ok "SKILL.md"

  # Reference file list — update this if you add new rules
  REFS=(
    "accessibility-reduced-motion"
    "anim-hardware-acceleration"
    "anim-independent-transforms"
    "anim-keyframes-array"
    "anim-opacity-filter"
    "anim-transform-properties"
    "anim-will-change"
    "bundle-dom-animation"
    "bundle-dynamic-features"
    "bundle-lazy-motion"
    "bundle-strict-mode"
    "bundle-use-animate-mini"
    "config-motion-config"
    "exit-animate-presence"
    "exit-mode-wait"
    "exit-unique-keys"
    "gesture-drag-constraints"
    "gesture-drag-elastic"
    "gesture-tap-cancel"
    "gesture-variants-flow"
    "gesture-while-props"
    "layout-dependency"
    "layout-group"
    "layout-id-shared"
    "layout-position-size"
    "layout-scroll"
    "perf-animation-frame"
    "perf-page-in-view"
    "reorder-drag-list"
    "rerender-animate-prop"
    "rerender-motion-value-event"
    "rerender-motion-value"
    "rerender-stable-callbacks"
    "rerender-use-motion-template"
    "rerender-use-transform"
    "rerender-use-velocity"
    "rerender-variants-object"
    "scroll-container-ref"
    "scroll-element-tracking"
    "scroll-offset-configuration"
    "scroll-use-scroll"
    "scroll-use-spring-smooth"
    "scroll-while-in-view"
    "spring-damping-ratio"
    "spring-mass-inertia"
    "spring-physics-based"
    "spring-use-spring-hook"
    "svg-morph-matching-points"
    "svg-motion-components"
    "svg-path-length"
    "svg-viewbox-animation"
  )

  FAIL=0
  for ref in "${REFS[@]}"; do
    FILE="references/${ref}.md"
    if curl -fsSL "$REPO_URL/$FILE" -o "$INSTALL_DIR/$FILE" 2>/dev/null; then
      print_ok "$ref"
    else
      print_warn "Failed to download $ref (skipping)"
      FAIL=$((FAIL + 1))
    fi
  done

  if [[ $FAIL -gt 0 ]]; then
    print_warn "$FAIL file(s) failed to download. Check your connection or the repo URL."
  fi
fi

# ── Verify ────────────────────────────────────
print_step "Verifying install"

if [[ ! -f "$INSTALL_DIR/SKILL.md" ]]; then
  print_error "SKILL.md missing — install failed."
  exit 1
fi

REF_COUNT=$(find "$INSTALL_DIR/references" -name "*.md" | wc -l | tr -d ' ')
print_ok "SKILL.md present"
print_ok "$REF_COUNT reference files installed"

# ── Done ──────────────────────────────────────
echo ""
echo -e "${GREEN}${BOLD}✓ Installed successfully!${RESET}"
echo ""
echo -e "  Location: ${BOLD}$INSTALL_DIR${RESET}"
echo ""
echo "  Next steps:"
echo "  1. Open Claude and go to your project"
echo "  2. Add the skill from: $INSTALL_DIR"
echo "  3. Claude will now apply Motion best practices automatically"
echo ""

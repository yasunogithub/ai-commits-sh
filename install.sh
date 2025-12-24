#!/usr/bin/env bash
# Install tig-*-commit scripts to ~/.local/bin

set -euo pipefail

INSTALL_DIR="$HOME/.local/bin"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Color codes
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}=== Tig AI Commit Scripts Installer ===${NC}\n"

# Create install directory if it doesn't exist
if [ ! -d "$INSTALL_DIR" ]; then
  echo -e "${YELLOW}Directory $INSTALL_DIR does not exist.${NC}"
  read -p "Create it? [y/N] " -n 1 -r
  echo
  if [[ $REPLY =~ ^[Yy]$ ]]; then
    mkdir -p "$INSTALL_DIR"
    echo -e "${GREEN}✓ Created $INSTALL_DIR${NC}\n"
  else
    echo "Installation cancelled."
    exit 1
  fi
fi

# Find all tig-*-commit scripts
SCRIPTS=($(find "$SCRIPT_DIR" -maxdepth 1 -name "tig-*-commit" -type f))

if [ ${#SCRIPTS[@]} -eq 0 ]; then
  echo "No tig-*-commit scripts found in $SCRIPT_DIR"
  exit 1
fi

echo "Found ${#SCRIPTS[@]} script(s):"
for script in "${SCRIPTS[@]}"; do
  basename "$script"
done
echo

# Confirm installation
read -p "Install these scripts to $INSTALL_DIR? [y/N] " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
  echo "Installation cancelled."
  exit 0
fi

# Install each script
echo
INSTALLED_COUNT=0
SKIPPED_COUNT=0

for script in "${SCRIPTS[@]}"; do
  script_name=$(basename "$script")
  dest="$INSTALL_DIR/$script_name"

  if [ -f "$dest" ]; then
    echo -e "${YELLOW}⚠ $script_name already exists${NC}"
    read -p "  Overwrite? [y/N] " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
      echo -e "  Skipped $script_name"
      ((SKIPPED_COUNT++))
      continue
    fi
  fi

  cp "$script" "$dest"
  chmod +x "$dest"
  echo -e "${GREEN}✓ Installed $script_name${NC}"
  ((INSTALLED_COUNT++))
done

# Summary
echo
echo -e "${BLUE}=== Installation Summary ===${NC}"
echo -e "${GREEN}Installed: $INSTALLED_COUNT${NC}"
if [ $SKIPPED_COUNT -gt 0 ]; then
  echo -e "${YELLOW}Skipped:   $SKIPPED_COUNT${NC}"
fi

# Check if ~/.local/bin is in PATH
if [[ ":$PATH:" != *":$INSTALL_DIR:"* ]]; then
  echo
  echo -e "${YELLOW}⚠ Warning: $INSTALL_DIR is not in your PATH${NC}"
  echo
  echo "Add the following line to your shell rc file (~/.bashrc or ~/.zshrc):"
  echo
  echo -e "${BLUE}  export PATH=\"\$HOME/.local/bin:\$PATH\"${NC}"
  echo
fi

echo
echo -e "${GREEN}Done!${NC}"

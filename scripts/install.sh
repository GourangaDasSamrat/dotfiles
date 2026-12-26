#!/bin/bash

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

source "$SCRIPT_DIR/lib/softwares.sh"
source "$SCRIPT_DIR/lib/wallpapers.sh"
source "$SCRIPT_DIR/lib/fonts.sh"
source "$SCRIPT_DIR/lib/dotfiles.sh"

failed=()
for step in install_packages setup_wallpapers setup_fonts setup_dotfiles; do
  "$step" || failed+=("$step")
done

echo ""
if ((${#failed[@]})); then
  echo "Installation finished with errors in: ${failed[*]}" >&2
  echo "Check the messages above, fix the problem and run the script again." >&2
  exit 1
fi

echo "Installation complete!"
echo "Note: Run 'source ~/.zshrc' or restart your terminal to apply changes."

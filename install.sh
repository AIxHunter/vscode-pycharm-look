#!/usr/bin/env bash
# Puts this PyCharm-style look on VS Code on this machine (Linux or macOS).
# An existing settings.json is backed up next to the new one, then replaced.
set -euo pipefail
cd "$(dirname "$0")"

case "$(uname -s)" in
  Darwin) user_dir="$HOME/Library/Application Support/Code/User" ;;
  *)      user_dir="${XDG_CONFIG_HOME:-$HOME/.config}/Code/User" ;;
esac
user_dir="${VSCODE_USER_DIR:-$user_dir}"

if ! command -v code >/dev/null; then
  echo "The 'code' command isn't on your PATH." >&2
  echo "On macOS, run \"Shell Command: Install 'code' command in PATH\" in VS Code, then run this again." >&2
  exit 1
fi

echo "== Installing extensions"
for ext in $(grep -v '^#' extensions.txt); do
  code --install-extension "$ext" --force </dev/null
done
# The Commit and Git Log views aren't on the Marketplace: get the latest release from GitHub
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
curl -fsSL -o "$tmp/intellij-style-git.vsix" \
  https://github.com/AIxHunter/IntelliJ-Style-Git/releases/latest/download/intellij-style-git.vsix
code --install-extension "$tmp/intellij-style-git.vsix" --force </dev/null

echo "== Copying settings to $user_dir"
mkdir -p "$user_dir"
cp pycharm-style.css "$user_dir/pycharm-style.css"
if [ -s "$user_dir/settings.json" ]; then
  backup="$user_dir/settings.json.backup-$(date +%Y%m%d-%H%M%S)"
  cp "$user_dir/settings.json" "$backup"
  echo "Your old settings are saved in $backup"
fi
# settings.json holds the full path of the CSS file, so point it at this machine's copy
css_uri="file://$(printf '%s' "$user_dir/pycharm-style.css" | sed 's/ /%20/g')"
sed "s|\"file://[^\"]*/pycharm-style.css\"|\"${css_uri//&/\\&}\"|" settings.json > "$user_dir/settings.json"

# The Custom CSS extension edits VS Code's own workbench.html, so your user must be able to write there.
echo "== Checking that VS Code's files can be edited"
code_bin="$(readlink -f "$(command -v code)")"
root="$(dirname "$(dirname "$code_bin")")"
[ -d "$root/resources/app" ] && root="$root/resources/app"
workbench=""
for d in electron-browser electron-sandbox; do
  [ -d "$root/out/vs/code/$d/workbench" ] && workbench="$root/out/vs/code/$d/workbench" && break
done
if [ -z "$workbench" ]; then
  echo "Couldn't find VS Code's workbench folder (a snap or flatpak install?). The colors will work,"
  echo "but the rounded panels and the blue button need a normal install (.deb, .rpm or the macOS app)."
elif [ -w "$workbench" ]; then
  echo "OK: $workbench"
else
  echo "Giving your user write access to $workbench (sudo will ask for your password)"
  sudo chown -R "$(id -un)" "$workbench"
fi

cat <<'MSG'

Done. In VS Code, open the Command Palette (F1) and:
  1. Run "Enable Custom CSS and JS", then quit VS Code completely and open it again.
  2. When it says the installation appears to be corrupt, click the gear on that message and
     choose "Don't Show Again". It is only the CSS change, nothing is broken.
  3. Run "View: Set Panel Alignment to Justify", so the Git panel spans the whole bottom.
MSG

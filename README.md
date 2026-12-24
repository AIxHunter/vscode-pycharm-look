# PyCharm look for VS Code

![VS Code with the PyCharm look: rounded panels on a lighter frame, the blue activity bar button, the Commit view beside the editor and the Git log across the bottom](docs/screenshot.png)

My VS Code setup that looks like PyCharm: JetBrains Darcula colors, two-tone frame and content,
rounded panels, the blue activity bar button, and IntelliJ-style Commit and Git Log views.

## Install (Linux or macOS)

```sh
git clone https://github.com/AIxHunter/vscode-pycharm-look.git
cd vscode-pycharm-look
./install.sh
```

The script installs the extensions, backs up your current `settings.json` and replaces it, and
prints the three last steps to do inside VS Code.

On Windows, do it by hand: install the extensions listed in `extensions.txt` and
[intellij-style-git.vsix](https://github.com/AIxHunter/IntelliJ-Style-Git/releases/latest/download/intellij-style-git.vsix), copy `settings.json` and `pycharm-style.css` to `%APPDATA%\Code\User`, change
the path in `vscode_custom_css.imports` to
`file:///C:/Users/<you>/AppData/Roaming/Code/User/pycharm-style.css`, start VS Code once as
administrator to run "Enable Custom CSS and JS", then follow steps 2 and 3 that `install.sh` prints.

## After a VS Code update

An update replaces the patched file, so the rounded panels and the blue button disappear. Run
`./install.sh` again (it replaces `settings.json` with the one here and keeps a backup), then run
"Enable Custom CSS and JS" and restart VS Code.

## What's inside

| File | What it does |
| --- | --- |
| `settings.json` | theme, colors and the other VS Code settings |
| `pycharm-style.css` | blue activity bar button and rounded panels, loaded by the Custom CSS and JS Loader extension |
| `extensions.txt` | the theme and the Custom CSS and JS Loader |

The Commit and Git Log views come from [IntelliJ-Style-Git](https://github.com/AIxHunter/IntelliJ-Style-Git):
`install.sh` downloads its latest release.

To save changes made on this machine back here (Linux):

```sh
cp ~/.config/Code/User/{settings.json,pycharm-style.css} . && git commit -am "Update settings"
```

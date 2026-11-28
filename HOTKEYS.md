# Hotkeys

VS Code keys for Emacs. All of them are in `extras/vscode.el`, in one keymap.
To change a key, press `Ctrl+,`, edit the line, and restart Emacs.

`C-g` stays the Emacs cancel key. `Esc` also cancels.

## Files

| Key | Action |
|---|---|
| `Ctrl+P` | Quick open a file in the project |
| `Ctrl+O` | Open a file by path |
| `Ctrl+R` | Open a recent file |
| `Ctrl+N` | New empty buffer |
| `Ctrl+S` | Save |
| `Ctrl+Shift+S` | Save as |
| `Ctrl+W` | Close the file |
| `Ctrl+Tab` / `Ctrl+Shift+Tab` | Next / previous tab |
| `Ctrl+,` | Open the settings file |

## Find

| Key | Action |
|---|---|
| `Ctrl+F` | Find in the file. `Enter` next, `Shift+Enter` previous, `Esc` close |
| `Ctrl+Shift+H` | Replace in the file |
| `Ctrl+Shift+F` | Search in the project (ripgrep) |
| `Ctrl+Shift+P` or `F1` | Command palette |
| `Ctrl+Shift+O` | Go to a symbol in the file |
| `Ctrl+T` | Go to a symbol in the project |
| `Alt+G G` | Go to a line |

## Edit

| Key | Action |
|---|---|
| `Ctrl+C` / `Ctrl+X` / `Ctrl+V` | Copy / cut / paste |
| `Ctrl+Z` / `Ctrl+Y` | Undo / redo |
| `Ctrl+A` | Select all |
| `Ctrl+/` | Comment the line or the selection |
| `Ctrl+D` | Select the word, then the next match (multi-cursor) |
| `Ctrl+Shift+L` | Select all matches |
| `Alt+Click` | Add a cursor |
| `Alt+Up` / `Alt+Down` | Move the line |
| `Shift+Alt+Up` / `Shift+Alt+Down` | Copy the line up / down |
| `Ctrl+Shift+K` | Delete the line |
| `Tab` | Accept the completion |

## Code

| Key | Action |
|---|---|
| `F12` | Go to definition |
| `Shift+F12` | Find references |
| `Alt+Left` / `Alt+Right` | Go back / forward |
| `F2` | Rename (language server), or replace in the project |
| `Shift+Alt+F` | Format |
| `Ctrl+.` | Quick fix (language server) |
| `F8` / `Shift+F8` | Next / previous problem |
| `Ctrl+C T` | Make or update the tags file |
| `Ctrl+C L` | Start the language server for this project |

`F12` uses ctags. The first time in a project, it asks three questions:
answer `y`, then `Enter`, then `Enter`. Then press `F12` again.

## Panels

| Key | Action |
|---|---|
| `Ctrl+B` | File tree |
| `` Ctrl+` `` | Terminal |
| `Ctrl+Shift+G` | Git (Magit) |
| `Ctrl+Shift+I` | AI chat. A selected region goes into the prompt |
| `Ctrl+\` | Split the editor |
| `F6` | Go to the next panel |
| `Ctrl+=` / `Ctrl+-` / `Ctrl+0` | Zoom in / out / reset |

In the AI chat: `Ctrl+Enter` sends, `Ctrl+C M` changes the model.

# NVF Cheatsheet

## General, Editing & Macros

| Key                   | Mode     | Action                                                                                                             |
| :-------------------- | :------- | :----------------------------------------------------------------------------------------------------------------- |
| `kj`                  | Insert   | Escape to Normal mode                                                                                              |
| `<Esc><Esc>`          | Terminal | Exit Terminal mode                                                                                                 |
| `q`                   | Normal   | Clear search highlight if active, otherwise record/stop macro (`qa` → edit → `q`, replay with `@a` / `@@` / `5@a`) |
| `<leader>a` / `<C-a>` | Normal   | Select All (`ggVG`)                                                                                                |
| `<C-d>` / `<C-u>`     | Normal   | Scroll down / up (cursor centered)                                                                                 |
| `n` / `N`             | Normal   | Next / previous search result (centered)                                                                           |
| `J`                   | Normal   | Join lines without moving cursor                                                                                   |
| `<A-j>` / `<A-k>`     | Normal   | Move current line down / up                                                                                        |
| `J` / `K`             | Visual   | Move selected block down / up                                                                                      |
| `<` / `>`             | Visual   | Indent left / right (keep selection)                                                                               |
| `<leader>p`           | Visual   | Paste without overwriting yank register                                                                            |
| `<leader>sr`          | Normal   | Search & replace word under cursor across file                                                                     |
| `ciq` / `cab`         | Normal   | `mini.ai`: change inside any quote / around any bracket                                                            |
| `<leader>?`           | Normal   | Open this cheatsheet (`:Cheatsheet`)                                                                               |

## Files, Windows & Buffers

| Key                                   | Action                                                                          |
| :------------------------------------ | :------------------------------------------------------------------------------ |
| `-`                                   | Open parent directory in **Oil** (`q` closes)                                   |
| `<leader>e` / `<leader>E`             | Toggle **Neo-tree** / reveal current file in Neo-tree                           |
| `<C-h>` / `<C-j>` / `<C-k>` / `<C-l>` | Focus left / down / up / right split                                            |
| `<S-h>` / `<S-l>`                     | Previous / next buffer                                                          |
| `<leader>bb`                          | Switch to alternate buffer (`#`)                                                |
| `<leader>bd`                          | Smart buffer delete (preserves Neo-tree/split layout, prompts if modified)      |
| `q`                                   | Close throwaway windows (`help`, `qf`, `man`, `checkhealth`, `oil`, run output) |

## Telescope (Find)

| Key                         | Action                                 |
| :-------------------------- | :------------------------------------- |
| `<leader>ff`                | Find files                             |
| `<leader>fg`                | Live grep (search text across project) |
| `<leader>fb`                | Open buffers                           |
| `<leader>fr`                | Recent files                           |
| `<leader>fw`                | Grep word under cursor                 |
| `<leader>/`                 | Fuzzy search current buffer            |
| `<leader>fs`                | LSP document symbols                   |
| `<leader>ft`                | Find TODOs (`TodoTelescope`)           |
| `<leader>fh` / `<leader>fk` | Help tags / search keymaps             |

## LSP, Diagnostics & Navigation

| Key                   | Action                                               |
| :-------------------- | :--------------------------------------------------- |
| `gd`                  | Go to definition (Telescope)                         |
| `<leader>cm`          | Toggle `render-markdown` (rendered vs. raw Markdown) |
| `K`                   | Hover documentation                                  |
| `grn` / `gra` / `grr` | Built-in LSP: rename / code action / references      |
| `[d` / `]d`           | Previous / next diagnostic                           |
| `<leader>cd`          | Open line diagnostics float                          |
| `<leader>cf`          | Format buffer                                        |
| `<leader>cb`          | Toggle Treesitter breadcrumbs winbar                 |
| `<leader>xx`          | Toggle Trouble diagnostics list                      |
| `<leader>xd`          | Toggle diagnostics on/off                            |
| `[[` / `]]`           | Previous / next illuminated reference                |
| `[t` / `]t`           | Previous / next TODO comment                         |

## Terminal, Runner, LaTeX & Notifications

| Key                         | Action                                                                                                       |
| :-------------------------- | :----------------------------------------------------------------------------------------------------------- |
| `<leader>r`                 | Run project (`Cargo.toml` → `cargo run`, `Makefile` → `make`, `.py` → `python3`) in bottom split (`q` wipes) |
| `<leader>tt` / `<leader>tf` | Toggle horizontal / floating terminal                                                                        |
| `\ll` / `\lk`               | VimTeX: start / stop continuous `latexmk` compiler (notifies via Noice)                                      |
| `\le`                       | VimTeX: open compile errors                                                                                  |
| `<leader>nd` / `<leader>nh` | Dismiss Noice notifications / view notification history                                                      |

## Theme Engine & Matugen

| Command / Action               | Effect                                                                     |
| :----------------------------- | :------------------------------------------------------------------------- |
| `:ThemePreset harmony\|mono`   | Switch live between multicolor (`harmony`) and single-hue (`mono`) presets |
| `:ThemeMood soft\|moon\|vivid` | Adjust lightness & chroma mood live                                        |
| `:ThemeTint <0.0 - 1.0>`       | Adjust wallpaper hue pull strength live                                    |
| `:ThemeSave`                   | Persist current preset/mood/tint to `~/.config/nvf/theme.lua`              |
| `:ThemeEdit`                   | Open `~/.config/nvf/theme.lua` (auto-reloads on `:w`)                      |
| `:ThemeDebug`                  | Print active preset, mood, tint, and all resolved hex colors               |
| `:MatugenReload`               | Force reload `~/.cache/matugen/nvim-colors.lua` + user config              |
| `W` (in Yazi)                  | Pick source color index → update `awww`, Noctalia, and Matugen live        |

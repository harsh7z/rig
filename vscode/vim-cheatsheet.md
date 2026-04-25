# Vim Keybindings Cheat Sheet

## Modes
| Key | Mode |
|---|---|
| `i` | Insert mode (type normally) |
| `Esc` | Back to Normal mode |
| `v` | Visual mode (select text) |
| `V` | Visual Line mode (select full lines) |
| `Ctrl + v` | Visual Block mode (column select) |

## Navigation
| Key | Action |
|---|---|
| `h j k l` | Left, Down, Up, Right |
| `w` | Next word |
| `b` | Previous word |
| `0` | Start of line |
| `$` | End of line |
| `gg` | Top of file |
| `G` | Bottom of file |
| `:50` or `50G` | Jump to line 50 |
| `5j` / `5k` | Jump 5 lines down/up |
| `{` / `}` | Jump between blocks |
| `%` | Jump to matching bracket |
| `f(` | Jump to next `(` on line |
| `Ctrl + d` | Half page down |
| `Ctrl + u` | Half page up |
| `Ctrl + o` | Jump back to previous location |
| `Ctrl + i` | Jump forward |
| `zz` | Center current line on screen |

## Editing
| Key | Action |
|---|---|
| `i` | Insert before cursor |
| `a` | Insert after cursor |
| `o` | New line below + insert |
| `O` | New line above + insert |
| `x` | Delete character |
| `dd` | Delete line |
| `yy` | Copy (yank) line |
| `p` | Paste below |
| `P` | Paste above |
| `u` | Undo |
| `Ctrl + r` | Redo |
| `.` | Repeat last action |
| `>>` / `<<` | Indent / unindent line |

## Power Moves (change inside)
| Key | Action |
|---|---|
| `ciw` | Change word |
| `ci"` | Change inside quotes |
| `ci'` | Change inside single quotes |
| `ci(` | Change inside parentheses |
| `ci{` | Change inside braces |
| `ci[` | Change inside brackets |
| `cit` | Change inside HTML tag |
| `di"` | Delete inside quotes |
| `da"` | Delete around quotes (includes quotes) |
| `vi{` | Select inside braces |
| `va{` | Select around braces |

## Multi-line
| Key | Action |
|---|---|
| `5dd` | Delete 5 lines |
| `3yy` | Copy 3 lines |
| `V` then `j/k` | Select lines, then `d` to delete or `y` to copy |
| `>` / `<` | Indent/unindent in visual mode |

## Search
| Key | Action |
|---|---|
| `/text` | Search forward |
| `?text` | Search backward |
| `n` | Next match |
| `N` | Previous match |
| `*` | Search word under cursor |

## VS Code specific (with Vim)
| Key | Action |
|---|---|
| `gd` | Go to definition |
| `gr` | Go to references |
| `gh` | Show hover tooltip |

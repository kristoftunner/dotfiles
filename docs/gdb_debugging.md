# Debugging cheat sheet (gdb)

Plain gdb in the terminal, with the TUI for a source view. Settings live in `~/.gdbinit`. The Alt-keys come from the `$if gdb` block in `~/.inputrc`.

## Setup (once)

- `setup.sh` copies `.gdbinit` to `~/.gdbinit`. Copy it again after you edit it in the repo.
- `~/.inputrc` holds the Alt-key macros. A new gdb picks up changes.
- Build with debug info (`-g`, Debug/RelWithDebInfo), otherwise there is no source to show.

## Start

1. `gdb ./my_app`, or `gdb --args ./my_app --flag` to pass arguments.
2. `b file.cpp:42` or `b my_func` sets a breakpoint.
3. `Alt-r` runs the program. **Ctrl-X A** turns on the TUI with the source view.
4. `sb` saves the breakpoints. They load again on the next start (see below).

## Keys

The Alt-keys only work at the `(gdb)` prompt. Use **Ctrl-C** to pause a program that is running.

| Key | Action |
|---|---|
| `Alt-r` | Run / restart |
| `Alt-c` | Continue |
| `Alt-n` `Alt-s` `Alt-o` | Step over / into / out (`next` / `step` / `finish`) |
| `Alt-a` `Alt-i` | One machine instruction, over / into (`nexti` / `stepi`) |
| `Alt-k` | Kill the program, keep gdb open |
| `Alt-Up` `Alt-Down` | One frame out / in (`up` / `down`) |
| `Alt-t` | Backtrace |
| `Alt-v` | Locals of the current frame |
| `F5` `F6` `F7` `F8` | Continue / finish / step / next. **Only work with the TUI off** |

## TUI / layouts

| Key | Action |
|---|---|
| **Ctrl-X A** | Turn the TUI on/off. The first time, it opens the **source** layout |
| **Ctrl-X 1** | Layout with one window (source) |
| **Ctrl-X 2** | Layout with two windows (source + asm / regs) |
| `Alt-l` | Next layout: src → asm → split → regs |
| `Alt-w` / Ctrl-X O | Focus the next window. Arrow keys scroll the window that has focus |
| `Alt-g` / Ctrl-L | Redraw when program output garbles the screen |
| Ctrl-X S | SingleKey mode: bare `n` `s` `f` `c` `u` `d` `r`, `q` to leave |

Commands: `layout src` (`la src`), `layout asm`, `layout split`, `layout regs`, `tui disable`.

In the TUI, F-keys don't get through to gdb, so use the Alt-keys there.

## Breakpoints per program

- `sb`: save this program's breakpoints. With no breakpoints, it deletes the saved set.
- `lb`: load them. This happens on its own at the first prompt.
- They are stored in `~/.cache/gdb/breakpoints`, keyed by the program's absolute path.

## Useful commands

| Command | Action |
|---|---|
| `p expr` / `p *ptr@10` | Print a value / the first 10 elements |
| `display expr` | Print it again after every step |
| `watch var` | Stop when it changes |
| `b file.cpp:42 if i == 5` | Conditional breakpoint |
| `tbreak` / `until 50` | Breakpoint that fires once / run to line 50 |
| `info b` / `d 2` / `disable 2` | List / delete / disable breakpoints |
| `info args` / `frame 3` | Arguments / jump to a frame |
| `ptype var` | Show the type (pretty printing and the real derived type are on) |

## Defaults from `.gdbinit`

- History is saved to `~/.gdb_history`. No confirm prompts, no pager.
- Pretty printing of structs, the real derived type behind base pointers, Intel disassembly.
- The TUI is off at start, with compact source and line borders.

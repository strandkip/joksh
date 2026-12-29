joksh
=====

joksh is the portable OpenBSD Korn shell, [oksh](https://github.com/ibara/oksh),
with multi-line command-line editing (`set -o multiline`) and a handful of
fixes to the vi and emacs line editors. It is not an official OpenBSD project,
and it is not part of oksh.

**joksh is written by a robot engineering team.** Its changes were written,
tested and documented by Claude, an AI model made by
[Anthropic](https://www.anthropic.com), managed by Joe Abley, human overlord
(wannabe). The commit history says who wrote what: commits by Claude are
authored by Claude, and changes by other people keep their own names.

Why?
----

OpenBSD's ksh edits a long command line in a one-row window that scrolls
sideways. ksh93 has `set -o multiline`, which lets the line run on over as
many rows of the screen as it needs, and that is what joksh adds, for both vi
and emacs mode.

The OpenBSD developers have said that they cannot accept code written by AI:
its copyright status is unclear, so whoever submits it cannot grant OpenBSD
the licence it needs. That is a fair position, and joksh does not try to argue
with it. The multiline feature is several hundred lines written mostly by
Claude, so it lives here instead. Some of the smaller bug fixes found along the
way were sent to OpenBSD's tech@ mailing list in November 2026. joksh does not
expect them to be taken, and no more are being offered: joksh carries its fixes
itself, for as long as they are needed.

Using it
--------

Build and install it as you would oksh:

```
$ ./configure
$ make
$ make test
$ sudo make install
```

This installs `joksh` and its manual page, `joksh.1`; add the path to
`/etc/shells` if you want it as a login shell. `--enable-ksh` and
`--enable-sh` work as they do for oksh. `make test`, in a tree built in
place, runs OpenBSD's line editing tests, joksh's own, and each set again
with `multiline` on a terminal that cannot support it, where nothing may
change. To install joksh with MacPorts, or as an OpenBSD package, see
`packaging/README.md`.

Then, in `~/.kshrc` or wherever you set your editing mode:

```
set -o vi -o multiline
```

`multiline` is off unless you set it. It needs a terminal with automatic
margins that can move the cursor up and clear to the end of the screen; on any
other terminal the line is shown in the usual scrolling window, as is a line
taller than the screen, one with a character that may not take exactly one
column, such as a combining mark, an East Asian character or an emoji, or one
with bytes that are not valid UTF-8. When the terminal changes width the line
is drawn again, though part of the old one may be left above it. See
`multiline` under `set` in `joksh(1)`.

On a line that takes up several rows, `k` and `j` in vi mode, and the up and
down arrows in emacs mode, move the cursor from row to row, and go on to the
history from the first row and the last. `-`, `+`, `^P` and `^N` always go
straight to the history. ksh93's `multiline` has no such movement: there, `k`
and `j` always go to the history.

`$JOKSH_VERSION` says which joksh you have, such as `joksh 1.0`; joksh
numbers its own releases. `$OKSH_VERSION` says which release of oksh it is
built on. `$KSH_VERSION` is pdksh's, as in oksh, with joksh's after it:
`@(#)PD KSH v5.2.14 99/07/13.2 (joksh 1.0)`, so that scripts which look for
`PD KSH` still find it.

joksh has been built and tested on Linux, and on macOS 15 on Intel and
macOS 27 on Apple silicon, where the MacPorts port builds joksh 1.0 and
passes all its tests. An earlier, vi-only version of the multiline code has
been in daily use on macOS. On OpenBSD 8.0 on amd64, in a VM, the OpenBSD
port builds and installs joksh 1.0, and the tests pass once they are given
longer to wait for the shell (`EDITWAIT=100 make test`). joksh 1.1 builds
from source and passes its tests on Linux, on macOS 27 on Apple silicon, and
on OpenBSD 8.0 on arm64, in an emulated VM. Reports from other systems are
welcome.

What joksh changes
------------------

Everything else is oksh 7.9 as released. In the order of the commits on
`main`:

| Change | By | Upstream |
| --- | --- | --- |
| Import OpenBSD's line editing tests, and run them from `make test` | Claude | joksh only |
| Fix emacs and vi mode using the wrong terminal width after a resize | Kirill A. Korinsky | in OpenBSD since 9 December 2026 ([fdb6235](https://github.com/openbsd/src/commit/fdb6235)) |
| Fix emacs mode's UTF-8 display | Kirill A. Korinsky | in OpenBSD since 9 December 2026 ([76f5ada](https://github.com/openbsd/src/commit/76f5ada)) |
| Fix vi mode's UTF-8 window display | Kirill A. Korinsky | in OpenBSD since 9 December 2026 ([5ea383f](https://github.com/openbsd/src/commit/5ea383f)) |
| Don't count newlines and tabs twice in the prompt width | Joe Abley | sent to tech@, November 2026 |
| Keep the vi cursor inside the line at UTF-8 continuation bytes | Joe Abley | sent to tech@, November 2026 |
| Count a prompt's width in columns, not bytes | Joe Abley | sent to tech@, November 2026 |
| Don't let vi `cw` on an empty line read before the line buffer | Joe Abley | sent to tech@, November 2026 |
| Make vi mode's window buffers big enough for stray UTF-8 bytes | Claude | the part of a tech@ fix that Kirill's does not cover |
| Let emacs `^]` and `^[^]` search for a UTF-8 character | Joe Abley | sent to tech@, November 2026 |
| Clear the emacs mark when a history line replaces the buffer | Claude | not offered |
| Let vi `f`, `F`, `t`, `T` and `r` act on a whole UTF-8 character | Claude | not offered |
| Don't complete a command from a word with a control character, which could run a command | Claude | not offered |
| Start every vi search with an empty pattern on a saved line | Claude | not offered; OpenBSD fixed part of it on 27 December 2026 ([22854d6](https://github.com/openbsd/src/commit/22854d6)) |
| Don't let emacs yank-pop go back past a yank that did not fit | Claude | not offered |
| Keep the line when a word to complete cannot be parsed or expanded, as with an unfinished `${` | Claude | not offered |
| Include `curses.h` before `term.h`, so that ncurses is found by compilers older than C11 | Claude | not offered |
| Build again without curses (`./configure --disable-curses`), though without `multiline` | Claude | not offered |
| Expand `${...}` with a word correctly after more than 32,767 bytes in the same word | Claude | not offered |
| Make room for the spaces that `echo` puts between empty arguments | Claude | not offered |
| Free the right thing when `MAILPATH` starts with an empty path | Claude | not offered |
| Report a command killed by a real-time signal, on Linux, without reading past the table of signals | Claude | not offered |
| Keep the vi editor inside its buffers after a macro, a completion or a very large count | Claude | not offered |
| Keep the emacs editor inside its buffers with long bindings, large arguments and long history lines | Claude | not offered |
| The `multiline` option, for vi and emacs mode | Claude | joksh only |
| The name joksh, `$JOKSH_VERSION`, this README and the manual's history | Claude | joksh only |

Each commit message explains its change, and most fixes come with a test that
fails without them. The bug fixes come first, directly on top of oksh, so that
each can be dropped if oksh gets it, or a fix like it, from OpenBSD.

How joksh follows oksh
----------------------

joksh is meant to stay a small, separate set of changes on top of oksh, which
follows OpenBSD's ksh, so that a new release of either is easy to take.

* The `vendor` branch is oksh exactly as released, with its full history.
* `main` is `vendor` with joksh's commits on top, in the order above.
* Each joksh release is tagged, as `joksh-1.0`, so that it stays reachable
  when `main` moves on.

For a new oksh release:

```
$ git remote add oksh https://github.com/ibara/oksh   # once
$ git fetch oksh --tags
$ git branch -f vendor oksh/main
$ git rebase vendor main
$ make test
```

A rebase drops a joksh fix that has arrived upstream unchanged; one that
arrived in another form shows up as a conflict, and the joksh commit should
then be dropped by hand. Taking a new oksh release makes a new joksh
release: give it a new version in `version.c`, update the table
above, then push `vendor`, push `main` with `--force-with-lease` (it has
been rebased), and make the release.

joksh changes the files it shares with oksh as little as it can: the `oksh.1`
manual page is renamed `joksh.1`, oksh's README is kept as `README.oksh`, and
apart from the fixes themselves its changes are additions. Where `multiline`
hooks into code that also runs without it, joksh adds to that code rather
than rewriting it, so that, fixes aside, what runs with the option off is
oksh's.

Reporting problems
------------------

Please report problems with joksh as issues on
[strandkip/joksh](https://github.com/strandkip/joksh/issues), or by e-mail to
jabley@strandkip.nl, not to oksh or OpenBSD, unless you can show them with a
stock oksh or OpenBSD ksh too. Pull requests and suggestions are welcome in the
same places.

Thanks
------

joksh stands on a great deal of other people's work:

* **pdksh**, the public domain Korn shell, created by Eric Gisin from Charles
  Forsyth's public domain Bourne shell clone, and maintained over the years by
  John R. MacMillan, Simon J. Gerraty and Michael Rendell, with many others
  listed in `CONTRIBUTORS`.
* **The [OpenBSD project](https://www.openbsd.org)**, which has kept pdksh
  alive and well as its `ksh` for decades. Its source is at
  [openbsd/src](https://github.com/openbsd/src/tree/master/bin/ksh), mirrored
  from OpenBSD's CVS. The line editing tests joksh runs are OpenBSD's, by
  Ingo Schwarze and Anton Lindqvist.
* **[oksh](https://github.com/ibara/oksh)**, Brian Callahan's portable
  OpenBSD ksh, which joksh is built on; see `README.oksh` for its own README,
  with the systems and compilers it is known to work with.
* **Kirill A. Korinsky**, whose ksh fixes joksh carries from
  his work on OpenBSD's.

Licence
-------

As for oksh: the main Korn shell files are public domain (see `LEGAL`), and
the portability files are BSD or ISC licensed, as their headers say. joksh's
own changes are offered on the same terms as the files they are in. As they
were written mostly by an AI model, it is not settled whether copyright
applies to them at all; where it does, those are the terms.

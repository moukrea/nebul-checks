# nebul-checks

The public checks of the `nebul-*` crates, the code jaunt and daffin share. Their source, `moukrea/nebul-src`, is private; this
repository holds no line of it. It holds five files only, in its whole history: this page, the licence of the crates (`LICENSE`,
AGPL-3.0), and the launch files `.github/workflows/checks.yml`, `.github/workflows/apple.yml` and `checkout-candidate.sh`. The
first job of every run, `guard`, fails when any other path appears in the tree or in any commit.

## What a run is

A version of the crates gets its number only after three green passes on the same commit of their source: the checks here,
jaunt's tests on it, and daffin's tests on it.

- **`Checks <commit>`** (`checks.yml`): the crates' own checks, on Linux (x86-64 and ARM) and on Windows: formatting, clippy
  with warnings denied and every crate's tests (`linux-x86_64`, `linux-aarch64`, `windows-x86_64`), then each crate alone with
  each set of features jaunt or daffin builds it with (`products-<platform>`). The job `verdict` is green only when every other
  job succeeded.
- **`Apple <commit>`** (`apple.yml`): the same checks on GitHub's Mac runners. No version waits on it; a Mac or iPhone edition
  of a product goes out only on a version whose Apple run is green. It does not prove what needs a real Mac or iPhone: capture
  of a real screen and its permission prompts, a real display, real input devices, a signed app's behaviour, the hardware
  encoders.

A run fetches exactly one commit of the source with a read-only key held by this repository alone, deletes the key before
anything is built, and caches and uploads nothing. Its diagnostics are short: a file, a line and a message, without the code
around them.

## Licence

The crates are licensed under the GNU Affero General Public License, version 3 (`LICENSE`).

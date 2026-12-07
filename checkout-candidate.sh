#!/usr/bin/env bash
# checkout-candidate.sh <commit>: one commit of the crates' private source (moukrea/nebul-src) into src/, with this repository's
# read-only deploy key (NEBUL_KEY, the secret NEBUL_SRC_READ_KEY), then the crates' dependencies from crates.io; the key is
# deleted before anything is built. Run by checks.yml and apple.yml, in a step of its own: no later step holds the key.
set -euo pipefail
sha=${1:-}
[[ "$sha" =~ ^[0-9a-f]{40}$ ]] || { echo '::error::the candidate is a full commit id (40 lowercase hexadecimal characters)'; exit 2; }
[ -n "${NEBUL_KEY:-}" ] || { echo '::error::NEBUL_SRC_READ_KEY is missing (a read-only deploy key of moukrea/nebul-src)'; exit 1; }
[ ! -e src ] || { echo '::error::src/ exists already'; exit 1; }
# Git's own ssh reads Unix paths (on Windows, Git Bash's: a Windows path's backslashes would be escapes).
tmp=${RUNNER_TEMP:?}
if command -v cygpath > /dev/null; then tmp=$(cygpath -u "$tmp"); fi
key="$tmp/nebul_src_read"
trap 'rm -f "$key"' EXIT
(umask 077 && printf '%s\n' "$NEBUL_KEY" > "$key")
unset NEBUL_KEY
# GitHub's host key, pinned (https://docs.github.com/en/authentication/keeping-your-account-and-data-secure/githubs-ssh-key-fingerprints).
echo 'github.com ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOMqqnkVzrm0SdG6UOoqKLsabgH5C9okWi0dh2l9GKJl' > "$tmp/known_hosts"
export GIT_SSH_COMMAND="ssh -i $key -o IdentitiesOnly=yes -o UserKnownHostsFile=$tmp/known_hosts -o StrictHostKeyChecking=yes"
git init -q src
git -C src fetch -q --no-tags --depth 1 git@github.com:moukrea/nebul-src.git "$sha"
git -C src checkout -q --detach FETCH_HEAD
got=$(git -C src rev-parse HEAD)
[ "$got" = "$sha" ] || { echo "::error::fetched $got, not $sha"; exit 1; }
rm -f "$key"
unset GIT_SSH_COMMAND
# The crates' dependencies: crates.io's only (no git dependency in the lock, checked first), fetched before the key would matter.
if grep -q '^source = "git+' src/Cargo.lock; then echo '::error::src/Cargo.lock names a git dependency'; exit 1; fi
(cd src && cargo fetch --locked)
echo "nebul-src $sha in src/ ($(git -C src log -1 --format=%cs))"

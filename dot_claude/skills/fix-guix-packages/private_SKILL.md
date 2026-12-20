---
name: fix-guix-packages
description: Diagnose and fix broken Guix package definitions (.scm files) — build failures, sanity-check errors, failing test suites, version conflicts, dependency mismatches. Use whenever the user shares a Guix package/channel .scm file with a build error, pastes `guix build`/`guix build -e` output that failed, or asks why a Guix package won't build or pass its checks. Always verify against real upstream sources before answering — never diagnose from memory alone.
---

# Fix Guix Packages

## Core principle: verify, don't guess

The user has been burned before by answers that sound plausible but come straight
from training-data memory about a package's behavior, version, or dependencies.
Package ecosystems (PyPI, crates.io, npm, etc.) move fast and a model's memory of
"what version X requires" or "how build system Y behaves" goes stale quickly.

**Important limitation to be upfront about**: this environment does not have `guix`
installed, and its network is restricted to a domain allowlist (pypi.org,
files.pythonhosted.org, crates.io, github.com, npmjs.org, etc.) that does NOT include
Guix substitute servers or the user's private channels (gricad-gitlab.univ-grenoble-alpes.fr,
codeberg.org). So this skill can NOT literally run `guix build` or `guix hash` end to
end. What it CAN do, and must always do before answering, is:

- Pull the actual upstream source (sdist/tarball/git clone) of the package(s) involved
- Read its real build metadata (`pyproject.toml`, `Cargo.toml`, `setup.py`, CI config)
- Cross-check real declared dependency versions/constraints against what the .scm
  defines
- Independently reproduce hash conversions when relevant (see "Verifying hashes"
  below) instead of trusting memory of what a hash "should" be
- Reproduce the actual failure locally when possible (e.g. `pip download` + inspect,
  or build the upstream project's own test/check step outside of Guix) to confirm the
  root cause before proposing a fix

If a genuine `guix build` run, an actual `guix hash`, or access to one of the user's
private channels would be needed to be fully certain, say so explicitly rather than
presenting a guess as verified fact.

## Workflow

1. **Read the .scm file(s) the user shares** (or ask for them if a build error is
   pasted without the definition). Identify every package definition touched by the
   failing build graph — often the failure is in a dependency several levels down,
   not the top-level package named in the build error.

2. **Parse the error output carefully.** Guix build errors usually name the exact
   failing phase (`sanity-check`, `check`, `build`, `configure`...) and often the
   exact underlying tool error (Python `ContextualVersionConflict`, pytest failures,
   missing modules, CMake errors, etc.). Don't skip past this — the phase and the raw
   underlying error together usually point straight at the root cause.

3. **Fetch and inspect the real upstream artifact(s)** for every package that's a
   plausible suspect:
   - Python: `pip download <name>==<version> --no-deps --no-binary :all: -d <dir>`
     then inspect `pyproject.toml`/`setup.py`/`setup.cfg` for `[build-system]`,
     dynamic versioning (`setuptools_scm`, `hatch-vcs`, etc.), and `dependencies`/
     `requires-dist` constraints. `curl -s https://pypi.org/pypi/<name>/<version>/json`
     is a fast way to get `requires_dist`, `requires_python`, and sdist digests
     without a full download.
   - Rust: fetch the crate's `Cargo.toml` from crates.io or its GitHub repo, check
     `[dependencies]` version constraints and feature flags.
   - General: clone the exact tagged release from GitHub (`git clone --depth 1
     --branch vX.Y.Z <repo>`) when you need to see test fixtures, CI config
     (`.github/workflows/*.yml` is a goldmine for "what version does upstream's own
     CI actually test against"), or usage of a symbol/module that's erroring out.

4. **Reconcile against the .scm definition.** Common root causes seen in practice:
   - A PyPI/crates tarball loses VCS metadata, so `setuptools_scm`/`hatch-vcs`/similar
     falls back to a placeholder version (often `0.0.0`) unless the version is pinned
     explicitly (e.g. `SETUPTOOLS_SCM_PRETEND_VERSION`) or `native-inputs` is missing
     the versioning tool entirely.
   - A dependency package in the channel is pinned to a version that predates a
     module/symbol/behavior another package's tests or metadata require — check the
     dependent's actual `pyproject.toml`/`Cargo.toml` constraint, not just the version
     number that "sounds new enough."
   - Upstream's own CI doesn't pin a dependency at all (installs "latest") — in that
     case there's no single "correct compatible version," so recommend tracking
     current upstream unless the user wants strict reproducibility instead.

5. **Propose the fix as a complete, corrected package definition** — the whole
   `(define-public ...)` form(s) that changed, not a diff description in prose, so
   the user can drop it straight into their channel. Call out clearly:
   - What changed and why, tied to the concrete evidence gathered in step 3
   - Any new hash needed (see below) and how confident you are in it
   - Any remaining risk or thing you couldn't verify without real `guix build`
     access, and what command the user should run locally to confirm

6. **Flag local-branch drift.** If the user is actively discussing/editing a package,
   its current local definition may differ from what's in the published channel. If
   anything about the failure or the .scm the user shared doesn't match what you'd
   expect from the channel history, or if you're not sure the file the user pasted is
   their current local version, ask them to confirm rather than assuming the channel
   version is authoritative.

## Verifying hashes without `guix hash`

Guix content hashes in `.scm` files are sha256 digests encoded in "nix-base32"
(32-character alphabet `0123456789abcdfghijklmnpqrsvwxyz`, no `guix` binary needed to
compute). To propose a new hash for a bumped version:

1. Get the real sha256 of the exact artifact Guix will fetch — for `pypi-uri`, the
   sdist tarball via `curl -s https://pypi.org/pypi/<name>/<version>/json` (the
   `digests.sha256` field on the sdist entry in `urls`), or `sha256sum` on a
   downloaded file for git/other sources.
2. Convert hex → nix-base32 by re-implementing the standard algorithm (see reference
   implementation below) rather than trusting a remembered hash string.
3. **Always sanity-check the implementation** against a hash already present and
   known-good in the user's own .scm file for the same hash algorithm/length before
   trusting a newly computed one — reproduce that known hash from its real source
   first, confirm it matches, and only then trust the new one.
4. State plainly that this hasn't been confirmed by an actual `guix hash` run, and
   suggest the user double check with `guix hash -x <path>` or `guix download <url>`
   locally before committing it.

```python
def nix_base32(data: bytes) -> str:
    chars = '0123456789abcdfghijklmnpqrsvwxyz'
    hash_size = len(data)
    result = []
    for n in range((hash_size * 8 - 1) // 5, -1, -1):
        b = n * 5
        idx = 0
        for j in range(5):
            bit = b + j
            byte_idx = bit // 8
            if byte_idx < len(data):
                idx |= ((data[byte_idx] >> (bit % 8)) & 1) << j
        result.append(chars[idx])
    return ''.join(result)

# usage: nix_base32(bytes.fromhex(sha256_hex_digest))
```

## The user's channels

For context when a package can't be found or its origin is unclear, the user's
`channels.scm` includes (in addition to `%default-channels`):

- **diamond** (custom, the user's own channel — they do most of their development
  here, so check it first for anything project-specific, and ask the user for the
  definition if you can't reach it): `https://gricad-gitlab.univ-grenoble-alpes.fr/diamond/guix/guix-channel.git`, branch `master`
- **guix-science**: `https://codeberg.org/guix-science/guix-science.git`
- **guix-science-nonfree**: `https://codeberg.org/guix-science/guix-science-nonfree.git`

These are not reachable from this sandbox's network allowlist. If a package's
definition needs to be read from one of these channels and isn't already provided in
the conversation, ask the user to paste it rather than guessing its contents.

## Output format

Answer in the language the user used in that message. Lead with the diagnosis (what's
actually broken and why, backed by the evidence gathered), then give the complete
corrected package definition(s), then note any caveats/unverified assumptions and what
the user should run locally to confirm.

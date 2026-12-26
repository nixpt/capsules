# capsules

The index of Crush capsules. It points at programs; it does not host them.

Each file in `packages/` describes one capsule that lives in its own public GitHub
repo: its name, repo, license, category, and one `[[versions]]` entry per release
(git tag, full commit SHA, minimum crush version, the capabilities it needs, yanked or not).

The registry code lives in [capsules-hub](https://github.com/nixpt/capsules-hub), which
validates these files and builds `index.json` plus the static site for capsules.crushlang.org.

```
packages/<name>.toml   one file per capsule, filename = package name
history/<name>/        computing-history capsules kept here (see below)
```

## history/

One exception to "it does not host them": `history/` holds small capsules about the history of
computing (Babbage's Difference Engine, his Analytical Engine running Ada Lovelace's Note G, and ENIAC for Jean Jennings Bartik), each with its own `capsule.toml`, tests and
`run-tests.sh`, checked by the `history` workflow. They have no `packages/` entry yet: the
validator reads a capsule from the root of its repo.

## Entry format

```toml
name = "facet"                      # ^[a-z][a-z0-9_-]{2,47}$, matches the filename, not a reserved name
repo = "https://github.com/OWNER/REPO"   # canonical, no .git
description = "one line"
license = "MIT OR Apache-2.0"       # SPDX
category = "cli"                    # parsing crypto utilities testing cli data web templates graphics system ai
submitted_by = "github-login"

[[versions]]
version = "0.3.0"                   # semver
tag = "v0.3.0"                      # a tag that exists in the repo
rev = "<40-char lowercase commit SHA the tag points at>"
min_crush = "0.9.0"
capabilities = ["io.print"]         # everything the capsule (and its deps) touch, ambient io.print/sys.args/sys.exit included; io.read/io.read_line are NOT ambient (see CONTRIBUTING.md); [] = zero-capability
yanked = false                      # set true (+ yank_reason) to withdraw a version; never delete one
```

See [CONTRIBUTING.md](CONTRIBUTING.md) to add or update a capsule.

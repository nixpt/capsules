# Adding or updating a capsule

1. Your capsule lives in its own public GitHub repo, with a `capsule.toml` and a tag per release.
2. Open a PR that adds `packages/<name>.toml` (new capsule) or appends a `[[versions]]` entry (new release).
3. `rev` is the full commit SHA the tag points at. Entries are append-only: to withdraw a release set
   `yanked = true` and a `yank_reason`; do not edit or remove a published version.
4. `capabilities` must match what the capsule actually uses. Validation compares the declared list against
   the capabilities the code needs and rejects both undeclared and unused ones.

## Review gate

- Zero-capability capsules (`capabilities = []`, and none of their dependencies need any) are eligible for
  auto-merge once validation passes.
- Anything that asks for a capability (fs, net, process, crypto, ...) is reviewed by a maintainer.

## Checking locally

Run the validator from capsules-hub against your file before opening the PR.

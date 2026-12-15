# Adding or updating a capsule

1. Your capsule lives in its own public GitHub repo, with a `capsule.toml` and a tag per release.
2. Open a PR that adds `packages/<name>.toml` (new capsule) or appends a `[[versions]]` entry (new release).
3. `rev` is the full commit SHA the tag points at. Entries are append-only: to withdraw a release set
   `yanked = true` and a `yank_reason`; do not edit or remove a published version.
4. `capabilities` must match what the capsule actually uses. Validation compares the declared list against
   the capabilities the code needs and rejects both undeclared and unused ones.
5. List **every** capability the capsule and its dependencies touch, including the ambient ones. Some
   runtimes grant ambient caps without a flag, but the entry still declares them, so users see the full
   picture. Only these three are ambient:
   - `io.print`
   - `sys.args`
   - `sys.exit`

   **`io.read` and `io.read_line` are not ambient.** They read the host process's stdin, and an embedding
   host must be able to withhold them. Declare them wherever they are used; a reviewer treats them like any
   other host capability.

## Review gate

- Zero-capability capsules (`capabilities = []`, and none of their dependencies need any) are eligible for
  auto-merge once validation passes.
- Anything that asks for a capability (fs, net, process, crypto, ...) is reviewed by a maintainer.

## Checking locally

Run the validator from capsules-hub against your file before opening the PR.

# Local testing and releases

- Use a symlink from `_forever_/Interface/AddOns/RepFarmer` to this checkout's `RepFarmer/` directory, matching wow-chat and wow-sniper. Run `./scripts/link-addon.sh` to set it up. Keep the link in place for subsequent edits.
- Do not create zip files locally. GitHub Actions builds installable zip files for public releases when an annotated `v*` tag on `main` is pushed by the repository owner.

## Validation

- Run `node --test scripts/*.test.mjs`, `node scripts/check-version.mjs`, `find RepFarmer tests -name '*.lua' -exec luac -p {} +`, and `lua tests/run.lua`. Set `TAG=vVERSION` when checking a release tag. Test the release helper only in disposable Git repositories.
- Optional pre-commit hook: with the user's permission, enable it using `git config --local core.hooksPath .githooks`. Do not change local Git config without permission.

## Changelog and versioning

- Every commit, including docs, tests, tooling, and releases, must update `CHANGELOG.md`. Add a concise bullet under `[Unreleased]` and stage the changelog with the changes. Preserve published history.
- `VERSION` is the source of truth. Bump `MAJOR.MINOR.PATCH`: patch for fixes, minor for backward-compatible features, major for breaking changes; reset lower components. Pre-releases append `bN` (e.g. `0.1.1b0`) and increase monotonically. Never reuse, overwrite, move, or delete published versions, tags, or assets.
- Leave `VERSION`, `RepFarmer/RepFarmer.toc`, and the version line in `README.md` unchanged in PRs. Only the repository owner cuts releases after contributions are merged.
- The release helper is `node scripts/release.mjs <prod|dev> [patch|minor|major]`, defaulting to `patch`. It requires a clean `main` tree and index, reachable `origin`, matching metadata, release-note bullets under `[Unreleased]`, and an unused version/tag. It syncs version metadata, rolls `[Unreleased]` notes into a dated version section, and creates commit `[release] VERSION` and annotated tag `vVERSION` locally without pushing.
- Publish releases with `git push --atomic origin main vVERSION` only with explicit authorization from the repository owner; never force-push a release tag.

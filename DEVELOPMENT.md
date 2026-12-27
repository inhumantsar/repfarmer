# Development

RepFarmer targets WoW Forever interface `16001` and Lua 5.1.

## Local testing

Run `./scripts/link-addon.sh` from the repository root. It links the checkout's `RepFarmer/` directory into the local Steam WoW Forever installation alongside StackChat and Sniper. For another installation, pass the full path to its `_forever_/Interface/AddOns` directory as the first argument. The script leaves existing files and unrelated links intact.

Restart WoW after creating the link and enable RepFarmer. Use `/reload` after Lua edits. Install Auctionator for prices and shopping; inventory and quest tracking work without it.

Do not create local zip files. GitHub Actions validates and packages public releases automatically when an annotated `v*` tag on `main` is pushed by the repository owner.

## Running tests

Run from the repository root with Lua 5.1 and Node.js 22+, or enter the development shell with `nix develop`:

```sh
luac -p RepFarmer/*.lua tests/*.lua
lua tests/run.lua
node --test scripts/*.test.mjs
node scripts/check-version.mjs
```

The Lua tests load the TOC in a mock client. In game, verify the window with and without the Auction House, compare a known recipe after opening a profession, and check that collecting mail and turning in a quest update the route.

## Changelog and releases

- Add a bullet under `## [Unreleased]` in `CHANGELOG.md` with every commit. Optional pre-commit check: `git config --local core.hooksPath .githooks`.
- Cut a local release commit and annotated tag from a clean `main` branch with:

```sh
node scripts/release.mjs <prod|dev> [patch|minor|major]
```

- Review the commit and tag, then publish atomically:

```sh
git push --atomic origin main v<version>
```

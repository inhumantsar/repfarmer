# Development

RepFarmer targets WoW Forever interface `16001` and Lua 5.1.

## Local testing

Run `./scripts/link-addon.sh` from the repository root. It links the checkout's `RepFarmer/` directory into the local Steam WoW Forever installation alongside StackChat and Sniper. For another installation, pass the full path to its `_forever_/Interface/AddOns` directory as the first argument. The script leaves existing files and unrelated links intact.

Restart WoW after creating the link and enable RepFarmer. Use `/reload` after Lua edits. Install Auctionator for prices and shopping; inventory and quest tracking work without it.

Do not create local zip files. GitHub Actions will package public releases when release automation is added.

## Running tests

Run from the repository root with Lua 5.1, or enter the development shell with `nix develop`:

```sh
luac -p RepFarmer/*.lua tests/*.lua
lua tests/run.lua
```

The tests load the TOC in a mock client. In game, verify the window with and without the Auction House, compare a known recipe after opening a profession, and check that collecting mail and turning in a quest update the route.

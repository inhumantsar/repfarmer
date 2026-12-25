# Local testing and releases

- Use a symlink from `_forever_/Interface/AddOns/RepFarmer` to this checkout's `RepFarmer/` directory, matching wow-chat and wow-sniper. Run `./scripts/link-addon.sh` to set it up. Keep the link in place for subsequent edits.
- Do not create zip files locally. GitHub Actions will build installable zip files for public releases. Leave release automation out of scope until requested.

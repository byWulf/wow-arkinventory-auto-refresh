# AGENTS.md

## Language

All documentation in this repository (README, AGENTS.md, code comments, commit messages) is written in **English**.

## Project

WoW addon `ArkInventoryAutoRefresh` ("ArkInventory Auto Refresh"): shortly after the bags change, it does what a left click on ArkInventory's Refresh button does, for every open ArkInventory window, but never while the mouse is over that window.

Background: ArkInventory draws a window right after a bag update. Items whose data is not ready yet (item info, tooltip, rule data from other addons like TSM or Pawn) can end up in the default category: a rule result of `nil` ("not ready") is not cached, the item falls back to its default category, and nothing redraws the window later once ArkInventory's own retries (config option "retry", default 5) are used up. A left click on Refresh (`retryCount = 0` and `ArkInventory.Frame_Main_Generate(loc_id, ArkInventory.Const.Window.Draw.Recalculate)`) fixes it; it does not clear the category cache (only the right-click menu's "Reload" calls `ArkInventory.ItemCacheClear()`).

- `ArkInventoryAutoRefresh.toc`: addon manifest, interface `16001` (WoW Forever only, Classic Era is not supported), requires `ArkInventory`, no SavedVariables
- `ArkInventoryAutoRefresh.lua`:
  - **Trigger:** `BAG_UPDATE_DELAYED` (bags and bank bags) and `PLAYERBANKSLOTS_CHANGED` (main bank slots) schedule refreshes for every mapped, viewable location in `ArkInventory.Global.Location` at `DELAYS` (0.1, 1 and 2 seconds). A new change restarts the schedule.
  - **Refresh:** in `OnUpdate`, once the first due time has passed and the window may be redrawn, all refreshes due by now are dropped and one left-click refresh runs (see above).
  - **Blocked while:** combat (`InCombatLockdown`), an item on the cursor (`GetCursorInfo`), ArkInventory edit mode (`ArkInventory.Global.Mode.Edit`), the window (`_G[ArkInventory.Const.Frame.Main.Name .. loc_id]`) is hidden or under the mouse (`IsMouseOver`), or its draw thread (`ArkInventory.Global.Thread.Format.Window`, `ArkInventory.ThreadRunning`) is running. Hidden windows keep their pending refresh until they are shown.
- `README.md`: user documentation

## Installed copies

The addon is installed as a plain copy (not a clone) in:

- `C:\Program Files (x86)\World of Warcraft\_forever_\Interface\AddOns\ArkInventoryAutoRefresh`

After changing the `.toc` or `.lua`, copy them there. The folder name must stay `ArkInventoryAutoRefresh`.

## Testing

There is no automated test setup. Changes are verified in game with `/reload`: loot or sell items with the bag window open, keep the mouse off the window and check that it redraws; with the mouse over the window it must not change until the mouse leaves.

## Releasing

Published on CurseForge as project `1869512` (https://www.curseforge.com/wow/addons/arkinventory-auto-refresh) and as GitHub releases. Releases are built by `.github/workflows/release.yml` with the BigWigs packager (`.pkgmeta` sets the folder name, leaves out `AGENTS.md`/`CLAUDE.md` and declares ArkInventory, CurseForge slug `ark-inventory`, as required dependency):

1. Commit and push the changes to `main`.
2. Tag and push: `git tag -a vX.Y.Z -m "X.Y.Z"` and `git push origin vX.Y.Z` (semantic versioning).
3. The workflow packages the addon, replaces `@project-version@` in the TOC with the tag, uploads the zip to CurseForge (project ID from `X-Curse-Project-ID` in the TOC, game version from the interface, WoW Forever) and creates the GitHub release. The changelog is generated from the commit messages since the previous tag.

The CurseForge upload needs the repository secret `CF_API_TOKEN` (a CurseForge author API token). "Run workflow" on the Actions tab builds the package as an artifact without uploading. Never edit `## Version` in the TOC by hand; installed dev copies show `@project-version@`.

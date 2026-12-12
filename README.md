# ArkInventory Auto Refresh

Stop clicking [ArkInventory](https://www.curseforge.com/wow/addons/ark-inventory)'s Refresh button.

Sometimes a new item lands in the wrong category of the ArkInventory window, because the game had not loaded the item's data yet when the window was drawn. This happens most with categories built from rules that read other addons' data, e.g. prices from TradeSkillMaster or upgrades from Pawn. A left click on ArkInventory's Refresh button sorts it correctly.

This addon does that left click for you: shortly after your bags change (looting, buying, selling, mail, crafting, moving items) it refreshes the open ArkInventory windows, 0.1, 1 and 2 seconds after the change, so items whose data takes a moment to load are sorted too.

It never rearranges a window under your mouse. A refresh waits while:

- the mouse is over that window,
- an item is on the cursor,
- ArkInventory's edit mode is on,
- you are in combat,
- or ArkInventory is drawing that window anyway.

As soon as none of that applies, the waiting refreshes are done as one. Closed windows are refreshed when you open them.

## Supported game versions

| Version | Interface |
|---|---|
| WoW Forever | 16001 |

Classic Era and other versions are not supported.

## Requirements

- ArkInventory

## Installation

Install it from [CurseForge](https://www.curseforge.com/wow/addons/arkinventory-auto-refresh), e.g. with the CurseForge app.

For a manual installation, note that the folder in your AddOns directory **must** be named `ArkInventoryAutoRefresh`, otherwise WoW will not load the addon:

```bash
cd "C:/Program Files (x86)/World of Warcraft/_forever_/Interface/AddOns"
git clone https://github.com/byWulf/wow-arkinventory-auto-refresh.git ArkInventoryAutoRefresh
```

Alternatively, download the ZIP from the [releases](https://github.com/byWulf/wow-arkinventory-auto-refresh/releases) and extract it into `Interface/AddOns`.

Then `/reload` in game.

## Usage

Nothing to do. There are no settings and no slash commands; the addon works as soon as it is loaded.

## License

MIT, see [LICENSE](LICENSE).

# Xbox glyphs for NHL 27 on Faceoff

Replaces the PlayStation button prompts and DualSense pictures in NHL 27 (PPSA34063, game version **01.003.001**) running on the Faceoff emulator with Xbox ones: A/B/X/Y, LB/RB, LT/RT, LS/RS, View and Menu.

- button textures (menus, control screens)
- vector button icons (tooltips at the bottom of menus)
- the symbol fonts used for in-game hints, pop-ups and coach feedback
- the on-ice pass-target / trainer-hint icons shown over players
- controller diagrams, callout lines and controller icons

![Button glyphs](preview.png)
![Controller diagrams](preview_controllers.png)

## Install

1. Download **[xbox-glyphs-nhl27-faceoff-v1.0.zip](xbox-glyphs-nhl27-faceoff-v1.0.zip)** and unzip it.
2. Put the `xbox-glyphs` folder into your Faceoff folder under `mods` (create `mods` if needed): `Faceoff\mods\xbox-glyphs\`
3. Close the game and double-click **Install.cmd**.

If the folder is somewhere else, the installer asks for the game folder (the one containing `eboot.bin`).

## Uninstall

Close the game and double-click **Uninstall.cmd**. The original bytes are restored exactly.

## How it works

The installer ([xbox_glyphs.ps1](xbox_glyphs.ps1), plain PowerShell, nothing else needed) overwrites 191 blocks in 7 game archive files in place; no file changes size. It checks every block against known hashes first and changes nothing if the game is a different version. The original bytes are saved to `backup_original.bin` on install. Uninstall before updating the game.

# Xbox glyphs for NHL 24 on the NHL24 PC port

The same Xbox artwork for NHL 24 (PS4, US copy **CUSA37933**, base game **v01.00**) running on the [NHL24 PC port](https://github.com/HajDEO/nhl24pc).

- button textures, on-ice indicator icons, controller pictures and callout lines (128 textures)
- the TradeGothic symbol font used for button symbols inside text (start screen, tooltips)

Status: the textures have run in the game. The font change and the Start-icon fix in v1.0 are installed and read back correctly but were not yet confirmed on screen. The EU copy (CUSA37934) and the 1.60 update are not supported; the installer refuses them.

![NHL 24 button glyphs, before and after](nhl24/preview_buttons.png)

## Install (NHL 24)

1. Download **[xbox-glyphs-nhl24-pc-v1.0.zip](nhl24/xbox-glyphs-nhl24-pc-v1.0.zip)** and unzip it.
2. Put the `xbox-glyphs` folder into the port's folder under `mods` (create `mods` if needed), next to `launcher.exe` and `game`: `NHL24-PC\mods\xbox-glyphs\`
3. Close the game and the launcher and double-click **Install.cmd**. **Uninstall.cmd** restores the game exactly; **Status.cmd** shows the current state.

## How it works (NHL 24)

NHL 24 stores these files compressed and most Xbox icons do not fit in the space of the icon they replace. The installer ([nhl24/xbox_glyphs.ps1](nhl24/xbox_glyphs.ps1)) adds the new data to the end of five archive files (about 370 KB) and changes 258 eight-byte entries in two index files (`contentlaunchsb.toc`, `ui.toc`) to point at it. Every entry is checked against known hashes first. The original entries are saved to `backup_original.bin`; uninstall writes them back and cuts the archives to their original length.

## Credits

Controller artwork is based on "Xbox Series Button Icons and Controls" by Zacksly (zacksly.itch.io), licensed [CC BY 3.0](https://creativecommons.org/licenses/by/3.0/), modified (rescaled, redrawn as line art and small icons, recoloured, trigger tabs and callout lines added). The Xbox vector icons and font glyphs are the ones already present in the game's own data.

Not affiliated with EA, Microsoft, Sony, the Faceoff project or the NHL24 PC project.

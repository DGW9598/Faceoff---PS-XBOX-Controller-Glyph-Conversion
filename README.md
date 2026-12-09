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

## Credits

Controller artwork is based on "Xbox Series Button Icons and Controls" by Zacksly (zacksly.itch.io), licensed [CC BY 3.0](https://creativecommons.org/licenses/by/3.0/), modified (rescaled, redrawn as line art and small icons, recoloured, trigger tabs and callout lines added). The Xbox vector icons and font glyphs are the ones already present in the game's own data.

Not affiliated with EA, Microsoft, Sony or the Faceoff project.

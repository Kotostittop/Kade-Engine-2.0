# Friday Night Funkin': Kade Engine UPDATE (v2.0)

![Supported platforms](https://shields.io) ![GitHub repo size](https://shields.io) ![GitHub](https://shields.io)

> ⚠️ **Early Development Build:** This engine is still actively in development. Bugs, crashes, and rough edges may occur — please keep that in mind and report issues if you find any!

## About Kade Engine UPDATE
**Kade Engine UPDATE** is a revival and upgrade of the classic lightweight **Kade Engine 1.4.2**, focused on low-end PC optimization and making modding accessible without constant source code recompilation.

- **GitHub Repository:** [Kotostittop/Kade-Engine-2.0](https://github.com)
- **Original Base:** [Kade Engine 1.4.2 by KadeDev](https://github.com/KadeDev/Kade-Engine)

---

## ✨ What's New in Kade Engine UPDATE
- **Working `mods/` Folder Support:** Load custom sprites, `.ogg` songs, fonts, and data files directly from `mods/` without recompiling.
- **Custom Characters & Health Icons via JSON:** Add new characters using `.json` configs in `mods/characters/` and standalone icons (`icon-name.png`) in `mods/images/icons/`.
- **Master Editor Menu (`[7]` in Main Menu):** Quick access to both the **Chart Editor** and the upgraded **Character Editor** (with idle ghost preview, health icon preview, and one-click offset saving).
- **Upgraded Chart Editor:** Added `Mute Vocals`, `Mirror Notes`, `Copy / Paste Section` clipboard buttons, and fixed UI alignment.
- **Enhanced Lua Modcharts (`mods/scripts/`):** Global & per-song Lua support with custom functions (`setWindowPos`, `getWindowX/Y`, `shakeCamera`, `shakeHUD`, `setHealth`, `addHealth`, `playSound`).
- **Performance & HUD Upgrades:**
  - **Potato Mode** in Options for weak/low-end PCs.
  - **FPS Cap unlocked up to 500 FPS** (hold `SHIFT` to adjust by 50).
  - Upgraded **FPS & RAM Counter** (displays current and peak memory usage).
  - Instant, responsive **NPS + Max NPS** display and centered score bar.
  - Fixed Alt+Tab stuck keys bug.
- **Dynamic Freeplay Backgrounds & Audio Preview:** Week-specific Freeplay backgrounds (Christmas & Pixel), custom song backgrounds (`mods/images/freeplayBG/`), mouse cursor, and a **"With Vocals"** preview toggle.
- **Beginner Tutorials (`tutors/`):** Includes ready-to-use templates and modding guides inside the build folder.

---

## 🛠️ Building from Source
Because this engine is built on top of the lightweight **Kade Engine 1.4.2** codebase, it uses older libraries:
- **Required Haxe Version:** `Haxe 4.1.5`
- **Build Command:** `lime test windows` (use `-DHXCPP_COMPILE_THREADS=1` on low-RAM systems)

---

## Credits
### Kade Engine UPDATE
- **[Kotostittop](https://github.com/Kotostittop/Kade-Engine-2.0)** - Creator, programmer & UI updates

### Original Kade Engine (1.4.2)
- **[KadeDeveloper](https://twitter.com/KadeDeveloper)** - Original Kade Engine maintainer and lead programmer
- **[The contributors](https://github.com/KadeDev/Kade-Engine/graphs/contributors)**

### Friday Night Funkin'
- **[ninjamuffin99](https://twitter.com/ninja_muffin99)** - Programming
- **[PhantomArcade3K](https://twitter.com/phantomarcade3k)** and **[Evilsk8r](https://twitter.com/evilsk8r)** - Art
- **[Kawai Sprite](https://twitter.com/kawaisprite)** - Music

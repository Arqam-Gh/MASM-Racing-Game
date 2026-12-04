# Racing Car — x86 Assembly (MASM) Arcade Racer

A terminal-based arcade racing game written entirely in **x86 Assembly (MASM)** using the **Irvine32** library.

## What is this?

Racing Car is a top-down arcade racer that runs in the Windows console. You race against 4 AI opponents across 2 tracks, grab coins and power-ups, dodge hazards, and try to finish first. It is built for anyone who wants to see a full game, with menus, HUD, sound, and save file, done in pure x86 assembly.

## Screenshots

| Start Menu | How To Play |
|---|---|
| ![Start Menu](docs/screenshots/01-start-menu.png) | ![Instructions](docs/screenshots/02-instructions.png) |

| Driver Registration | Gameplay — Level 1 (Grass) |
|---|---|
| ![Driver Registration](docs/screenshots/03-driver-registration.png) | ![Gameplay Level 1](docs/screenshots/04-gameplay-level1.png) |

| Result — Level 1 | Gameplay — Level 2 (Desert) |
|---|---|
| ![Result Level 1](docs/screenshots/05-result-level1.png) | ![Gameplay Level 2](docs/screenshots/06-gameplay-level2.png) |

| Result — Level 2 |
|---|
| ![Result Level 2](docs/screenshots/07-result-level2.png) |

## Run it

```
git clone https://github.com/Arqam-Gh/racing-car-game.git
cd racing-car-game
```

Then open the project in Visual Studio and build it. You should see the Start Menu screen shown above when it runs. Full steps are in [Build Instructions](#build-instructions) below.

## Features

- **2 levels**: Grass track and Desert track. Desert is narrower and has more hazards.
- **5 cars on track**: 1 player and 4 AI opponents. Each has its own color, speed, and direction.
- **3 laps per race**. Final rank (1st to 5th) gives a bonus score.
- **Pickups**: Coins (+10), Speed Boosts, Shields (block one hit).
- **Hazards**: Obstacles, Oil spills, car hits, boundary hits. Each has its own penalty.
- **Live HUD**: shows level, lap count, score, and shield status.
- **Telemetry side panel**: shows live rank, speed, and shield/boost/slow status.
- **Sound effects**: play through Win32 `Beep` for coins, boosts, crashes, laps, and race finish.
- **Persistent high score**: saved to and loaded from `highscore.txt`.
- **3 difficulty levels**: Easy, Normal, Hard. Each changes game speed and opponent behavior.
- **Full menu flow**: Start Menu, Instructions, Driver Registration, Countdown, Race, Pause, Result, then Next Level or Race Again.

## Controls

| Key | Action |
|---|---|
| `A` / `D` | Steer left / right |
| `W` / `S` or `Up` / `Down` | Speed up / slow down (speed 1 to 4) |
| `P` | Pause / resume race |
| `X` | Quit race, return to Start screen |
| `1`–`4` or `W`/`S`/Arrows + `Enter` | Menu navigation |

## Scoring

| Event | Points |
|---|---|
| Coin collected | +10 |
| Lap completed | +50 |
| Finish 1st / 2nd / 3rd / 4th | +200 / +150 / +100 / +50 |
| Hit obstacle | -10 |
| Hit another car | -15 |
| Hit boundary wall | -5 (plus 2s slowdown) |

## Configuration

There are no external config files or environment variables. Game behavior is set by constants near the top of `src/Source.asm`, under `.data`. The main ones you can change before building:

| Setting | Default | What it changes |
|---|---|---|
| `difficulty` | `2` (NORMAL) | `1` = EASY, `2` = NORMAL, `3` = HARD. Sets frame delay, opponent speed, and lane-change frequency. |
| `totalLaps` | `3` | Number of laps per race. |
| `frameDelay` | `150` | Milliseconds between game frames. Lower is faster. Overwritten by `difficulty` at runtime. |
| `levelCoins`, `levelObs`, `levelOil` | varies per level | Number of coins, obstacles, and oil spills placed on a level. |
| `highScoreFile` | `"highscore.txt"` | File name the game reads/writes for the saved high score. |

## Examples

**Starting a race:** From the Start Menu, press `1` or select `START RACE`, enter a driver name (or leave blank for `PLAYER`), watch the 3-2-1-GO countdown, then steer with `A`/`D` and control speed with `W`/`S`.

**Picking a difficulty:** From the Start Menu, press `4` repeatedly (or select it and press Enter) to cycle EASY → NORMAL → HARD before starting the race. Harder difficulty means faster opponents and more frequent lane changes.

**Finishing a race:** Cross the finish line after lap 3 to see the Result screen with your placing, score breakdown, and the final standings of all 5 racers, as shown in the screenshots above.

## Roadmap

- [ ] Add a proper open-source license
- [ ] Add more levels/tracks beyond Grass and Desert
- [ ] Add a settings screen to adjust laps/difficulty without rebuilding
- [ ] Add controller/joystick support

Not planned: multiplayer, 3D graphics, or porting off Windows/Irvine32.

## Project Structure

```
racing-car-game/
├── src/
│   └── Source.asm        # Full game source (MASM, Irvine32)
├── saves/
│   └── highscore.txt     # Sample high score save file
├── docs/
│   └── screenshots/      # Game screenshots
└── README.md
```

> **Note on structure**: This project is a single `.asm` file by design — the grouping below reflects the internal organization inside `Source.asm` (separated by comment banners), not separate files. It is kept as one file, matching how it was originally built, rather than artificially split.

### Internal code organization (inside `Source.asm`)

1. **Drawing primitives** — `drawFilledRect`, `drawText`, `drawNumber`, `drawHLine`, `drawVLine`, `drawBox`
2. **Car & digit rendering** — `drawCar`, `eraseCar`, `drawBigDigit` (countdown numbers)
3. **Scenery & track** — `drawTrack`, `drawScenery`, `drawTree`, `drawCactus`, `drawPyramid`, `drawOasis`, etc.
4. **Pickups & hazards rendering** — `drawCoin`, `drawObstacle`, `drawBooster`, `drawShield`, `drawOil`
5. **HUD & telemetry** — `drawHUD`, `updateHUD`, `drawSidePanel`, `updateSidePanel`, `getPlayerRank`
6. **Level setup & object placement** — `setupLevel`, `placeCoins`, `placeObstacles`, `placeBoosters`, `placeShields`, `placeOil`, grid-based collision map (`resetGrid`, `markArea`, `areaHas`)
7. **Player & opponent movement** — `movePlayer`, `moveOpponents`, `moveCar`, `findBlockingCar`, `respawnCar`
8. **Pickup/collision logic** — `collectCoins`, `collectBoosters`, `collectShields`, `collectOil`, `smashObstacle`, `recordPenalty`
9. **Race state & scoring** — `crossFinish`, `rankRemaining`, `resetRaceState`, `clearScores`, `changeScore`
10. **High score persistence** — `loadHighScore`, `saveHighScore`, `updateHighScore` (reads/writes `highscore.txt`)
11. **Screens & flow** — `showStart`, `showInstructions`, `getName`, `runCountdown`, `pauseRace`, `showResult`, `runRace`, `runGame`, `main`

## Build Instructions

This project uses **32-bit MASM** with the **Irvine32 library**, built in **Visual Studio**.

### Prerequisites
- Visual Studio 2019 or 2022, with the Desktop development with C++ workload. This includes MASM (`ml.exe`).
- [Irvine32 library](https://asmirvine.com/), installed and linked (`Irvine32.inc`, `Irvine32.lib`, `kernel32.lib`).

### Steps
1. Create a new empty Visual Studio project. Target **x86 (Win32)** and enable **Microsoft Macro Assembler (MASM)** under Build Dependencies.
2. Add `src/Source.asm` to the project.
3. Set up Irvine32's include and lib paths in the project, the same way you would for any Irvine32 project.
4. Build in **Debug | x86** or **Release | x86**.
5. Run the generated `.exe`. On first run, it creates `highscore.txt` next to the executable. A sample copy is under `saves/` for reference.

## Troubleshooting

| Problem | Fix |
|---|---|
| `Cannot open include file: 'Irvine32.inc'` | Irvine32 is not installed or its include path is not set in the project. Install Irvine32 and point Visual Studio's include/lib directories to it. |
| Build fails with linker errors on `Beep` or Irvine procs | Check that `kernel32.lib` and `Irvine32.lib` are both added under Linker → Input in project properties. |
| Game runs but the screen looks garbled or wrong size | Run the compiled `.exe` from a standard Windows Console (cmd.exe), not an IDE output window. Resize the console to a wide enough window before starting. |
| High score does not save | Make sure the folder with the `.exe` is writable. `highscore.txt` is created next to the executable on first run. |

## Contributing

This started as a solo project, but improvements are welcome.

1. Fork the repo and create a branch for your change.
2. Keep the single-file structure (`src/Source.asm`) and follow the existing comment-banner style when adding new procedures.
3. Test that the project still builds in Visual Studio with MASM before opening a pull request.
4. Open a pull request describing what changed and why.

## License

No license has been set yet. All rights reserved by the author until a license is added.

## Credits

- Game logic, drawing procedures, and gameplay mechanics: written by Arqam Ghayour
- Scenery layout/composition assistance (combining individual drawing functions into full scenes): AI-assisted, as noted in the source comments

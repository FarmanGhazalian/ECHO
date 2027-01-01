# ECHO

**Third-person sci-fi action adventure** · Godot 4.8 · GDScript · Windows x64

> “Restore power. Then ask the door when you last came through.”

ECHO-9 has gone silent. Your team has been sent to find out why. You have no memory of ever setting foot inside the facility, but the security system remembers you.

Explore eight chapters, piece together Dr. Elena Varga’s research and decide what to do with the people the facility was built to save. Three endings await. For a fight without the investigation, jump straight into **Survival Mode**.

[Run from source](#run-from-source) · [Windows build](#play-on-windows) · [Controls](#controls) · [Campaign](#campaign) · [Survival](#survival-mode) · [Tests](#run-checks)

| The Facility | Survival Mode |
| --- | --- |
| [![A security drone guards the lab entrance in Chapter 02](docs/screenshots/facility.png)](docs/screenshots/facility.png) | [![The responder faces the Choir in the arena](docs/screenshots/choir.png)](docs/screenshots/choir.png) |

### Inside the game

- **Third-person aiming.** The [weapon code](scripts/combat/k9.gd) traces a ray from the camera to find the target, then checks the path from the gun. A wall can block a shot even when the player can see over it.
- **Procedural animation.** The [character controller](scripts/player/armor.gd) uses distance travelled to time footfalls. Both hands follow a shared [weapon pose](scripts/player/weapon_pose.gd) as the character aims, fires and reloads.
- **Survival encounters.** The [wave director](scripts/survival/waves.gd) limits simultaneous enemies and chooses spawn points away from the player. [Automated checks](tests/survival.gd) exercise boss rotation, respawning and campaign save isolation.

## Play on Windows

**Cloned the repository?** Open `project.godot` in Godot 4.8 stable and press **F5**. To create the standalone ZIP, follow [Build for Windows](#build-for-windows). Generated builds are excluded from Git.

**Already have the Windows ZIP?**

1. Extract **ECHO-Windows.zip** to a folder of your choice.
2. Open **ECHO.exe**. The Windows x64 build includes the game and engine.
3. Choose **New Game** to start *Arrival*, **Continue** to resume your checkpoint, or **Survival Mode** to start with all three weapons.

### Your first shot

In *Arrival*, walk forward to the **K9 pistol** on the right. Get close enough to see the pickup prompt and press **E**. Hold the **right mouse button** to aim, then click the **left mouse button** while still holding aim. Try the orange target on the right before entering the next room.

Press **F** to reload. **R retries the checkpoint**, so use it only when you want to start that section again.

## Controls

| Action | Keyboard or mouse |
| --- | --- |
| Move | W, A, S, D |
| Sprint | Hold Shift while moving |
| Look around | Move the mouse |
| Aim | Hold right mouse button |
| Fire | Left mouse button while aiming |
| Reload | F |
| Select K9 pistol, AR-6 rifle or S-12 shotgun | 1, 2 or 3 |
| Pick up gear, read a terminal or use a console | E |
| Open or close the evidence journal | J |
| Browse records | Left and right arrows |
| Pause or close the current panel | Esc |
| Retry a checkpoint or restart a Survival run | R |
| Toggle fullscreen | F11 |

The **K9** fires once per click. With the **AR-6**, hold both mouse buttons for automatic fire. The **S-12** is most effective up close. In the campaign, collect a weapon before switching to it. Switching to another weapon interrupts a reload.

## Campaign

Follow the objective in the upper left. The blue bar shows your health. Check the radar for your heading and open the journal to review evidence while combat pauses. At the end of each chapter, select the next chapter on the results screen.

| Chapter | Mission |
| --- | --- |
| 01 · Arrival | Restore power and get past the security patrol. |
| 02 · The Facility | Find a missing power cell and bring the lab relays online. |
| 03 · Containment | Stabilise the ward and find a safe route through the vents. |
| 04 · The Signal | Align the rooftop dish and answer an unexplained transmission. |
| 05 · The Lower Sector | Enter the vault and track a voice beneath the facility. |
| 06 · Lost Memories | Reconstruct a timeline from conflicting memories. |
| 07 · The Core | Restore the switching grid and synchronise the reactor. |
| 08 · ECHO | Reach the central interface and make your decision. |

<details>
<summary><strong>Field notes</strong> · Puzzle hints and combat spoilers</summary>

**Arrival.** Look for Varga’s portrait to the left of the first doorway. When the patrol’s beam locks, sidestep or take cover behind the partition. You can evade the patrol. Use the blue power console on the left, open the security door and walk through it.

**The Facility.** Search the left bay for the cell. Install it at the bulkhead, then check the lab wall for the relay order. Pulse the numbered stations with **E**. Use the reader before entering the lift.

**Containment.** Collect the long guns at the entrance. Match the valves to the pressure chart and seal the hatch. Cross while the coolant strip is blue. Check the occupancy board on the right to identify the empty bed.

**The Signal.** Rotate the west dish, connect the east transmitter and cross the bridge. Enter a short pulse with **Left** and a long pulse with **Right**. Esc keeps a correct partial reply. A wrong pulse resets it.

**The Lower Sector.** Aim at the Choir’s red heart for double damage. Sidestep marked lanes and sprint out of circles. The left station refills your weapons. After the fight, use the left terminal and then the central reader.

**Lost Memories.** Read the flight log before inspecting the projections. Use **E** to view and bind memories from earliest to latest. At the verification console, compare them with the arrow keys and reject the one that contradicts the log.

**The Core.** Each grid switch flips its own cell and its horizontal and vertical neighbours. Light all nine cells. At the next console, turning a needle also advances the one to its right. Use the arrows to select, **E** to activate and **F** to reset the current puzzle.

**ECHO.** Read the letter near the right rack. Shoot Aegis’s exposed core and reload while the shield is up. Move diagonally through crossing beams. The west ammo station recharges in eight seconds.

</details>

<details>
<summary><strong>Endings</strong> · How to see all three without repeating the final fight</summary>

After the fight, use the left terminal and the central interface. Choose **Destroy ECHO**, **Shut Down ECHO** or **Merge with ECHO** to preview the consequences. Press **Esc** to back out or select **Confirm** to save your choice.

**Continue** opens the saved epilogue. **Revisit decision** takes you back to the interface. **Replay Chapter 08** restarts the encounter. Both preserve discovered endings in this campaign.

</details>

## Survival Mode

Survival is available from the first launch. You start with all three weapons. Follow radar contacts and keep moving when an enemy marks the ground.

- **Every third wave** brings a boss, alternating between the Choir and Aegis.
- **Between waves** you have seven seconds to regroup. Recover up to 25 HP and replenish reserve ammunition.
- **During a fight** press E on the turquoise ammo pad to refill all weapons. The pad resets after ten seconds or when you clear the wave.

Earn 1 point per second after combat begins, 100 per ordinary kill, 1,000 per boss and 250 per cleared wave. Press Esc to see your score or choose **Leave arena**. Runs and scores last for the session. Your campaign save stays separate.

## Saves and recovery

ECHO keeps **one local campaign slot**. It saves at milestones. Before leaving mid-chapter, press Esc and choose **Save checkpoint**. Continue resumes your latest checkpoint or opens the results screen for a completed chapter.

**Starting a new game replaces your current campaign and its discovered endings after confirmation.** The editor and Windows build use the same save folder.

With the game closed, paste this path into the File Explorer address bar.

```text
%APPDATA%\Godot\app_userdata\Echo
```

| File | Purpose |
| --- | --- |
| `arrival.json` | Current campaign checkpoint |
| `arrival.json.bak` | Previous checkpoint, used for recovery if the current file is unreadable |
| `display.cfg` | Window size, fullscreen, graphics preset and VSync preferences |

To move your campaign to another PC, copy both checkpoint files. To reset only the display settings, rename `display.cfg` to `display.cfg.old` while the game is closed.

## Graphics and performance

The default is **1152 × 648** in Cinematic mode. If combat feels sluggish, open **Display**, choose **Performance** and try a **960 × 540** window. Performance renders the 3D scene at 80% resolution on each axis, keeps interface text at window resolution and disables light haze and edge shading.

Fullscreen uses the desktop resolution. The game keeps a 16:9 frame. VSync depends on the driver. Dynamic shadows are disabled in both presets.

The development target is an Intel Core i7-6600U with Intel HD Graphics 520 and 16 GB of RAM. Local testing used Godot’s Compatibility renderer with ANGLE. First loads and chapter transitions can stutter. Performance varies with hardware, drivers and enemy count. The Windows build is unsigned and may trigger a reputation warning.

## Development

### Run from source

Open `project.godot` in **Godot 4.8 stable** and press **F5** to launch the main menu. For a single-scene preview, open a mission under `scenes/main` and press **F6**. Use F5 when testing checkpoint progression between chapters.

| Location | Contents |
| --- | --- |
| `scenes/main` | Menu, campaign chapters and Survival arena |
| `scripts/player`, `scripts/combat`, `scripts/ai` | Character motion, weapons and enemies |
| `scripts/mission`, `scripts/save`, `scripts/survival` | Mission logic, checkpoints and waves |
| `data`, `assets` | Mission resources, weapon definitions, art, shaders and audio |
| `tests`, `scripts/qa` | Focused checks and the packaged campaign verification route |

### Run checks

Run the following PowerShell commands from the repository root with the Godot 4.8 console executable available as `godot`.

```powershell
godot --headless --import
godot --headless --fixed-fps 60 --script tests/traversal.gd
godot --headless --fixed-fps 60 --script tests/combat.gd
godot --headless --fixed-fps 60 --script tests/handling.gd
godot --headless --fixed-fps 60 --script tests/survival_fire.gd
```

To check that a checkpoint survives a restart, run both commands in order. The second process reads the isolated slot created by the first.

```powershell
godot --headless --fixed-fps 60 --script tests/chapter.gd
godot --headless --fixed-fps 60 --script tests/chapter.gd -- resume
```

<details>
<summary>Chapter scenes and test scripts</summary>

Scene names below are relative to `scenes/main`. Test names are relative to `tests`. Run each checkpoint test twice as shown above.

| Scene | Gameplay tests | Checkpoint test |
| --- | --- | --- |
| `facility.tscn` | `arrival.gd`, `security.gd`, `story.gd` | `chapter.gd` |
| `gallery.tscn` | `gallery.gd`, `gallery_story.gd`, `gallery_combat.gd` | `gallery_campaign.gd` |
| `containment.tscn` | `containment.gd`, `armory.gd`, `ward_combat.gd` | `ward_campaign.gd` |
| `signal.tscn` | `signal_route.gd`, `signal_combat.gd` | `signal_campaign.gd` |
| `lower.tscn` | `lower_route.gd`, `lower_combat.gd`, `lower_guards.gd` | `lower_campaign.gd` |
| `memory.tscn` | `memory_route.gd`, `memory_combat.gd` | `memory_campaign.gd` |
| `core.tscn` | `core_route.gd`, `core_combat.gd` | `core_campaign.gd` |
| `finale.tscn` | `finale_route.gd`, `finale_combat.gd` | `finale_campaign.gd`, `ending_recovery.gd` |

For a rendered character check, run `godot --fixed-fps 60 --script tests/responder.gd`. Use `godot --script tests/display.gd -- --display-test` for window controls and `godot --script tests/profile.gd` for 90-frame samples at each starting view. These samples do not measure sustained combat performance.

</details>

### Build for Windows

Install the matching Godot 4.8 stable Windows x86_64 export templates. The **Windows Desktop** preset embeds the game data in the executable.

```powershell
New-Item -ItemType Directory -Force dist
godot --headless --import
godot --headless --script tools/notices.gd
godot --headless --export-release "Windows Desktop" dist/ECHO.exe
Compress-Archive -Path dist/ECHO.exe,dist/THIRD-PARTY-NOTICES.txt -DestinationPath dist/ECHO-Windows.zip -Force
```

### Verify the Windows build

This automated route uses a temporary campaign slot. It checks all eight chapters and three endings. Wait for the process to finish and inspect the log for errors and the completion marker.

```powershell
$log = Join-Path $PWD 'dist\campaign-check.log'
$run = Start-Process -FilePath '.\dist\ECHO.exe' -Wait -PassThru -ArgumentList @(
    '--headless', '--fixed-fps', '60', '--quit-after', '11900',
    '--log-file', "`"$log`"", '--', '--verify-campaign'
)
$run.ExitCode
Select-String -Path $log -Pattern 'ERROR', 'false$', 'all eight chapters and three endings completed true'
```

A successful run exits with code zero, reports the completion marker and shows no errors or failed checks. Follow up with a live check of mouse aim, movement, audio and pause controls.

## Credits

ECHO was developed with AI-assisted coding. The screenshots above are in-engine captures. Artwork and textures were created with OpenAI image generation, and dialogue voices with OpenAI Sound, under the applicable service terms. The Windows package includes Godot Engine and bundled library licences in `THIRD-PARTY-NOTICES.txt`.

# PROJECT: ECHO

## Play on Windows x64

Extract the ZIP and double-click **PROJECT-ECHO.exe**. The game includes its engine and data. Choose New Game for the eight-chapter story or Survival Mode for the arena. Continue uses the same local save as the Godot project. Starting over replaces that checkpoint after confirmation.

Use WASD to move, Shift to sprint, mouse to look, right mouse to aim, left mouse to shoot, F to reload and 1–3 to switch weapons. E interacts, J opens the journal, arrows browse, R retries and Esc pauses or closes the current panel.

**Display** starts at 1152 × 648 with Cinematic effects. On slower hardware try Performance mode and 960 × 540. Performance scales 3D to 80% per axis and removes light haze and edge shading. F11 switches fullscreen. Window sizes apply in windowed mode. Fullscreen uses the desktop resolution. The game preserves 16:9 framing. VSync depends on the graphics driver. Dynamic shadows stay off in both modes.

Saves and display preferences live under `%APPDATA%\Godot\app_userdata\Echo`. With the game closed, remove only display.cfg to reset video preferences. Back up arrival.json and arrival.json.bak before moving PCs. Survival runs are session-only.

The executable is unsigned. Windows may show a reputation warning. First loads and chapter changes can stutter. Performance varies with driver, power settings and enemy count. This build was tested locally on Intel HD 520 with ANGLE. Other hardware and long Survival sessions remain unverified.

## Credits and release build

PROJECT: ECHO uses original project geometry, characters, dialogue and effects, with OpenAI-generated art and OpenAI Sound voices under applicable service terms. See docs/DECISIONS.md for provenance. Godot Engine and bundled library attribution and licences accompany the EXE in THIRD-PARTY-NOTICES.txt.

Install Godot 4.8 stable and matching Windows x86_64 export templates. From the repository root in PowerShell, with the Godot console executable available as godot, run

```powershell
New-Item -ItemType Directory -Force dist
godot --headless --import
godot --headless --script tools/notices.gd
godot --headless --export-release "Windows Desktop" dist/PROJECT-ECHO.exe
Compress-Archive -Path dist/PROJECT-ECHO.exe,dist/THIRD-PARTY-NOTICES.txt,README.md -DestinationPath dist/PROJECT-ECHO-Windows.zip -Force
```

For release QA run `dist\PROJECT-ECHO.exe --headless --fixed-fps 60 --quit-after 11900 --log-file release.log -- --verify-campaign`. Verify the log ends with `all eight chapters and three endings completed true` and has no errors. This automated route uses a process-specific save slot. Use `godot --script tests/display.gd -- --display-test` for window controls and `godot --script tests/profile.gd` for 90-frame starting-view samples.

## Development and chapter guide

Open project.godot in Godot 4.8 stable and press F5. Select New Game for Chapter 01, Arrival. Continue resumes a saved checkpoint or shows your completed chapter summary.

Choose **Chapter 02 • The Facility** on the Arrival summary. Existing completed Arrival saves work through Continue. Advancing replaces the active checkpoint with a fresh K9 loadout and full health. Your collected Arrival records remain in the journal.

Explore both bays, fit the cell at the bulkhead, and follow the lab wall clue to pulse the numbered stations with E. Use the reader and walk into the containment lift. R restores the latest milestone, including partial relay progress. To preview the room without campaign saves or results, open `scenes/main/gallery.tscn` and press F6.

For Chapter 02 checks use `--headless --fixed-fps 60 --script tests/gallery.gd`. Repeat with gallery_combat.gd, gallery_story.gd and gallery_campaign.gd. Run gallery_campaign.gd a second time with `-- resume` appended to verify a fresh process picking up a partial lock.

## Chapter 03 • Containment

Finish The Facility or use Continue on a completed Chapter 02 save. Choose **Chapter 03 • Containment**. Advancing starts a new checkpoint with full health and the K9. Earlier evidence remains in the journal. For an isolated preview without campaign progression, run `scenes/main/containment.tscn` with F6.

Use E at the entrance racks. Switch with 1 (K9), 2 (AR-6) or 3 (S-12) after collection. Hold aim and fire for automatic rifle bursts. The shotgun is most effective up close. Press F to reload. Changing weapons cancels an unfinished reload.

Use E to cycle each valve to match the chart, then seal the central hatch. Cross the blue coolant strip before the countdown expires. Keep clear while it vents red. Read the occupancy board on the right, isolate the empty bed and release the lift. Watch for raised claws and move out of the strike.

Run the Godot console with `--headless --fixed-fps 60 --script tests/containment.gd` for traversal. Repeat with armory.gd, ward_combat.gd and ward_campaign.gd. Repeat ward_campaign.gd with `-- resume` appended for the second process.

## Chapter 04 • The Signal

Choose **Chapter 04 • The Signal** on the Containment summary. Continue opens that summary for completed Chapter 03 saves. The rooftop starts with full health, fresh ammunition and any long guns found in Containment. The entrance racks supply missing weapons. F6 on `scenes/main/signal.tscn` previews the route without writing a campaign slot.

Use E at the west dish to rotate it toward the marked bearing. Connect the east transmitter, cross the bridge and open the decoder. Combat pauses while you compose the reply. Press Left for a short pulse and Right for a long one. Esc disconnects and keeps a correct partial response. A mismatch resets the response. Send your call at the lift reader, then cross the threshold.

Leave Pulse’s violet ring before discharge. Lance tracks you briefly. Move after its aim locks or take cover behind the service cabinets.

Run `--headless --fixed-fps 60 --script tests/signal_route.gd` for traversal. Repeat with signal_combat.gd and signal_campaign.gd. Run signal_campaign.gd again with `-- resume` for the fresh-process check.

## Chapter 05 • The Lower Sector

Choose **Chapter 05 • The Lower Sector** on The Signal’s completion screen. Continue opens that screen for completed Chapter 04 saves. Earlier evidence and recovered long guns carry forward. For a quick preview without changing your campaign, open `scenes/main/lower.tscn` in Godot and press F6.

Use E at the racks and read the archive on the right before crossing the amber stripe. Shoot the red heart for double damage. Sidestep the red lane and sprint out of the orange circle until the warning says CLEAR. Watch for the Ripper’s claws and the Spitter’s green aim line. Reload during the shield break. Use E at the left ammo station to replenish your weapons.

After the Choir falls, extract the voice at the left terminal, use the central reader and walk into the lift. R retries the latest checkpoint. The phase change and victory save automatically.

Run Godot with `--headless --fixed-fps 60 --script tests/lower_route.gd`. Repeat with lower_combat.gd, lower_guards.gd and lower_campaign.gd. Run lower_campaign.gd again with `-- resume` to check recovery in a new process.

## Chapter 06 • Lost Memories

Choose **Chapter 06 • Lost Memories** on the Lower Sector completion screen. Continue opens that screen for a completed Chapter 05 save. Your weapons and earlier journal entries carry over. For a preview without campaign saves, open `scenes/main/memory.tscn` and press F6.

Check the east flight log, then approach the three projections. Press E to inspect a memory and E again to bind it in chronological order. Esc closes playback. The game saves each confirmed memory. Combat pauses during playback. At the left verification console, use the left and right arrows to compare memories and E to reject the one that conflicts with dispatch. Use the central reader and walk through the lift.

Run clear of the Flicker’s turquoise ring. The Custodian blocks shots while its shield is lit. Once the shield drops, sidestep its locked beam and return fire.

Run Godot with `--headless --fixed-fps 60 --script tests/memory_route.gd`. Repeat with memory_combat.gd and memory_campaign.gd. Run memory_campaign.gd again with `-- resume` for fresh-process recovery.

## Chapter 07 • The Core

Choose **Chapter 07 • The Core** on the Lost Memories completion screen. Continue opens that screen for a completed Chapter 06 save. Earlier evidence and long guns carry over. For a preview without changing your campaign, run `scenes/main/core.tscn` with F6.

Read the night operator’s log near the right rack. Use E at the left switching grid. Each cell flips itself and its horizontal and vertical neighbours. Light all nine, then match each needle to the gold mark at the right console. A turn also advances the next needle to the right. Use the arrows to select, E to activate, F to reset the current puzzle and Esc to disconnect. Disconnecting or solving saves progress in campaign mode. Combat pauses while a console is open.

The Bastion takes full damage while charging and recovering. Sprint clear of its ring. Prism fires twice at the same spot. Move once its aim locks and stay clear until the second shot. After reading the census in the journal, use the centre reader and walk through the interface.

Run Godot with `--headless --fixed-fps 60 --script tests/core_route.gd`. Repeat with core_combat.gd and core_campaign.gd. Run core_campaign.gd again with `-- resume` to test recovery in another process.

## Chapter 08 • ECHO

Choose **Chapter 08 • ECHO** on The Core’s completion screen. Continue opens that screen from a completed Chapter 07 save. Run `scenes/main/finale.tscn` with F6 to preview the fight and an ending without writing a campaign save.

Read Elena’s letter by the right rack, equip a weapon and cross the amber stripe. The bright core takes double damage. Reload while the shield is up. Sprint out of circles, sidestep lanes and move diagonally out of crossing beams. The west ammunition station refills every equipped weapon and recharges in eight seconds. The game saves each phase and the defeat of Aegis.

Use E at the left terminal, then at the central interface. Choose **Destroy ECHO**, **Shut Down ECHO** or **Merge with ECHO** to preview the consequences. Confirm commits the ending. Return or Esc cancels the preview. Continue reopens the saved epilogue. **Revisit decision** returns to the interface without another fight. **Replay Chapter 08** resets the encounter. Both preserve endings discovered in this campaign. New Game replaces the campaign.

Run Godot with `--headless --fixed-fps 60 --script tests/finale_route.gd`. Repeat with finale_combat.gd and finale_campaign.gd. Run finale_campaign.gd again with `-- resume` to restore the third phase and exercise all three endings.

## Survival Protocol

Select **Survival Mode** from the main menu. This endless arena is available immediately. Your campaign checkpoint and endings stay separate. Each run starts with a K9, AR-6 and S-12. Press 1, 2 or 3 to switch.

Use radar contacts to locate enemies. Every third wave alternates between the Choir and Aegis. Aim for the glowing weak point and move out of the marked attacks. Clearing a wave gives you seven seconds, restores up to 25 HP and tops up reserves. Press E on the turquoise ammo pad to refill every weapon. It recharges in ten seconds or on a wave clear.

Earn one point per second after combat starts, 100 per ordinary kill, 1,000 per boss and 250 per completed wave. Esc pauses and shows your run statistics. R starts a fresh run. **Leave arena** returns to the main menu. Runs and scores are session-only.

Run Godot with `--headless --fixed-fps 60 --script tests/survival.gd` to check waves, bosses and save isolation. Repeat with `tests/survival_fire.gd` to test a rifle clear and defeat.

## Basic controls

Walk with WASD, hold Shift to sprint and move the mouse to orbit. Esc toggles pause and releases the pointer. R retries the latest checkpoint. Camera sensitivity and invert Y are inspector properties on Player/Pivot.

For a manual check, walk through the illuminated opening, sprint to the far wall, orbit against the wall and inspect the corners. Pause, resume and restart. Check the animated responder and camera near the doorway.

From the repository root run the Godot console executable with `--headless --import`, then `--headless --fixed-fps 60 --script tests/traversal.gd`. Omit --headless and --fixed-fps 60 for the rendered mouse test.

## Security access

Go through the lit opening. Approach the POWER panel left of the security door and press E. Move to the door, press E again and walk through. Cross the threshold for the mission summary. Choose Replay Chapter 01 to start again.
Walk forward to the K9 on the right and press E to equip.

## K9 range

Hold right mouse to aim and click left mouse to fire. F reloads. Press E at the ammo box with the pistol equipped. The orange range plate to the right takes four hits. Run --script tests/combat.gd for the scripted combat check.

Press Esc for the control guide. The upper-right map shows your heading and the facility perimeter. The bottom-left blue bar shows health. Restore power at the blue-lit console to the left of the circular door.

The armored responder walks with WASD and sprints with Shift. Equip the K9 with E, hold right mouse and click left to fire. Run --fixed-fps 60 --script tests/responder.gd for pose checks and five gameplay frames under .godot/.

## S-09 security patrol

Collect the K9 before entering the second room. Watch the left side. When the red beam locks on, sidestep at least a metre or get behind the partition. Five pistol hits to the main body destroy the unit. Four direct blasts defeat you. Press R to retry. You can also evade the robot and complete the access objective.

Run --script tests/security.gd to exercise both outcomes. Toggle debug_state on Sentinel in a debug build for state and range labels.

## Phase 5 • Evidence

Listen to the opening transmission and approach the portrait terminal to the left of the first doorway. E recovers the optional log. Restore power to retrieve the second record. J opens the journal, arrows cycle entries and J or Esc resumes. Reading pauses combat and radio playback. New Game and Replay clear the journal. Checkpoint retries preserve collected entries. Run --script tests/story.gd to check the story flow.

## Chapter 01 saves and builds

The game saves on chapter start, pistol and ammo pickups, discovery, robot destruction, power restoration, door opening and completion. Esc opens Save checkpoint, Retry and Main menu. Save before leaving to keep changes since the last milestone. Retries use a safe spawn in the entry hall or beyond the doorway after S-09 falls. Robot health is retained but patrol position resets. One local slot lives at user://arrival.json with the previous checkpoint in arrival.json.bak.

Run the project with F5 or follow the Windows release steps above.

Run --headless --fixed-fps 60 --script tests/arrival.gd for the input-only route. Run --script tests/chapter.gd first, then repeat with -- resume appended in a second process of the same display type. These use isolated test slots. The earlier tests target the facility directly.

## Mission development

Open `tests/relay.tscn` and press F6 for the standalone Relay drill. See [Building a mission](docs/MISSIONS.md) for the shared scene layout, route resources and test command.

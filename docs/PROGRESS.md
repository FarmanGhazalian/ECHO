# PROJECT: ECHO --- Progress Tracker

Update this file after every implementation slice. Only record work that
exists in the repository and tests that were actually performed.

## Current status

- Phase 10 Survival Protocol implemented. The local Windows pack includes Survival Mode, all eight chapters and the three illustrated epilogues.
- Verified in Godot 4.8 standalone with automated inputs. Manual review pending.

## Slice history

### Initial planning

-   Created product requirements and phased development plan.
-   No game implementation is claimed by these documents.
-   Next action: give the documents to the coding agent and ask it to
    perform Phase 0 repository audit.

## Phase 0 audit, 2026-12-31

Verified the baseline and recorded inventory, risks and tests in docs/PROJECT_AUDIT.md. Only audit and progress docs changed. Editor import passed, game launch blocked by missing main scene. FPS unavailable.

## Phase 1 facility traversal, 2026-12-31

Added the main facility and player scenes, project input map, player and session scripts, traversal test, README and decision entry. Resolved initial scene decimal and pitch type errors. Editor import passed. Headless and rendered tests passed for floor, walking, pause, sprint through the opening, wall collision, spring arm retraction and restart. Rendered synthetic mouse motion passed. Normal game launch passed.

Intel HD 520, driver 31.0.101.2111, 1152x648, VSync on. Godot warned about OpenGL support and automatically used ANGLE. Two stationary FPS readings and one traversal reading were 60. Short samples only. No manual camera comfort review or exported build test.

## Phase 2 security access, 2026-12-31

Integrated scenes/missions/access.tscn into the facility, added the E action, interaction and mission scripts, extended tests/traversal.gd and updated README and decision notes. The panel powers the reader, the door lifts and crossing the threshold emits completion.

Automated verification passed. After sandbox log and certificate errors, repeated editor import and headless and rendered tests with normal access. All 14 headless and 15 rendered checks passed, including out-of-range rejection, locked collision, both prompts, power state, crossing, completion and restart. The test walks the route using scripted actions. Seven rendered samples measured 59–60 FPS at 1152x648 on the same ANGLE setup. Manual play and export remain unverified.

## Phase 3a pistol pickup

Added pistol and loadout scenes, combat script and tests/combat.gd to the facility. E transfers the one world model to the suit. Editor import and headless traversal passed along with reach, prompt, equip, single use and reset checks. Firing pending. Next is the requested facility art pass.

## ECHO-9 visual pass

Added generated texture atlas, surface shader, facility art script, revised suit and tests/preview.gd. Reviewed actual rendered frames and corrected BoxMesh face mapping. A rendered regression initially missed interactions. Replaced physics polling with direct E events in access and loadout and updated both tests. Import, headless pickup and traversal, and all 15 rendered traversal checks passed on rerun. Seven samples at 60 FPS, 1152x648 Intel HD 520 ANGLE. Still primitive geometry and rigid limbs. Next is the K9 firing loop.

## Phase 3b K9 combat loop

Updated project actions, player health, weapon scenes, combat scripts, README and tests/combat.gd. Added shoulder aim, camera and weapon ray checks, cooldown, placeholder synthesized shot, crosshair feedback, HP and ammo readout, ammo pickup, timed reload and a practice plate. Fixed missing action deadzones and resource ordering found by import.

Final import and 14 headless traversal checks passed. All 11 scripted combat checks passed headless and rendered, including pickup, reserve, damage, cooldown, reload blocking and transfer, zero HP guard, empty magazine, cleared plate and restart. Combat test positions the player for a known shot. Three 60 FPS readings at 1152x648 on Intel HD 520 ANGLE. Reviewed startup screenshot. No manual playtest or export. Rigid suit, floating pickups and simple range props are provisional. Next is Phase 4 security unit detection.

## Phase 3 visual refinement

Revised facility, access and player scenes, presentation scripts, shoulder camera, loadout, HUD, materials and README. Added sector atlas, illuminated console, range shader, pickup stands, armor detailing and a heading-relative perimeter display. Reviewed startup screenshots from tests/preview.gd. Corrected armor parse error and target readability.

Import, 14 headless traversal and 11 headless combat checks passed. Rendered traversal (15) and combat (11) passed. Ten short samples at 60 FPS on Intel HD 520 ANGLE at 1152x648 before final helmet cleanup. Fixed-FPS combat initially exited with WAV references pending. Added headless-only audio drain time before reset and confirmed clean verbose combat rerun. Inspected final startup frame. No manual playtest or exported build. Suit remains unrigged. Phase 4 remains next.

## Armored human responder

Replaced the original rigid player visuals with runtime geometry in scripts/player/responder_mesh.gd and joint animation in armor.gd. Updated the player scene, facility art and loadout, and connected recoil to successful K9 shots. The original player collision capsule is unchanged. The camera widens its follow distance on sprints.

Godot 4.8 import passed. Headless traversal (14) and combat (11) checks passed. Rendered traversal (15) and combat (11) passed with ten 60 FPS samples at 1152x648 on Intel HD 520 via ANGLE. Rendered tests/responder.gd passed nine state checks and saved five frames. Inspected gameplay frames for pose, face, armor and recoil. Fixed wrist seams and corrected arm swing. No manual playthrough or export. Procedural gait can slide on turns and slopes. Face is static and shoulders are segmented. Next roadmap phase is security AI.

## Phase 4 security patrol

Added the Sentinel enemy scene, AI and chassis scripts, atlas, shader and security test. Integrated the unit into the facility and updated K9 queries, player damage, defeat/retry, camera clearance and HUD. S-09 patrols, detects, closes distance, locks a beam, fires and recovers. Hits interrupt charging. Death disables collision and attacks before sparks, collapse and cleanup.

Godot 4.8 import passed. Security scenario passed 19 headless and 19 rendered checks including wall occlusion, a forced blocked shot, chase, dodge, damage spacing, defeat/retry, five aimed K9 hits and cleanup. Tests reposition the player and align aim programmatically. Reviewed charge, aim and collapse frames. Widened spring arm clearance after observing doorway clipping and verified the same frame. Final headless traversal (14), combat (11) and responder (9) passed. Rendered security run with screenshot captures measured 37–60 FPS at 1152x648 on Intel HD 520 via ANGLE. No manual playthrough or export.

Direct pursuit is intended for this small room. No navigation around complex obstacles. Next is Phase 5 evidence and story.

## Phase 5 • The knock

Added the Archive scene, mission script, two spoken clips and portrait. Updated facility, input settings, session, README and test teardown. Varga introduces the power objective. The optional entry terminal and mandatory reader log give two perspectives on a memory mismatch. Speaker-labelled subtitles follow playback. Evidence is scoped to one run.

Godot 4.8 imported the assets. Listened to both recordings. Rendered story test passed 12 checks and saved four frames after fixing arrow handling and waiting for scene_changed on restart. Reviewed the dialogue and record layouts at 1152x648. Initial accelerated headless shutdown retained active audio. Shared teardown now unloads the scene before exit. All five headless suites passed on rerun without reported resource errors. Scripted testing used player repositioning. No manual playthrough, export or performance measurement this slice.

Next is Phase 6 chapter integration, including persistence.

## Phase 6a • Checkpoint storage

Added versioned campaign JSON, validation, temporary writes, one backup and recovery notices. Connected pickup, evidence, power, door and robot milestones to opt-in campaign sessions. Added restore methods and an isolated storage test. Editor import, seven save checks and 14 headless traversal checks passed. Menu activation and end-to-end restoration pending.

## Phase 6b • Arrival integration

Added title and summary screens, original arrival art, checkpoint retry, pause controls, saved completion and replay. Updated the main scene, campaign tests, README and Windows pack preset. Continue restores the latest milestone. The completion screen records recovered evidence and S-09 outcome. Chapter 02 is marked coming soon.

Verified Godot 4.8 import, clean headless launch, all five prior headless suites, isolated storage tests, and a two-process chapter test headless and rendered. The latter repositions the player and aligns shots, tests combat, evidence, manual saving, defeat/retry, new game cancellation, Continue after relaunch, restored open door, summary and replay. Fixed test button selection. Inspected title, pause and results screenshots and darkened pause backing. Separate arrival test clicked New Game and used movement and interaction inputs from spawn to evade the robot and finish without teleportation. This also passed in the exported PCK with Godot outside the editor.

Intel HD 520, ANGLE, 1152x648. Packaged evasion route sampled 59–60 FPS. Final rendered two-process scenario sampled 32–60 FPS including replay. Short samples only. No manual full playthrough or standalone EXE. Local Windows export templates absent. Review Chapter 01 before further chapter work.

## Phase 7a • Weapon tuning

Moved the K9 stats to data/weapons/k9.tres with an inspector-editable weapon_spec.gd schema. Firing, reload, pickups, HUD and campaign ammo defaults and limits use the same tuning. Live rounds remain per pistol. Godot 4.8 import and headless combat (11), save (7) and security (19) checks passed with unchanged K9 values. No manual playtest. Next is mission assembly.

## Phase 7b • Mission assembly

Arrival and Relay share mission startup, enemy spawning, checkpoint markers, pickups, terminal, gate and exit. Route resources drive objectives, labels, prompts, gate timing and destination. Relay uses the existing art and scripts in a separate test room. See [Building a mission](MISSIONS.md).

Godot 4.8 import and nine headless suites passed (save, arrival, relay, story, traversal, combat, responder, security and two-process chapter). The rendered Relay test covered the configured spawn, pickup, console, R retry, gate, return to menu and isolated slot. Reviewed the screenshot and moved range styling into shared scenes. Rebuilt Arrival.pck and passed the rendered input-only route through completion. Short Intel HD 520 ANGLE samples measured 55–60 FPS in Relay and 59–60 FPS in packaged Arrival. No manual playthrough. Phase 8 campaign chapters remain pending.

## Phase 8a • The Facility blockout

Added the gallery, shared HUD, two security variants, cell and relay puzzles. Fixed a blocked west lane. Godot 4.8 headless gallery input traversal, gallery_combat (attack, K9 destruction, locked socket, wrong order) and Arrival passed. Early forced quit reported audio resources in use. Normal test teardown ran cleanly. Presentation and campaign integration pending.

## Phase 8b • Observation gallery and story

Added the accelerator vista, lab lighting, order clue, voiced Varga and ECHO transmissions, subtitles and two journal records. Listened to both clips. Inspected rendered gameplay and lowered relay signs to clear the threat alert. Godot import, gallery_story, gallery_combat, gallery and original story headless suites passed. The story test forces voice completion to check queued playback.

## Phase 8c • Campaign handoff and persistence

Arrival completion now unlocks The Facility. Version 2 retains prior evidence, supplies, enemy health, cell, relay progress, lift and results. Added Continue, defeat retry and replay coverage. All 13 Godot 4.8 headless suites passed, including separate processes for both campaigns. Rendered gallery, lab and results inspected. The first real-time navigation replay missed the cell when the camera rotated. A straight run passed and the navigation fixture now ignores outside mouse movement. Packaged smoke test started New Game, evaded security and walked both routes to saved completion without teleportation. The combat, journal and two-process save scenarios separately use controlled positions and state. Intel HD 520 ANGLE, 1152×648, short packaged samples 50–60 FPS, separate rendered campaign test reached 26 FPS during replay. No manual full playthrough or standalone EXE. The installed Godot runtime runs the refreshed Arrival.pck.

## Phase 8d • AR-6

Added the rifle, armory racks and weapon switching. Godot 4.8 headless armory passed five checks for pickup, held fire, switching and reload. K9 combat regression passed. Chapter integration follows.

## Phase 8e • S-12

Added a close-range seven-pellet shotgun and independent shell count. Godot import, armory (9), combat (11) and security (19) checks passed headlessly.

## Phase 8f • Ward traversal and combat

The Containment scene runs directly. Headless Godot 4.8 input traversal passed both puzzles and evaded both specimens with 70 HP. Controlled combat verified the claw strike, bulkhead occlusion, two S-12 blasts against the Stalker, AR-6 against the Matron, pressure rejection, safe coolant timing and one damage event per burst. Presentation and campaign registration follow.

## Phase 8g • Isolation ward presentation

Generated tank panels and a specimen atlas. Added articulated claws, textured carapaces, facial markings, pressure and occupancy signage, lighting, two original voice continuations, subtitles and records. Listened to both takes. Rendered evasion and combat passed. Moved the board clear of the HUD and checked the new faces in a second rendered traversal. Intel HD 520 sampled 40–60 FPS in that run, with an earlier 26 FPS sample around a screenshot.

## Phase 8h • Campaign integration

Added the completed Chapter 02 handoff, ward summary, replay, version 3 slot validation, weapon and creature state, carryover records and puzzle checkpoints. Moved K9 supplies away from the archive and verified pickup with the shotgun equipped. Godot 4.8 import and all 17 headless suites passed, including separate resume processes for each chapter. Rendered ward_campaign and traversal passed. Reviewed the final entrance, Matron and summary frames. Campaign tests use controlled state and positions. The rebuilt Arrival.pck passed a continuous automated New Game run through all three chapter exits with movement and interaction inputs, fixed camera direction and scripted chapter selections. Intel HD 520 ANGLE at 1152×648 sampled 33 FPS around ward entry and 59–60 FPS during the packaged ward route. These are short samples. No manual full playthrough or standalone EXE.

## Phase 8i • The Signal route

Built the two-deck blockout, bearing and pulse puzzles, Pulse discharge and Lance tracking. Headless Godot 4.8 input traversal passed with 80 HP. Controlled tests verified rejection, warning, evasion, damage and AR-6 kills. Moved security chassis allocations to @onready after verbose teardown showed abandoned child nodes on inherited scenes. Verbose traversal, combat and original security reruns passed with clean teardown.

## Phase 8j • Roof, recordings and receiver

Added a 3D dish with bearing-driven rotation, illuminated towers, snow, mountain sky and recorded Varga and ECHO messages. Listened to both clips. The rendered traversal passed on Intel HD 520 ANGLE at 1152×648 with 45–60 FPS samples. Reviewed receiver and roof frames. Adjusted sky framing and rack labels for readability.

## Phase 8k • Campaign integration and verification

Connected completed Containment slots to The Signal. Version 4 retains equipment, earlier evidence, enemy health, dish setting, decoder prefix and lift progress. Added short and long key tones, fixed sky streaking and lowered sky reflection resolution. All 20 Godot 4.8 headless suites passed with four cross-process resume checks. Rendered walkthrough, two-process Chapter 04 test, decoder and summary checks passed. Controlled scenarios use repositioning and explicit enemy damage. Rebuilt Arrival.pck and completed all four chapters from New Game via automated travel, interaction and menu selections with a fixed camera and isolated save. Intel HD 520 ANGLE at 1152×648 sampled 57–60 FPS on the packaged rooftop after a 38 FPS transition. A separate replay sample reached 26 FPS after an earlier 15 FPS sample. Short observations only. Manual full playtest pending. The local launcher uses installed Godot, with no standalone EXE.

## Phase 8l • The Lower Sector encounter

Built the vault, articulated Choir, Ripper and Spitter, refill station, two recordings and journal entries. Listened to the clips and reviewed rendered gameplay. Added a reticle countdown because aiming at the heart can hide the floor warning. Godot 4.8 traversal with scripted movement and rifle fire reached the lift at 42 HP. Controlled tests verified attacks, evasion, phase shielding, supply cooldown, locked extraction and K9 kills against both guards. Short rendered arena run sampled 38–60 FPS on Intel HD 520 ANGLE.

## Phase 8m • Lower Sector campaign and verification

Added version 5 checkpoints, continuation from The Signal, phase retry, results and replay. All 23 headless regression suites and the additional isolated guard suite passed. All five chapter resume checks passed in separate processes. Rendered Chapter 05 save, recovery and results tests passed using controlled positions and direct damage. Reviewed the completion frame. Rebuilt Arrival.pck and completed Chapters 01–05 from New Game using automated movement, scripted camera aim, gunfire, interaction and menu inputs with an isolated save. Packaged Chapter 05 sampled 51–60 FPS during combat after a 39 FPS transition. A separate replay transition sampled 5 FPS during concurrent tests. These are short samples. Manual end-to-end playtesting and sustained profiling remain pending.

## Phase 8n • Memory archive greybox

Built the Chapter 06 route, chronology stations, false-memory review, Flicker drone and Custodian. A first automated traversal exposed a physical arrow key mismatch. After correcting input handling, the Godot 4.8 headless route reached the lift at 100 HP. Separate controlled combat verified drone pulse, shield timing, locked damage and rifle kills. Campaign integration pending.

## Phase 8o • Projections, dialogue and campaign

Added the projection gallery, captioned flashbacks, two voiced recordings, flight log, transfer report, Chapter 05 handoff and version 6 recovery. Listened to both recordings. Render review caught swapped projection images. Separated station order from atlas rows and added checks for all three. Inspected corrected playback and summary frames. Rendered automated traversal passed at 100 HP. A separate two-process test using repositioning and direct damage passed pause, puzzle rejection, death retry, cross-chapter records, weapon carryover, restoration, results and replay. An earlier replay transition sampled 21 FPS on Intel HD 520 ANGLE.

## Phase 8p • Lost Memories verification

All 27 Godot 4.8 headless suites and six fresh-process resume checks passed. Rebuilt Arrival.pck. The first packaged run missed Chapter 02’s west relay during concurrent testing and failed despite a zero process exit code. The isolated rerun passed every milestone from New Game through the saved Chapter 06 completion with scripted inputs and camera aim. Intel HD 520 ANGLE sampled 57–60 FPS in the packaged archive after a 46 FPS transition. Short samples only. Manual end-to-end playtesting and sustained profiling remain pending. The local launcher requires installed Godot.

## Phase 8q • Core greybox

The headless Chapter 07 route solved the grid and linked rings and crossed the interface at 100 HP. Controlled combat verified Bastion armour, blast damage, both Prism hits and rifle kills. Corrected the grid renderer’s redundant filled-circle width after the first test. Reviewed Varga and ECHO dialogue by ear, selecting a clearer take of ECHO’s opening line.

## Phase 8r • City, reactor and Chapter 07 campaign

Added the panoramic chamber, animated plasma shader, rotating 3D reactor rings, two voiced messages, census, operator log and version 7 saves. Reviewed the rendered entry, puzzles and results. Fixed an uncovered strip above the city and increased panel opacity. Rendered route passed with 54–60 FPS samples on Intel HD 520 ANGLE. A two-process test with controlled positions and damage passed grid reset, paused combat, partial progress, death retry, both equipment slots, journal recovery, lift, results and replay. The retry run briefly sampled 21 FPS.

## Phase 8s • The Core verification

All 30 Godot 4.8 headless suites and seven fresh-process resume checks passed. An independent enumeration of the puzzle rules reached all 512 grid layouts and 64 dial settings, with shortest solutions of four flips and six turns. Rebuilt Arrival.pck and verified the saved Chapter 07 completion from New Game using scripted movement, camera aim, interactions and menu selections with an isolated slot. The packaged route evaded the elite units. Separate combat tests verified damage and kills. Intel HD 520 ANGLE sampled 54–60 FPS in The Core after a 47 FPS transition. These are short observations. Manual end-to-end playtesting and sustained profiling remain pending. The launcher uses installed Godot.

## Phase 8t • ECHO encounter

Added Aegis, a three-stage defence with a glowing weak point, reinforcements, phase checkpoints and crossing beams. Added the letter, vow and final recordings. Reviewed both voice clips and the rendered chamber, boss phases and decision screen. Headless and rendered scripted traversal spent 36 rifle rounds and reached the choice at 17 HP. Intel HD 520 ANGLE sampled 37–60 FPS with frame capture.

## Phase 9 • Decisions, ending recovery and campaign verification

Confirmed all three endings, cancellation, saved outcomes, replay, revisiting the interface and fresh-process recovery. Reviewed the three rendered epilogues. Restored Chapter 02’s original promise.wav after a filename collision, verified its Git blob and reimported the finale under vow.wav. All 33 headless suites and eight chapter resume checks passed. An additional two-process ending recovery suite passed unlock persistence, cancelling New Game and starting Arrival. Controlled tests include repositioning and direct damage. Rebuilt Arrival.pck and ran New Game through all eight chapters and all three confirmed outcomes with scripted controls, camera aim and a separate slot. The final fight finished at 17 HP. Intel HD 520 ANGLE sampled 40–56 FPS in packaged combat after a 38 FPS transition during concurrent testing. A separate campaign test briefly sampled 15 FPS. Short measurements only. Manual full playtest, sustained profiling and standalone EXE verification remain pending.

## Phase 10a • Survival Protocol loop

Added the standalone menu route, arena, six spawn points, automatic waves, supplies, scoring, pause, defeat, restart and exit. A first run caught an untyped spawn-distance calculation. After correction, a headless Godot 4.8 scenario accelerated 12 waves with direct damage, verified alternating bosses and reached wave 13. It confirmed a byte-identical test campaign and successful Continue. A second scenario used real rifle input to clear wave one, entered wave two automatically and verified enemy-driven defeat and keyboard restart.

## Phase 10b • Arena and verification

Added the night caldera, snow, lit spawn pads, enemy radar and status HUD. Render review caught sky clipping and a crate intersecting the player. Corrected framing and replaced the crate with a floor pad. All 36 Godot 4.8 headless suites passed, including eight campaign resume checks and ending recovery. A dedicated cap check verified the fourth enemy waited until a vacancy. Rendered accelerated tests reached wave 13. Rebuilt Arrival.pck and checked a mouse menu launch, both bosses through accelerated damage, restart, exit and campaign isolation in the pack. Screenshot capture and concurrent testing included a 2 FPS load sample. A separate packaged rifle run without capture sampled 52–61 FPS on Intel HD 520 ANGLE, reached three active hostiles, and verified defeat and restart. Manual endurance playtesting and a standalone EXE remain unverified.

## Phase 11a • Rendering and display

Batched repeated scene geometry, reduced snow from 260 to 148 flakes, added warm and cool light haze and edge shading, and added Display settings. A rendered test passed 960 × 540, 1152 × 648, 1280 × 720, fullscreen, F11 return, preference writes and Performance gameplay launch. The nine-map test used 20 warmup frames and 90 measured frames per starting view at 1152 × 648 on Intel HD 520 via ANGLE. The first scene loaded in 1,144 ms and subsequent scene changes took 180–326 ms. Godot static allocation samples reached 143.6 MiB. These are short samples and exclude traversal and combat.

| Scene | FPS before | FPS after | Draws before | Draws after |
| --- | ---: | ---: | ---: | ---: |
| facility | 60.0 | 60.0 | 150 | 155 |
| gallery | 60.0 | 58.4 | 221 | 162 |
| containment | 51.0 | 60.2 | 289 | 241 |
| signal | 45.3 | 52.7 | 291 | 222 |
| lower | 59.3 | 60.0 | 244 | 177 |
| memory | 60.0 | 58.7 | 236 | 192 |
| core | 56.9 | 58.9 | 276 | 218 |
| finale | 58.6 | 60.1 | 265 | 214 |
| survival | 60.0 | 58.7 | 187 | 115 |

## Phase 11b • Windows release verification

Built dist/PROJECT-ECHO.exe with Godot 4.8 stable x86_64 and embedded game data. Verified the EXE, README and engine notices inside PROJECT-ECHO-Windows.zip by SHA-256 against their originals. All 36 headless suites returned zero, including missing/corrupt saves, backup recovery, combat and Survival, plus nine fresh-process resume checks. Display tests passed separately. The release EXE launched graphically outside the editor and completed all eight chapters and three endings twice via --verify-campaign, once headless and once rendered. This route uses simulated input, controlled aim and direct UI activation. The rendered run averaged 54 FPS over 118 one-second samples. The three samples below 30 FPS were 18, 22 and 29 near transitions to Chapters 02, 06 and 08. Peak working set observed was about 600 MiB. Other local work overlapped parts of this run. Godot selected ANGLE after the Intel driver warning. Rendered Survival checks against the EXE’s embedded pack using the Godot console verified a six-wave accelerated route, both bosses, campaign isolation, rifle clear, death and restart. Reviewed menu and Survival captures. No known blocking failures in these routes. Unsigned build, transition dips, other PCs and long manual play sessions remain limitations.

## Release polish • ECHO identity

Replaced the menu heading with an original drawn ECHO wordmark, set the window title, revised objectives, flashbacks and prompts, and removed slash separators from signs, HUD, chapter results, controls and journals. Existing voiced lines stay matched to the recordings. A source scan found only node paths among remaining spaced strings with slashes. The rendered menu and display checks passed. The isolated headless campaign reached all three endings.

## Release polish • Character, combat and Windows build

Updated facial contours, hair, armour, metal highlights, contact shading and distance-driven movement. A rendered test caught a false sprint blend during walking. Added a speed tolerance and isolated the test camera from desktop mouse motion. Walk, sprint, pickup, aim, shot, recoil and recovery passed after the fix. The new straight-line test measured zero drift in 15 walking and 10 running contact samples. Re-selecting the equipped weapon now preserves reload. All 36 existing headless suites returned zero, plus nine resume runs. Final visual adjustments separated ammo prompts from subtitles and aligned the suit light. Rechecked rendered character frames, menu, Gallery and Survival. ECHO.exe launched graphically and completed the isolated headless campaign including three endings. Intel HD 520 ANGLE starting views sampled 37.9–60 FPS with the embedded game data. These are not sustained combat measurements. Verified both files inside ECHO-Windows.zip by SHA-256. Extended manual play, all movement directions and visual parity with the concept image remain unverified.

## ECHO README

Reorganised the README around the Windows quick start, first shot, controls, spoiler-hidden mission hints, save recovery and developer checks. Verified the artwork link, section anchors, 47 file references, four PowerShell blocks for syntax and Git whitespace. Documentation only. No gameplay tests or export rerun.

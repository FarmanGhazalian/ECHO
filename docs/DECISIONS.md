# PROJECT: ECHO --- Decision Log

Record meaningful approved design and technical decisions here. Do not
record proposals as accepted decisions.

## Facility traversal, 2026-12-31

Use a CharacterBody3D on layer 2 and a SpringArm3D querying world layer 1 so the camera retracts against architecture without hitting the player. A fixed follow distance would clip at walls. Tight corners still need visual review. The shell and suit use original project placeholder primitives with shared materials and one shadowless directional light. No external assets or dependencies added. Routine implementation within Phase 1.

## Security access, 2026-12-31

Use player-only Area3D volumes (mask 2) for forgiving proximity prompts. Aimed ray selection would require more precise camera alignment. Keep volumes separate to avoid ambiguous prompts. The mission owns the power sequence and emits completion independently of future chapter flow. Within Phase 2 scope.

## Facility surfaces

Use one mipmapped atlas, three shadowless local lights and distance fog to limit GPU cost. assets/textures/echo.png was generated for this project with OpenAI image generation on 2026-12-31. No external source artwork or third-party attribution was supplied. Usage subject to applicable OpenAI terms. Other new geometry is project-authored. No renderer change.

## K9 input and hit testing

Preserve R for restart and use F for reload. Fire only while aiming. Use the camera center to find the intended point, then check the weapon path against world layer 1 for obstacles. K9 timing and capacity are inspector properties. The short noise burst is generated locally by project code.

## Reference-inspired facility presentation

Use a close shoulder camera with a lateral clearance ray, shared materials, local shadowless lights and a compact HUD. Retain Compatibility and the existing mission. Reflected highlights are partly painted into surfaces. The map only depicts the perimeter and player heading. The head remains helmeted to preserve character identity.

assets/textures/sector.png generated for ECHO with OpenAI image generation using the user-supplied visual reference. No separate attribution instructions supplied. Usage subject to applicable terms and reference rights. Range shader and added geometry authored in project.

## Articulated responder

User requested a visible human like the reference. Chose a short-haired adult male appearance without changing story identity. Replaced the project-authored placeholder with shaped mesh sections, speed-based stride and two-link limb solvers using native Godot. This avoids adding a rig importer or third-party character dependency. The trade-off is less natural joint deformation than skinned animation. OpenAI image generation produced assets/textures/responder.png for the project from an original description. No separate third-party attribution supplied. Applicable OpenAI terms govern use. Reused sector.png for the back plate.

## S-09 encounter

Use one ranged security unit with 8 m sight, 3.8 m attack range, 1.05 s locked warning and 1.45 s cooldown. Direct pursuit with world ray checks keeps the encounter inexpensive. The player can evade it. Enemy layer 3 (value 4) is included in weapon mask 5. World-only queries use mask 1. A central cylinder represents the damageable chassis. The player can pass its limbs. R restarts the full prototype after defeat. A 0.18 m camera probe protects doorway framing.

OpenAI image generation created assets/textures/sentinel.png for this project from an original description. No third-party attribution supplied. Applicable OpenAI terms govern use. Geometry, effects and synthesized sounds are project-authored.

## Phase 5 presentation

Use a recorded portrait and two short voice cues to keep the player mobile during the opening. Pause simulation for journal reading. The optional research note adds context while the restored access reader delivers the main clue even if the terminal is missed. Identity mismatch is a mystery, not a confirmed identity change.

Original dialogue and prose for ECHO. OpenAI image generation created assets/textures/varga.png. OpenAI Sound generated assets/audio/varga.wav and echo.wav with separate catalog voices. No separate attribution directions supplied. Applicable service terms govern use. No external runtime service.

## Phase 6 • Arrival

Keep the pistol before the security encounter. Save state at milestones and on pause request with one local versioned slot, previous-file fallback and fixed safe spawn points. Rebuild transient patrol and animation states on load. Direct facility tests bypass campaign persistence. Chapter 02 remains coming soon. Shipped a local PCK for the installed Godot 4.8 runtime because matching Windows templates are absent.

OpenAI image generation produced assets/textures/arrival.png from an original brief inspired by the supplied reference. No external artwork bundled or separate attribution instructions supplied. Applicable service terms govern use.

## Phase 7 • Mission reuse

Use Godot Resources for authored route and K9 tuning. Keep gameplay state per instance so a retry cannot mutate shared defaults. Place spawns and safe return points with scene markers. One terminal-to-gate sequence covers both current rooms. Keep Arrival persistence and summary in its session subclass to preserve the existing slot format. Relay exercises the common flow with in-memory retries and stays outside the Windows pack. No new assets or dependencies.

## Phase 8 • The Facility

Keep reading version 1 Arrival saves. Advancing from the summary creates a version 2 checkpoint with the optional Arrival discovery, both enemy health values, cell status and relay progress. Record lift unlock separately from a disabled reader. The reader is also disabled while the sequence is incomplete. Issue full health and a loaded K9 at entry so an unarmed Arrival escape remains viable. Keep the creature encounter for Containment.

Reuse the security controller with a hovering KITE body and an armoured Warden. The distant accelerator is a static image framed by 3D structures to keep the gallery inexpensive. Original PROJECT ECHO art generated with OpenAI image generation (`assets/textures/gallery.png`). OpenAI Sound continued the original Varga and ECHO recordings for `assets/audio/lights.wav` and `promise.wav`. Original dialogue and records. Use governed by applicable service terms. No separate attribution directions supplied. Assets run locally.

## Phase 8 • Containment

Keep both long guns optional and maintain separate magazines. The armory extends the existing loadout and the S-12 uses a fixed cone of seven hitscan rays. The two specimens reuse the patrol and line-of-sight controller at melee range, with jointed bodies and a visible wind-up. Coolant resets to a safe interval on checkpoint return. The ward uses a version 3 slot with separate validation. Arrival and The Facility keep their previous formats. The chapter begins with a replenished K9 and all previously recovered records.

Original PROJECT ECHO environment and specimen textures generated with OpenAI image generation (`assets/textures/ward.png` and `specimen.png`). Original scripts, dialogue and evidence. OpenAI Sound continued the existing fictional voices for `assets/audio/ward.wav` and `bed.wav`. Applicable service terms govern use. No separate attribution directions supplied. The distant tanks use flat art. The active creatures, lighting, weapons and gameplay are 3D and run locally.

## Phase 8 • The Signal

Use a rooftop sky panorama, real 3D antenna and static service structures with a small snow emitter on the Compatibility renderer. Extend the security controller with optional radial and tracking attacks. Existing units retain fixed locks. Freeze combat during decoding. The visual symbols and optional audible key feedback support the same puzzle. Only a correct prefix can persist, so version 4 stores its length. Reuse inventory validation across versions 3 and 4, retain all earlier records, replenish ammo and track issued equipment separately for replay.

OpenAI image generation produced the original mountain panorama (`assets/textures/signal.png`). OpenAI Sound continued the established fictional voices for `assets/audio/air.wav` and `reply4.wav`. PROJECT ECHO dialogue, sky shader, decoder tones and geometry are original. Applicable service terms govern generated assets. No separate attribution directions supplied. All playback and rendering are local.

## Phase 8 • The Lower Sector

Use a stationary articulated boss, one active guard at a time and a textured distant vault behind 3D structures. The heart doubles damage. The HUD countdown and damage calculation share the same danger test. Phase two restores health to at least 65 and gives a short reload window. Version 5 saves boss and guard health, equipment and records. On restore, the player and surviving guard return to fixed positions and the boss starts a fresh warning cycle. A saved attack cannot hit immediately on load. Replay uses the weapons carried into the chapter.

OpenAI image generation produced the original vault vista and anatomy atlas (`assets/textures/lower.png` and `choir.png`). OpenAI Sound continued the fictional Varga and ECHO voices for `assets/audio/deep.wav` and `choir.wav`. PROJECT ECHO dialogue, enemy geometry, animation and synthesized creature sounds are original. Applicable service terms govern generated assets. No separate attribution directions supplied. Runtime remains local.

## Phase 8 • Lost Memories

The three flashbacks use cinematic stills with captions. World projections, playback and the results screen share one texture. Station numbers, image rows and story order differ. Keep their mapping explicit. Pause incoming attacks during playback, allow rereading and preserve confirmed fragments on error. Version 6 saves the confirmed prefix length, verification, lift, guards, inventory and records. The verification screen repeats dispatch’s key fact so missing the optional log cannot block progress. The Custodian uses the existing tracking interval for its shield, leaving a window to evade and fire.

OpenAI image generation produced the original flashback atlas (`assets/textures/recall.png`). OpenAI Sound continued the existing fictional Varga and ECHO voices for `assets/audio/ring.wav` and `transfer.wav`. PROJECT ECHO dialogue, evidence and projection gallery are original. Applicable service terms govern the generated assets. No separate attribution directions supplied. Playback is local.

## Phase 8 • The Core

Keep the ending choice in Chapter 08. The Core introduces the city through Varga, ECHO and two records. Suspend combat during calibration. Store the nine switch states as bits and the three four-position needles as two bits each. Version 7 rejects calibration before grid completion and mismatched link state. Save on disconnect and completion to avoid disk writes on every move. Both elite units extend the local security controller. The armoured drone takes half damage outside charge and recovery. Prism repeats a locked shot after 0.68 seconds.

OpenAI image generation produced the original city panorama (`assets/textures/core.png`). OpenAI Sound continued the fictional voices for `assets/audio/city.wav` and `dream.wav`. PROJECT ECHO dialogue, evidence, reactor mesh assembly and plasma shader are original. Applicable service terms govern generated assets. No separate attribution directions supplied. The panorama supplies distant detail. The reactor, platforms, enemies and combat run locally in 3D.

## Phase 8 • ECHO and Phase 9 ending choices

The requested finale includes the roadmap’s three ending choices. Aegis protects the interface. Its destruction leaves the city intact until the player confirms a decision. The fight reuses the Choir’s attack timing, guard management and hit detection. Add a third phase, crossing lanes and an articulated defence body. Each shield break guarantees at least 65 health.

Version 8 tracks boss and guard health, equipment, records, the current ending and a three-bit discovery mask. Confirming writes the selected ending. Revisit decision reopens the terminal with Aegis defeated. Replay starts the fight with the chapter’s original equipment. Discoveries belong to the current campaign. Neither option requires a new save slot.

OpenAI image generation produced the original three-panel atlas `assets/textures/endings.png`. OpenAI Sound continued the fictional Varga and ECHO voices for `assets/audio/kept.wav` and `vow.wav`. Applicable service terms govern generated assets. No separate attribution directions supplied. Original PROJECT ECHO writing and 3D geometry use existing local armour textures and shaders. Epilogues use illustrated stills and text.

## Phase 10 • Survival Protocol

Use a separate scene with no campaign restore or save calls. Runs are session-only. Limit simultaneous ordinary hostiles to three. Stagger spawns across six pads, preferring the point farthest from the player and active units. Raise health, damage and speed after each three-wave set, with six upgrades and at most eight ordinary spawns per wave. Every third wave replaces the ordinary roster with the Choir or Aegis and at most one active guard. Keep the boss on the opposite half of the deck.

The main menu exposes Survival immediately. Start with all three guns, give brief recovery between waves and allow repeated refills even during a boss fight. Count unpaused time from the first spawn, including recovery. OpenAI image generation produced the original frozen caldera backdrop (`assets/textures/survival.png`). Applicable service terms govern use. No separate attribution directions supplied. The 3D deck, shared snow, lighting and sky shader run locally.

## Phase 11 • Windows release

Use Godot 4.8 stable Windows x86_64 release templates with embedded game data and separate licence notices. Keep generated distribution files in ignored dist/. Keep preferences separate from campaign saves. Group only repeated direct leaf boxes with shared materials after movable parts are reparented. Preserve individual collision shapes. Batching reduces CPU submissions at the expense of coarser culling, especially in Memory. Keep dynamic shadows off. Use local additive quads and a screen-edge gradient without a screen copy in Cinematic mode. Performance mode skips these effects and scales 3D independently of text. The official release template ignored external --script tests, so --verify-campaign invokes a fixed local automated route with its own save path. Require an explicit completion marker in the log.

## ECHO • Character and packaging

Preserve the original human responder, atlas, save directory and voice recordings. Use distance travelled to drive stance and swing, with separate contact durations for walking and running. The new hair, suit details, logo, contact shade and finish shaders are authored in project code. No external character or animation dependency. Use ECHO for the visible title and Windows release. Keep design documents in the repository and distribute the executable with engine licence notices only.

# PROJECT: ECHO --- Development Plan

**Document:** `plan.md`\
**Version:** 1.0\
**Method:** Agile, vertical-slice-first, agentic engineering, small
verified implementation slices.

------------------------------------------------------------------------

## 1. Mission of this plan

Build PROJECT: ECHO as a real, playable Windows 3D game in controlled
increments. The AI agent must not attempt to generate the entire game in
one pass. It must inspect the existing repository, understand the
current state, plan a small slice, implement it, run checks, test the
result, document it, and only then continue.

The first milestone is not an eight-level game. It is one polished,
integrated mission that proves the essential gameplay loop.

## 2. Product roadmap

### Phase 0 --- Repository and environment discovery

**Goal:** Understand the project before changing anything.

Tasks: - Inspect all repository files and current Git status. - Identify
whether a Godot project already exists. - Read `requirements.md`, this
plan, `AGENTS.md`, README, and existing docs. - Identify engine version,
renderer, input map, scene structure, assets, scripts, and current run
errors. - Identify existing work that must be preserved. - Check whether
the project is already configured for Godot 4 and Compatibility
renderer. - Run the project without modifying it, if possible. - Report
the actual baseline, blockers, and recommended next slice.

Deliverable: - `docs/PROJECT_AUDIT.md` with current structure, engine
version, run result, existing systems, risks, and recommended first
slice.

Acceptance: - No project files changed during initial audit unless a
user explicitly approves a repair. - Existing work and backups are
identified. - No assumptions presented as verified facts.

### Phase 1 --- Foundation and playable greybox

**Goal:** A player can move through a small blockout facility.

Tasks: - Create or verify project settings and input actions. - Build a
small test scene with floor, walls, doorway, and simple lighting. -
Create third-person player scene. - Implement movement, gravity, camera
follow, mouse look, collision, and sprint. - Add pause and basic
restart. - Add temporary placeholder models only where needed. - Add
debug controls or debug labels only if useful.

Acceptance: - Player can walk/run and look around. - Player cannot walk
through walls/floor. - Camera does not have severe clipping. - No
continuous errors in the debugger. - Scene runs on target PC; record
measured FPS and resolution.

### Phase 2 --- Interaction and first objective

**Goal:** The player can understand and complete a simple objective.

Tasks: - Implement a reusable interaction system. - Add interaction
detection using an Area3D or raycast. - Add prompt UI
(`E — Interact`). - Add a locked door and a terminal or power switch. -
Add one simple power/access puzzle. - Add objective text and objective
completion event. - Add a basic mission start and mission-complete
state.

Acceptance: - Interaction works only within range and when object is
usable. - Prompt appears/disappears correctly. - Puzzle has clear
feedback. - Door state changes correctly. - Mission objective updates
and completion can be reached.

### Phase 3 --- Combat foundation

**Goal:** One complete weapon loop.

Tasks: - Add pistol scene and weapon data. - Implement equip/hold, aim,
fire, reload, ammo, and cooldown. - Use a raycast/hitscan approach
initially. - Add simple muzzle/impact feedback and placeholder sound. -
Add ammo pickup. - Add HUD for health and ammo. - Prevent firing while
dead or reloading.

Acceptance: - Weapon can be picked up/equipped. - Fire consumes one
round and obeys cooldown. - Reload transfers reserve ammo correctly. -
Empty magazine behaves correctly. - HUD always reflects actual weapon
state. - Collision and damage are applied to the intended target.

### Phase 4 --- First enemy AI

**Goal:** One enemy can detect, approach, attack, take damage, and die.

Tasks: - Create enemy scene and basic health. - Implement a small state
machine: Idle/Patrol, Detect, Chase, Attack, Hit, Dead. - Add
line-of-sight and detection range. - Add attack wind-up, cooldown, and
player damage. - Add death and cleanup. - Add debug state display in
development builds.

Acceptance: - Enemy does not detect through solid walls. - Enemy changes
state predictably. - Enemy cannot attack continuously without
cooldown. - Enemy stops acting after death. - Player can defeat it with
the pistol. - Encounter is playable and reasonably balanced.

### Phase 5 --- First story and evidence

**Goal:** Deliver the first story beat without relying on long
exposition.

Tasks: - Create one audio log or readable terminal record. - Add a
lightweight evidence/journal panel. - Add one radio message or short
intro text. - Connect the clue to the mission objective and ECHO
mystery. - Add subtitle display if dialogue/audio is used.

Acceptance: - Clue can be found and viewed/heard. - Player can close the
clue and resume play. - Story information is readable and relevant. - No
copyrighted dialogue/music/assets are copied.

### Phase 6 --- Vertical slice integration

**Goal:** Combine all systems into one complete short mission.

Recommended slice: **Chapter 01 --- Arrival / The Facility**.

Proposed playable sequence: 1. Main menu. 2. Short arrival introduction
or a simple in-game start. 3. Player enters a small facility corridor.
4. Objective: reach the control room. 5. Player finds a key item or
restores local power. 6. Player opens a secured door. 7. Player finds
the pistol and ammo. 8. One enemy encounter occurs. 9. Player reaches a
terminal and discovers a first ECHO clue. 10. Mission completion screen
appears. 11. Progress is saved and the next chapter is marked as
unlocked or coming soon.

Acceptance: - Complete from new game to mission-complete without editor
intervention. - All systems function together. - Checkpoint/save is
reliable. - No blocking bugs. - Measured performance and known
limitations are recorded. - The user can play the build and provide
feedback.

### Phase 7 --- Production pipeline and content tools

**Goal:** Make adding further chapters repeatable.

Tasks: - Standardise mission scene structure. - Create reusable door,
terminal, pickup, enemy spawn, checkpoint, and exit components. - Store
weapon and mission tuning data in Resources or data files. - Create a
mission configuration pattern. - Document how to add a new level without
duplicating core systems.

Acceptance: - A second small test mission can be assembled using
existing systems. - No need to copy large scripts for every mission. -
Mission objective and transition flow is data-driven where practical.

### Phase 8 --- Campaign chapters

**Goal:** Build the remaining story chapters in small slices.

Suggested order: - Chapter 02: The Facility --- expanded exploration and
more encounters. - Chapter 03: Containment --- containment hazards and
stronger enemy. - Chapter 04: The Signal --- communication and system
puzzle. - Chapter 05: The Lower Sector --- new environment and boss
prototype. - Chapter 06: Lost Memories --- protagonist reveal and
evidence. - Chapter 07: The Core --- central facility and final story
setup. - Chapter 08: ECHO --- final confrontation and ending choice.

For every chapter: 1. Write a one-page mission brief. 2. Define
objective sequence and map route. 3. List required assets and reusable
systems. 4. Greybox the level. 5. Test traversal and combat. 6. Add art,
lighting, audio, clues, and UI. 7. Integrate story beats. 8. Playtest
from mission start to end. 9. Fix bugs and record acceptance evidence.
10. Commit and update progress docs.

Do not start the next chapter while the current chapter has unresolved
critical blockers.

### Phase 9 --- Endings, save, and campaign polish

Tasks: - Implement final choice. - Implement Destroy, Shut Down, and
Merge endings. - Ensure each ending has a clear outcome and
cinematic/text presentation. - Add chapter replay if practical. - Test
saves, checkpoints, new game, continue, and ending unlocks. - Verify no
softlocks in mission transitions.

### Phase 10 --- Survival mode

**Only after story mode is stable.**

Tasks: - Create a separate survival arena scene. - Implement wave
manager. - Define spawn points and spawn limits. - Increase difficulty
in controlled steps. - Add supply drops/ammo pickups. - Add special
encounter at a defined wave interval. - Track wave reached, time
survived, and score. - Add restart and exit flow.

Acceptance: - Waves progress reliably. - Enemy counts remain within
performance budget. - Player can restart or exit. - Story campaign
remains unaffected.

### Phase 11 --- Optimisation, QA, and release

Tasks: - Profile on the target PC. - Reduce expensive lights, shadows,
particles, materials, and geometry. - Check memory and load times. -
Test windowed/fullscreen and common resolutions. - Test keyboard/mouse
input. - Test save corruption/missing save behaviour. - Test every
mission transition. - Export Windows build. - Test exported build
outside the editor. - Add README, controls, credits, licences, known
limitations, and build steps.

Acceptance: - No known critical or high-severity blockers. - Exported
build launches and completes the campaign. - Performance observations
are recorded honestly. - Third-party asset licences are documented.

------------------------------------------------------------------------

## 3. Slice implementation method

Every slice must be small enough to implement, run, and verify in one
focused work cycle.

Use this exact workflow:

### Step A --- Understand

-   Read the relevant requirements and current code.
-   Inspect related scenes and scripts.
-   Identify dependencies and existing patterns.
-   Do not overwrite existing work before understanding it.

### Step B --- Define the slice

Write: - User-visible outcome. - Exact scope. - Files expected to
change. - Dependencies. - Acceptance criteria. - Risks. - Test steps.

A slice should normally introduce one coherent capability, not multiple
unrelated systems.

### Step C --- Plan before coding

-   Present a short implementation plan.
-   Choose the simplest architecture that fits current project patterns.
-   Identify any irreversible or high-impact decision.
-   Ask the user only if approval is needed for a major change or an
    ambiguity that blocks progress.

### Step D --- Implement

-   Change only files needed for the slice.
-   Keep scripts small and responsibilities clear.
-   Reuse existing systems where sensible.
-   Use placeholder assets honestly; do not claim placeholders are final
    art.
-   Avoid adding dependencies unless necessary and approved.
-   Do not silently remove existing features.

### Step E --- Verify

Run the checks available in the environment: - Godot project
parse/import check. - Script parse check. - Scene launch. - Relevant
gameplay test. - Debugger/output review. - Performance observation where
relevant.

If GUI playtesting is unavailable, clearly state that and provide
precise manual test steps. Never claim a test passed if it was not run.

### Step F --- Review

Check: - Does it satisfy acceptance criteria? - Did it break an earlier
slice? - Are signals, node paths, input actions, and resource references
valid? - Are edge cases handled? - Is the feature understandable to the
player?

### Step G --- Document and commit

-   Update `docs/PROGRESS.md`.
-   Update `docs/DECISIONS.md` if a meaningful design decision changed.
-   Update README or controls if user-facing behaviour changed.
-   Make a focused Git commit with a descriptive message, if Git is
    configured and changes are ready.
-   Never force-push, rewrite history, or discard user changes.

### Step H --- Report

Provide: - What was implemented. - Files changed. - How to run it. -
Tests actually performed and results. - Known issues. - Next recommended
slice.

Then stop and wait for user feedback unless the user has explicitly
authorised continued autonomous work.

------------------------------------------------------------------------

## 4. Agentic engineering rules

1.  **Repository first:** inspect before editing.
2.  **No big-bang generation:** do not build the entire game in one
    response or one giant patch.
3.  **Plan → implement → test → review → document:** follow this cycle
    for every slice.
4.  **Small diffs:** keep changes focused and reversible.
5.  **Preserve existing work:** check Git status and make backups before
    risky changes.
6.  **No fabricated success:** report only tests actually run.
7.  **No invented assets:** identify placeholders and asset provenance.
8.  **No licence assumptions:** record source, author, licence, and
    attribution requirements for external assets.
9.  **No silent scope expansion:** suggest improvements, but ask
    approval for major additions.
10. **Use autonomy wisely:** the agent may improve small details, names,
    UX, performance, and code structure when low-risk and consistent
    with the vision.
11. **Human approval for high-impact changes:** story premise,
    engine/renderer, major systems, dependencies, destructive
    operations, and scope increases require approval.
12. **Keep docs current:** progress and decisions must reflect the real
    repository.
13. **Test integration:** a system is not done merely because its script
    exists.
14. **Use the real project:** don't create parallel duplicate scenes or
    a second project without a clear reason.
15. **Explain trade-offs:** if hardware requires simplification, state
    what changed and why.

## 5. Definition of a slice

A slice is a small, independently verifiable increment. Examples: -
Player can walk and run in a greybox room. - Camera follows and rotates
without severe clipping. - One door can be opened with the interaction
key. - One pistol can fire and reload. - One enemy detects and attacks
the player. - One terminal displays a clue. - One mission objective
advances and completes.

Not valid as one slice: - "Build all combat, all enemies, all levels,
all story, all menus, and survival mode."

## 6. Priority system

-   **P0 --- Blocking:** project cannot launch, player cannot move,
    critical crash, lost progress.
-   **P1 --- Required for vertical slice:** movement, camera,
    interaction, one weapon, one enemy, objective, completion.
-   **P2 --- Required for campaign:** more weapons, more enemies,
    journal, checkpoints, chapter transitions, story content.
-   **P3 --- Post-campaign:** survival mode, optional extras, advanced
    settings, cosmetic polish.

## 7. Testing strategy

### Automated / editor checks

-   Parse GDScript and project files.
-   Check missing resources and invalid node paths.
-   Validate data resources where possible.
-   Run project headless if supported by the installed Godot version.
-   Use lightweight tests for weapon ammo, damage, mission state, and
    save serialization where practical.

### Manual gameplay checks

-   Start new game.
-   Move, sprint, turn camera, collide with walls.
-   Interact in range and out of range.
-   Pick up weapon/ammo.
-   Fire, reload, empty magazine.
-   Take damage, defeat enemy, die/restart.
-   Complete puzzle and mission.
-   Save, quit, relaunch, continue.
-   Check pause/settings.
-   Run on target hardware and record FPS/resolution.

### Regression checks

After a shared system changes, retest every earlier feature that depends
on it. A change to player movement requires rechecking camera,
interaction distance, weapon aiming, enemy detection, and level
traversal as applicable.

## 8. Suggested initial sprint

**Sprint 0 --- Audit** - Inspect repo, engine version, Git status,
existing files. - Produce project audit.

**Sprint 1 --- Greybox movement** - Minimal test level. - Third-person
player. - Camera, walk, sprint, collision. - Verify on target PC.

**Sprint 2 --- Interaction** - Interaction system. - Door and
terminal. - Prompt and objective update.

**Sprint 3 --- Combat** - Pistol, ammo, reload, HUD. - One test target.

**Sprint 4 --- Enemy** - One enemy AI. - Detection, chase, attack,
damage, death.

**Sprint 5 --- Story beat and mission flow** - One clue. - Objective
chain. - Mission completion and save/checkpoint.

**Sprint 6 --- Vertical slice polish** - Combine and playtest the
complete Chapter 01. - Fix performance and usability issues.

Only after Sprint 6 is accepted should the agent begin the next campaign
chapter.

## 9. Progress tracking template

For each slice, append to `docs/PROGRESS.md`:

``` text
## Slice: [name]
Status: Planned / In progress / Blocked / Verified
Goal:
Files changed:
Implementation:
Tests run:
Test results:
Known issues:
Performance notes:
Next slice:
```

## 10. Decision log template

Append to `docs/DECISIONS.md`:

``` text
## Decision: [short title]
Date:
Context:
Options considered:
Decision:
Reason:
Trade-offs:
Approval: Not required / User approved
```

## 11. Release gates

Do not advance past each gate until its acceptance criteria are met:

-   **Gate A:** project opens and baseline is understood.
-   **Gate B:** player movement and camera are playable.
-   **Gate C:** interaction and one objective work.
-   **Gate D:** one weapon and one enemy work together.
-   **Gate E:** Chapter 01 vertical slice is playable end-to-end.
-   **Gate F:** campaign chapters are complete and integrated.
-   **Gate G:** endings and save system are verified.
-   **Gate H:** survival mode is verified, if included.
-   **Gate I:** exported Windows build is tested.

## 12. First instruction to the coding agent

Start with Phase 0 only. Inspect the repository and report the actual
state. Do not immediately generate the full game. If the repository is
empty, propose the smallest safe Godot project foundation and wait for
confirmation before creating large amounts of content. If the repository
already contains work, preserve it and build on the existing structure.

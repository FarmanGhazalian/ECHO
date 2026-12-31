# PROJECT: ECHO

Open project.godot in Godot 4.8 stable and press F5. The current prototype starts inside the ECHO-9 greybox.

Walk with WASD, hold Shift to sprint and move the mouse to orbit. Esc toggles pause and releases the pointer. R resets the scene even while paused. Camera sensitivity and invert Y are inspector properties on Player/Pivot.

For a manual check, walk through the illuminated opening, sprint to the far wall, orbit against the wall and inspect the corners. Pause, resume and restart. The suit is a rigid placeholder.

From the repository root run the Godot console executable with `--headless --import`, then `--headless --fixed-fps 60 --script tests/traversal.gd`. Omit --headless and --fixed-fps 60 for the rendered mouse test.

## Security access

Go through the lit opening. Approach the POWER panel left of the security door and press E. Move to the door, press E again and walk through. The completion message ends this prototype. Press R to replay.
Walk forward to the K9 on the right and press E to equip.

## K9 range

Hold right mouse to aim and click left mouse to fire. F reloads. Press E at the ammo box with the pistol equipped. The orange range plate to the right takes four hits. Run --script tests/combat.gd for the scripted combat check.

Press Esc for the control guide. The upper-right map shows your heading and the facility perimeter. The bottom-left blue bar shows health. Restore power at the blue-lit console to the left of the circular door.

The armored responder walks with WASD and sprints with Shift. Equip the K9 with E, hold right mouse and click left to fire. Run --fixed-fps 60 --script tests/responder.gd for pose checks and five gameplay frames under .godot/.

## S-09 security patrol

Collect the K9 before entering the second room. Watch the left side. When the red beam locks on, sidestep at least a metre or get behind the partition. Five pistol hits to the main body destroy the unit. Four direct blasts defeat you. Press R to retry. You can also evade the robot and complete the access objective.

Run --script tests/security.gd to exercise both outcomes. Toggle debug_state on Sentinel in a debug build for state and range labels.

## Phase 5 • Evidence

Listen to the opening transmission and approach the portrait terminal to the left of the first doorway. E recovers the optional log. Restore power to retrieve the second record. J opens the journal, arrows cycle entries and J or Esc resumes. Reading pauses combat and radio playback. Restarting clears the journal. Run --script tests/story.gd to check the story flow.

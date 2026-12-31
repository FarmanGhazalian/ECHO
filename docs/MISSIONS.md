# Building a mission in Godot 4.8

Open `tests/relay.tscn` and press F6 to play the example. Walk forward to the K9 and press E. Use E at the left console, then at the middle reader. Cross the gate to return to the menu. R retries and Esc leaves. F5 still launches the campaign.

## Assemble a room

1. Save a copy of the drill scene under `scenes/missions/` and a copy of `data/missions/relay.tres` under a new name. Assign the new resource to **Access → Route** before editing it. Keep test-only rooms under `tests/`, which the Windows preset excludes.
2. Keep a Node3D root with `scripts/mission/mission.gd`. Build a lit room with solid floors and walls. Keep the following direct child names. Move whole instances or use Godot's Editable Children for individual placement.
3. Set the route title, three objectives, completion text, terminal label, interaction prompts, locked hint and opening duration. Choose a destination scene outside the tests folder for a playable build. The exit changes scenes immediately, so put lasting results in the destination.
4. Place the checkpoint on clear ground and confirm that the reader and console can be approached separately. Play from spawn, retry before and after the console, then cross the exit. Check the locked reader before activating the console.

| Child | Setup |
| --- | --- |
| Player | Instance `scenes/player/player.tscn` facing local −Z. Leave space behind the camera. |
| Loadout | Instance `scenes/weapons/loadout.tscn`. Position Pickup, Ammo and Target, then align any decorative stands. |
| Access | Instance `scenes/missions/access.tscn`. Its door sits 9 m along local −Z and the exit 10.6 m along −Z. Keep the exit behind the door. Assign optional door and wall materials. |
| EnemySpawn | Optional Marker3D with `scripts/mission/enemy_spawn.gd`. Set detection range. The default Sentinel spawns as a sibling and expects Player and Access. |
| Checkpoint | Optional Marker3D with `scripts/mission/checkpoint.gd`. Add paths relative to the marker to **Milestones**, such as `../Access/Power`. Each source must emit `used`. Include the marker for automatic retry on defeat. |

## Shared systems and limits

The current route supports one terminal, one reader, one sliding gate and one exit. Access handles prompts, unlocking and completion. Loadout handles equipping, ammunition and firing. Their reusable parts live in `scenes/components/`. The door's travel vector is local to its parent. Player-only trigger volumes use collision mask 2. Edit `data/weapons/k9.tres` for shared weapon tuning. Check existing saves before reducing ammo limits.

The drill reloads on early retry. After a milestone it restores position and health while keeping world changes in memory. Arrival uses `scripts/session.gd` with EntryCheckpoint and SectorCheckpoint, a blank destination and its own summary. Adding a campaign chapter also requires story and menu wiring, chapter-aware saves and a compatibility test for existing Arrival slots.

Run `godot --headless --fixed-fps 60 --script tests/relay.gd` from the project root to check the reference room. Use the Godot console executable path if needed. The input timings follow that room's layout.

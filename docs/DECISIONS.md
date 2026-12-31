# PROJECT: ECHO --- Decision Log

Record meaningful approved design and technical decisions here. Do not
record proposals as accepted decisions.

## Facility traversal, 2026-12-31

Use a CharacterBody3D on layer 2 and a SpringArm3D querying world layer 1 so the camera retracts against architecture without hitting the player. A fixed follow distance would clip at walls. Tight corners still need visual review. The shell and suit use original project placeholder primitives with shared materials and one shadowless directional light. No external assets or dependencies added. Routine implementation within Phase 1.

## Security access, 2026-12-31

Use player-only Area3D volumes (mask 2) for forgiving proximity prompts. Aimed ray selection would require more precise camera alignment. Keep volumes separate to avoid ambiguous prompts. The mission owns the power sequence and emits completion independently of future chapter flow. Within Phase 2 scope.

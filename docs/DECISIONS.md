# PROJECT: ECHO --- Decision Log

Record meaningful approved design and technical decisions here. Do not
record proposals as accepted decisions.

## Facility traversal, 2026-12-31

Use a CharacterBody3D on layer 2 and a SpringArm3D querying world layer 1 so the camera retracts against architecture without hitting the player. A fixed follow distance would clip at walls. Tight corners still need visual review. The shell and suit use original project placeholder primitives with shared materials and one shadowless directional light. No external assets or dependencies added. Routine implementation within Phase 1.

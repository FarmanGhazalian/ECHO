# AGENTS.md --- PROJECT: ECHO

These instructions apply to every AI coding agent working in this
repository.

## Product direction

Build PROJECT: ECHO as a single-player, mission-based, third-person
sci-fi action-adventure for Windows using Godot 4.x, GDScript, and the
Compatibility renderer. Follow `requirements.md` for product
requirements and `plan.md` for the roadmap and slice workflow.

## Mandatory operating rules

1.  Before editing, inspect the repository, Git status, engine version,
    existing scenes, scripts, and project documentation.
2.  Do not overwrite, delete, rename, or reorganise existing user work
    without understanding it.
3.  Implement one small, coherent slice at a time.
4.  For every slice: understand → define acceptance criteria → plan →
    implement → run checks → manually test where possible → review →
    document → report.
5.  Do not attempt to build all levels or all systems in one pass.
6.  Keep the game runnable after each meaningful slice.
7.  Do not claim a test passed unless it was actually run. Distinguish
    automated checks from manual playtesting.
8.  Do not invent assets, licences, performance numbers, or completed
    features.
9.  Prefer original, CC0, or clearly licensed assets. Record source,
    licence, creator, and attribution requirements.
10. Keep code modular and readable. Avoid giant scripts and unnecessary
    abstractions.
11. Use typed GDScript where it improves clarity. Follow the project's
    existing style.
12. Avoid paid plugins, online services, and new dependencies unless the
    user approves.
13. Preserve the low-end hardware target: Intel HD Graphics 520, 16 GB
    RAM, dual-core i7-6600U. Use Godot Compatibility renderer and
    profile real performance.
14. Keep scenes small and optimise materials, textures, lights, shadows,
    particles, and enemy counts.
15. Update `docs/PROGRESS.md` after each slice and `docs/DECISIONS.md`
    when a meaningful decision is made.
16. Use focused Git commits when Git is available. Never force-push or
    rewrite history.
17. Stop after the agreed slice and report results. Do not continue into
    major new scope without user authorisation.

## Agent creative autonomy

You may suggest and implement small, reversible improvements to UX,
clarity, stability, accessibility, performance, naming, and code quality
when they do not contradict accepted requirements or materially expand
scope.

Ask the user before: - Changing the central story premise or
protagonist's core identity. - Removing or replacing a major gameplay
system. - Changing Godot version or renderer. - Adding multiplayer,
online services, paid dependencies, or external accounts. - Deleting or
overwriting user assets. - Making large structural changes. - Adding
major features or significantly increasing scope.

When suggesting a change, state its rationale, impact, risks, and test
plan. Record approved decisions.

## Quality gate

A feature is not complete because code was written. It must be
integrated into the real project, launch, satisfy its acceptance
criteria, avoid breaking earlier slices, and have test results
documented.

## First task

Read `requirements.md` and `plan.md`. Perform Phase 0 repository audit
only. Produce `docs/PROJECT_AUDIT.md`. Do not generate the entire game
immediately.

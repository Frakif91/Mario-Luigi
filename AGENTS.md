# Repository Guidelines

## Project Overview
**Mario & Luigi: Hotel Mania** is a fan game developed in **Godot 4.7.1** using the **GL Compatibility** renderer. It features a mix of overworld exploration and turn-based RPG combat, heavily inspired by the *Mario & Luigi* series. The game uses a "2D-in-3D" visual style where 2D sprites are rendered in 3D space.

## Project Structure & Module Organization
- **`.\Godot\Scripts\`**: Core battle system logic. `game.gd` is the battle root controller; `TurnManager.gd` handles the combat queue.
- **`.\Godot\Scripts\OverWorld\`**: Movement logic for Mario and Luigi, including the "leash" system where Luigi follows Mario's physical trail.
- **`.\Godot\Scripts\Enemies\`**: Enemy behavior subclasses and `.tres` stat resources.
- **`.\Godot\Scripts\Utility\`**: Shared infrastructure including `globals.gd` (autoloaded as `Globals`), camera systems, and save data models.
- **`.\Godot\Scene\`**: Main playable environments like `title.tscn`, `overworld_test.tscn`, and `battle_scene.tscn`.
- **`.\Godot\Nodes\`**: Reusable prefab scenes (HP bars, transitions, characters).

## Build, Test, and Development Commands
The project is managed primarily through the Godot Editor.
- **Run Game**: Press `F5` (Main scene: `res://Godot/Scene/title.tscn`).
- **Test Battle**: Open `battle_scene.tscn` and press `F6`.
- **Debug Mode**: Set `is_debug = true` in the `battle_scene.tscn` inspector to enable test bindings (`Test2`–`Test9`).
- **Local Multiplayer**: Godot is configured to launch two windows (host/client) for multiplayer testing on port `9999`.

## Coding Style & Naming Conventions
- **Language**: **GDScript** exclusively. Avoid introducing C# dependencies.
- **Naming**:
    - `PascalCase` for filenames (`MarioOverworld.gd`), `class_name`, and Autoloads.
    - `snake_case` for variables and functions.
    - `SCREAMING_SNAKE` for constants.
    - `PascalCase` keys for Enums.
- **Typing**: Prefer **static typing** (`var hp: int = 10`) for all new code.
- **Indentation**: Primarily **Tabs**. Always match the existing indentation of the file you are editing.
- **Comments**: English or French is acceptable. Do not use machine translation for existing comments.
- **Restrictions**: **No emojis** in code, comments, or scene nodes.

## Testing & Debugging
- **Debug HUD**: Use `Debugger.add_text("tag", "value")` and `Debugger.modify_text("tag", "new_value")` for live on-screen feedback instead of standard prints.
- **Physics Debug**: `DebugDraw3D` is available for drawing spheres/lines in 3D space.

## Commit & Pull Request Guidelines
- **Branching**: Branch off `main` with prefix `fix/` or `feat/`.
- **Commits**: Use **imperative mood** (e.g., "Add Hammer animation") and reference issue numbers (`#123`).
- **PRs**: Keep PRs focused on a single concern. Avoid wholesale reformatting of files. Self-review your diff on GitHub before requesting a formal review.

# PIXEL ORBIT: REBORN

Android-first top-down space action RPG built with Godot 4.

## Architecture
- `scenes/reborn.tscn`: playable vertical-slice entry scene.
- `scripts/reborn/game.gd`: world composition, camera, HUD and run loop.
- `scripts/reborn/player.gd`: movement, mixed auto/manual firing and dash.
- `scripts/reborn/enemy.gd`: enemy pursuit and health.
- `scripts/reborn/projectile.gd`: projectile collision and damage.
- `scripts/reborn/arena.gd`: enemy spawning and encounter signals.
- Existing `GameState` and `SaveManager` autoloads remain for progression.

## Controls
Keyboard: WASD/arrows, Space to fire, Shift to dash.
Touch: on-screen AUTO/FIRE/DASH buttons. Virtual movement stick is next milestone.

## Build
GitHub Actions exports a debug APK and uploads it as an artifact.
Cloud saves are designed behind a provider interface; remote sync requires a configured backend and credentials. Local save remains the safe fallback until that is configured.

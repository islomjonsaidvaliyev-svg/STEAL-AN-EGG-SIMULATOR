# STEAL-AN-EGG-SIMULATOR

A Roblox egg-collection simulator starter project built with Luau and Rojo.

## Current foundation
- Detailed procedural 3D simulator map with six glass-and-metal player bases
- Floating themed world islands with terrain, trees, rocks, paths and portals
- Neon-trimmed central hub, detailed egg conveyor, nest and arena
- Detailed treadmill decks, rollers and seven framed speed gates
- Future lighting, soft shadows, atmosphere, bloom and sun rays
- Central egg conveyor, egg nest, and 1v1 arena
- Six treadmill tiers and seven speed/trail gates
- Ten unlockable world zones
- Server-authoritative player stats and remote events
- Client HUD generated in code

## Requirements
- Roblox Studio
- Rojo 7.x (recommended for syncing this source tree)

## Install
1. Install Rojo 7.x and the Roblox Studio Rojo plugin.
2. Open this repository folder in a terminal.
3. Run `rojo serve default.project.json`.
4. In Roblox Studio, connect the Rojo plugin to the local server.
5. Publish a private test experience from Roblox Studio.
6. In **Game Settings → Security**, enable **Enable Studio Access to API Services** for that test experience.
7. Press Play to test the current foundation.

You can also copy the scripts from `src` into the matching Roblox Studio services manually.

## Important
This is a development foundation, not a finished/published game. Test in Roblox Studio, review game balance, and configure DataStore access in a published test experience before release. Player stats and hatched robot rarities are saved with DataStore. DataStore loading/saving must be tested in a published test experience with **Enable Studio Access to API Services** enabled. If a load request fails, saving is disabled for that session to avoid overwriting existing saved data.

## Android play
This is a Roblox experience, not a standalone Android application. Publish the experience to Roblox, then open it from the Roblox Android app. A Roblox experience cannot be packaged as an independent APK through this project.

## Project layout
- `src/ReplicatedStorage/Shared` — shared configuration
- `src/ServerScriptService` — server bootstrap and map builder
- `src/StarterPlayer/StarterPlayerScripts` — client HUD

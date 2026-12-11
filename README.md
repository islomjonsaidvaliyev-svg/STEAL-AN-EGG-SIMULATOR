# STEAL-AN-EGG-SIMULATOR

A Roblox egg-collection simulator starter project built with Luau and Rojo.

## Current foundation
- Procedural, symmetrical simulator map with six player plots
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
5. Press Play to test the current foundation.

You can also copy the scripts from `src` into the matching Roblox Studio services manually.

## Important
This is a development foundation, not a finished/published game. Test in Roblox Studio, review game balance, and configure DataStore access in a published test experience before release. Data persistence should only be tested with **Enable Studio Access to API Services** enabled in a separate test universe.

## Project layout
- `src/ReplicatedStorage/Shared` — shared configuration
- `src/ServerScriptService` — server bootstrap and map builder
- `src/StarterPlayer/StarterPlayerScripts` — client HUD

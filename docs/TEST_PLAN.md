# Manual test plan (target ThinkPad T480 / Ubuntu / UHD 620)

Close unnecessary applications before testing. Use Compatibility rendering and 1152×648 viewport. These are not benchmark results.

1. Import project, launch F5, verify no errors in Output / Debugger. Capture screenshot.
2. Accelerate, brake to stop, reverse and steer; confirm chase and first-person cameras work. Drive onto a building wall; verify condition loss and slowing. R returns to the start.
3. Follow first gold ring at (0,-64) and second at (128,-64). Confirm pickup, delivery, credits and job count. Start next job with M. Let a mission expire and retry.
4. Earn 450 credits, open G, buy second bike. Close/reopen game; verify credits and bike ownership persist. Ensure save files remain local.
5. Toggle rain/night/audio. Compare frame time and speed. Stop at central junction and refill fuel/condition. Test time trial T twice, confirm personal best ghost.
6. Drive across chunk boundaries in each direction, then to the edge. Confirm no missing collision or falling through ground. Check camera against nearby walls.
7. Use two Linux machines on same trusted Wi-Fi; host J on one, `hostname -I` to identify local IP, join on other. Verify riders appear, disconnect, reconnect. Do not expose UDP 24789 to the public internet. LAN is experimental.
8. Install export templates, test desktop build. Export and serve web via local HTTP, test on browser and phone (landscape); verify touch steering plus throttle, storage persistence, audio opt-in, no missing JSON. Native LAN should be disabled in web builds.
9. Record FPS and memory, especially when changing chunks. Target 30 FPS; lower rendering resolution if needed. Report hardware, engine version, steps, expected/actual behavior, logs and screenshot.

## Safe mod format

Copy a JSON array shaped like `data/missions.json` to `user://missions.json` (Godot menu Project > Open User Data Folder). Each pickup/drop is `[x,z]`, multiples of 64, between -256 and 256. Values are validated and capped. No code execution or download of mods occurs.

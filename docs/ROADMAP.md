# Release gates — v0.2.1 alpha

| Phase | Delivered in this package | Remaining gate |
|---|---|---|
| Foundation | Native Godot project, GPL licence, code structure | Public repo access, import on target hardware |
| 3D riding | Arcade physics, steering, braking/reverse, two cameras, collision | Ride feel, camera clipping, frame-time profiling |
| City | 9×9 fictional grid, stream 3×3 cells, district names, original wada gate, shops | Real OSM geometry import, elevation, landmarks, legal map attribution |
| Living city | 16 vehicle loops, weather toggles, rain overlay, night lighting, audio | Traffic rules/AI, pedestrians, festivals, richer sound |
| Gameplay | Eight deliveries, four bikes, fuel/condition, local credits/saves | Balancing, career, multilingual UI, more missions |
| Online | Local personal best ghost, mission mods, experimental native LAN pose sharing | Two-computer testing, interpolation, shared missions; public servers not required |
| QA | Python unit test, Godot smoke-test script, manual test plan | Actual engine run, desktop/web performance, accessibility and mobile testing |
| Launch | Linux/Web export presets, packaging scripts | Matching export templates, successful builds, public itch.io upload |
| Monetization | Privacy-first no-ad game, roadmap | Playtest demand; sponsor/donation or approved ads, privacy disclosures and compliance |
| Expansion | Deterministic chunk and mission structure | Additional city data, optimized assets, contributors |

None of the untested engine features are certified to run. Do not mark an item complete until its gate passes. Do not introduce paid dependencies or subscriptions. Scope prioritizes a reliable web/desktop vertical slice instead of a photorealistic whole-city recreation. Native LAN is a convenience, not internet-scale multiplayer.

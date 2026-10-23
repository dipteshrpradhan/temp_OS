# THELKA OS — itch.io Game Compatibility Candidates

**Owner:** Person B — Gaming Graphics & Compatibility Lead  
**Purpose:** Identify small indie games for graphics compatibility and performance testing.  
**Status:** Candidate list only; build availability, download sizes, graphics APIs, and compatibility must be verified before testing.

## Candidate Games

| Game | itch.io Link | Initial Testing Focus |
|---|---|---|
| Friday Night Funkin' | https://ninja-muffin24.itch.io/funkin | 2D rendering, input timing, audio, stability |
| HoloCure | https://kay-yu.itch.io/holocure | Rendering effects, many objects, performance |
| Voices of the Void | https://mrdrnose.itch.io/votv | 3D rendering, performance, stability |
| Serenitrove | https://alfredncy.itch.io/serenitrove | Build availability and graphics API investigation |
| DELTARUNE | https://tobyfox.itch.io/deltarune | 2D rendering, audio, runtime dependencies |
| Breadwinner | https://mithikagames.itch.io/breadwinner | Build availability and graphics API investigation |
| SEVER | https://mehozavr.itch.io/sever | Build availability and graphics API investigation |

## Build Classification

Classify each candidate based on the downloads actually offered on its itch.io page:

- **Native Linux:** Potentially suitable for native Linux graphics-stack testing.
- **Windows-only:** Potential candidate for later Wine/Proton testing, once that environment is ready.
- **Both:** Record the available builds separately.
- **Unverified:** Do not assume compatibility or download availability.

## Test Procedure

For each selected game, record:

1. Game version, source page, build type, and download size.
2. Operating system, kernel, GPU model, and driver version when testing becomes possible.
3. Graphics API evidence, distinguishing the game's actual API from APIs merely available on the system.
4. Launch result, rendering correctness, audio/input behavior, and relevant error logs.
5. Resolution, graphics settings, test scene, duration, FPS, and frame-time observations where measurable.
6. Final result: **Pass, Fail, Blocked, or Inconclusive**.

## Safety and Scope

- Prefer small, free builds from the developer's official itch.io page.
- Review download details and archive contents before execution.
- Do not run unknown scripts as root or enter Steam credentials on the experimental OS.
- Do not claim native GPU compatibility based on WSL or a VM test alone.
- Record unknowns honestly; do not infer the graphics API from visual style or graphics features.

**Next action:** Verify Linux/Windows build availability and download size for each candidate. Select the first game only after reviewing those details. No game has been declared compatible with THELKA OS yet.

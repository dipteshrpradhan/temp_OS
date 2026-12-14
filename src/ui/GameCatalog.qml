import QtQuick

pragma Singleton

QtObject {
    readonly property var catalog: [
        {
            "id": "cyber-arena",
            "title": "Cyber Arena: Overdrive",
            "developer": "Arena Studios",
            "genre": "Action / Cyberpunk",
            "bannerColor": "#00F0FF",
            "accentColor": "#005577",
            "posterArt": "assets/art/cyber-arena-poster.png",
            "heroArt": "assets/art/cyber-arena-hero.png",
            "summary": "High-octane neon combat in an obsidian metropolis. Outmaneuver rogue corporate security syndicates with cutting-edge cybernetics.",
            "playtime": "14 hrs",
            "executable": "/usr/bin/true"
        },
        {
            "id": "shadow-protocol",
            "title": "Shadow Protocol",
            "developer": "Ghostworks",
            "genre": "Tactical Stealth",
            "bannerColor": "#9D4EDD",
            "accentColor": "#3C096C",
            "posterArt": "assets/art/shadow-protocol-poster.png",
            "heroArt": "assets/art/shadow-protocol-hero.png",
            "summary": "Infiltrate rogue orbital defense grids in zero gravity. Hack telemetry arrays and execute silent takedowns without raising station alarms.",
            "playtime": "22 hrs",
            "executable": "/usr/bin/true"
        },
        {
            "id": "solar-drift",
            "title": "Solar Drift",
            "developer": "Hyperion Labs",
            "genre": "Sci-Fi Racing",
            "bannerColor": "#FF007F",
            "accentColor": "#7209B7",
            "posterArt": "assets/art/solar-drift-poster.png",
            "heroArt": "assets/art/solar-drift-hero.png",
            "summary": "Anti-gravity hyper-speed racing across dying stars. Harness solar flares and slipstream dynamics at Mach 4.",
            "playtime": "8 hrs",
            "executable": "/usr/bin/true"
        },
        {
            "id": "void-runner",
            "title": "Void Runner",
            "developer": "Null Sector",
            "genre": "Roguelike Platformer",
            "bannerColor": "#39FF14",
            "accentColor": "#0A5C0A",
            "posterArt": "assets/art/void-runner-poster.png",
            "heroArt": "assets/art/void-runner-hero.png",
            "summary": "Descend into shifting subterranean labyrinth cores. Master precision quantum grappling to escape systemic collapse.",
            "playtime": "41 hrs",
            "executable": "/usr/bin/true"
        },
        {
            "id": "terminal-velocity",
            "title": "Terminal Velocity",
            "developer": "Apex Flight Dynamics",
            "genre": "Combat Simulator",
            "bannerColor": "#FFB703",
            "accentColor": "#FB8500",
            "posterArt": "assets/art/terminal-velocity-poster.png",
            "heroArt": "assets/art/terminal-velocity-hero.png",
            "summary": "Atmospheric dogfights above scorched post-collapse continents. Engage enemy squadrons with hyper-kinetic railguns and vector thrust.",
            "playtime": "19 hrs",
            "executable": "/usr/bin/true"
        }
    ]
}

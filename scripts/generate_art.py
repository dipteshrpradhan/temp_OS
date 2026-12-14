#!/usr/bin/env python3
"""
generate_art.py - Generates stylized high-resolution game cover and hero artworks
for the ARENA OS UI Shell catalog.
"""

from PIL import Image, ImageDraw, ImageFilter, ImageFont
import math
from pathlib import Path

ART_DIR = Path(__file__).resolve().parent.parent / "src" / "ui" / "assets" / "art"
ART_DIR.mkdir(parents=True, exist_ok=True)

GAMES = [
    {
        "id": "cyber-arena",
        "title": "CYBER ARENA",
        "subtitle": "OVERDRIVE",
        "genre": "ACTION / CYBERPUNK",
        "colors": [(6, 12, 28), (0, 180, 255), (0, 240, 255), (120, 250, 255)],
        "motif": "grid_city"
    },
    {
        "id": "shadow-protocol",
        "title": "SHADOW PROTOCOL",
        "subtitle": "ZERO HORIZON",
        "genre": "TACTICAL STEALTH",
        "colors": [(10, 4, 22), (123, 44, 191), (157, 78, 221), (224, 170, 255)],
        "motif": "orbital_radar"
    },
    {
        "id": "solar-drift",
        "title": "SOLAR DRIFT",
        "subtitle": "VELOCITY 9",
        "genre": "ANTI-GRAV RACING",
        "colors": [(24, 4, 16), (255, 0, 127), (255, 84, 166), (255, 182, 222)],
        "motif": "speed_lines"
    },
    {
        "id": "void-runner",
        "title": "VOID RUNNER",
        "subtitle": "ABYSS LABYRINTH",
        "genre": "ROGUELIKE",
        "colors": [(4, 18, 8), (57, 255, 20), (100, 255, 80), (180, 255, 170)],
        "motif": "digital_matrix"
    },
    {
        "id": "terminal-velocity",
        "title": "TERMINAL VELOCITY",
        "subtitle": "APEX COMBAT",
        "genre": "AIR COMBAT SIM",
        "colors": [(24, 14, 2), (255, 183, 3), (251, 133, 0), (255, 215, 110)],
        "motif": "targeting_hud"
    }
]

def create_poster(game, width=600, height=900):
    """Generates 600x900 portrait poster art."""
    bg_dark, primary_color, accent_color, highlight = game["colors"]
    img = Image.new("RGBA", (width, height), bg_dark + (255,))
    draw = ImageDraw.Draw(img)

    # 1. Atmospheric Radial Glow
    glow = Image.new("RGBA", (width, height), (0, 0, 0, 0))
    glow_draw = ImageDraw.Draw(glow)
    cx, cy = width // 2, int(height * 0.42)
    radius = int(width * 0.75)
    for r in range(radius, 0, -12):
        alpha = int(90 * (1.0 - (r / radius) ** 1.8))
        glow_draw.ellipse([cx - r, cy - r, cx + r, cy + r], fill=primary_color + (alpha,))
    glow = glow.filter(ImageFilter.GaussianBlur(35))
    img.alpha_composite(glow)

    # Re-obtain draw after composite
    draw = ImageDraw.Draw(img)

    # 2. Geometric Motif
    motif = game["motif"]
    if motif == "grid_city":
        # Perspective Grid & Neon Towers
        horizon = int(height * 0.55)
        for x in range(-200, width + 400, 45):
            draw.line([(width // 2, horizon - 80), (x, height)], fill=primary_color + (70,), width=2)
        for y in range(horizon, height, 35):
            draw.line([(0, y), (width, y)], fill=accent_color + (80,), width=2)
        # Monolithic towers
        towers = [(80, 260, 160), (200, 360, 290), (320, 310, 410), (440, 280, 520)]
        for tx, th, rgt in towers:
            draw.rectangle([tx, horizon - th, rgt, horizon], fill=(12, 18, 32, 220), outline=accent_color + (200,), width=2)
            # Glowing windows
            for wy in range(horizon - th + 25, horizon - 20, 30):
                draw.line([(tx + 12, wy), (rgt - 12, wy)], fill=highlight + (160,), width=2)

    elif motif == "orbital_radar":
        # Concentric Radar rings & orbital arcs
        cx, cy = width // 2, int(height * 0.4)
        for r in [90, 170, 250, 330]:
            draw.ellipse([cx - r, cy - r, cx + r, cy + r], outline=primary_color + (120,), width=2)
        draw.line([(cx - 360, cy), (cx + 360, cy)], fill=primary_color + (90,), width=1)
        draw.line([(cx, cy - 360), (cx, cy + 360)], fill=primary_color + (90,), width=1)
        # Orbital satellites / blips
        draw.ellipse([cx + 120, cy - 120, cx + 138, cy - 102], fill=accent_color + (240,), outline=highlight, width=2)
        draw.ellipse([cx - 170, cy + 80, cx - 156, cy + 94], fill=accent_color + (240,), outline=highlight, width=2)

    elif motif == "speed_lines":
        # Dynamic angled hyper-speed lines
        for i in range(-100, width + 200, 32):
            draw.line([(i, 0), (i - 180, height)], fill=primary_color + (85,), width=3)
        # Speed chevron
        ch_cy = int(height * 0.4)
        draw.polygon([(width // 2 - 140, ch_cy - 100), (width // 2 + 100, ch_cy), (width // 2 - 140, ch_cy + 100)],
                     outline=accent_color + (220,), fill=bg_dark + (140,))

    elif motif == "digital_matrix":
        # Labyrinth circuit lines & core nodes
        for row in range(120, height - 160, 48):
            draw.line([(60, row), (width - 60, row)], fill=primary_color + (60,), width=1)
        # Core diamond
        cx, cy = width // 2, int(height * 0.42)
        size = 140
        draw.polygon([(cx, cy - size), (cx + size, cy), (cx, cy + size), (cx - size, cy)],
                     outline=accent_color + (230,), fill=bg_dark + (180,))
        draw.polygon([(cx, cy - size//2), (cx + size//2, cy), (cx, cy + size//2), (cx - size//2, cy)],
                     outline=highlight + (255,), fill=primary_color + (120,))

    elif motif == "targeting_hud":
        # Flight combat reticle HUD
        cx, cy = width // 2, int(height * 0.42)
        draw.rectangle([cx - 150, cy - 150, cx + 150, cy + 150], outline=primary_color + (160,), width=2)
        draw.ellipse([cx - 110, cy - 110, cx + 110, cy + 110], outline=accent_color + (200,), width=2)
        # Wing brackets
        draw.line([(cx - 240, cy), (cx - 150, cy)], fill=highlight + (220,), width=3)
        draw.line([(cx + 150, cy), (cx + 240, cy)], fill=highlight + (220,), width=3)

    # 3. Bottom Gradient Shadow (for typography legibility)
    vignette = Image.new("RGBA", (width, height), (0, 0, 0, 0))
    vig_draw = ImageDraw.Draw(vignette)
    for y in range(int(height * 0.5), height):
        progress = (y - height * 0.5) / (height * 0.5)
        alpha = int(245 * (progress ** 1.3))
        vig_draw.line([(0, y), (width, y)], fill=(6, 8, 12, alpha))
    img.alpha_composite(vignette)
    draw = ImageDraw.Draw(img)

    # 4. Typography Elements
    # Decorative Top Badge
    draw.rectangle([40, 40, width - 40, 42], fill=primary_color + (180,))
    draw.text((45, 52), game["genre"], fill=primary_color + (220,))

    # Title & Subtitle
    title = game["title"]
    subtitle = game["subtitle"]
    
    # Large stylized typography (Fallback to default bitmap with scale or clean strokes)
    draw.text((45, height - 160), title, fill=(255, 255, 255, 255))
    draw.text((45, height - 115), subtitle, fill=accent_color + (255,))
    draw.line([(45, height - 85), (width - 45, height - 85)], fill=primary_color + (160,), width=2)
    draw.text((45, height - 70), "ARENA OS CERTIFIED • PROTON VERIFIED", fill=(148, 163, 184, 200))

    # Outer Neon Border
    draw.rectangle([0, 0, width - 1, height - 1], outline=primary_color + (140,), width=2)

    return img

def create_hero(game, width=1920, height=1080):
    """Generates 1920x1080 cinematic widescreen hero background."""
    bg_dark, primary_color, accent_color, highlight = game["colors"]
    img = Image.new("RGBA", (width, height), bg_dark + (255,))
    draw = ImageDraw.Draw(img)

    # Massive cinematic bloom on right side
    glow = Image.new("RGBA", (width, height), (0, 0, 0, 0))
    glow_draw = ImageDraw.Draw(glow)
    cx, cy = int(width * 0.72), int(height * 0.45)
    radius = int(height * 0.65)
    for r in range(radius, 0, -18):
        alpha = int(75 * (1.0 - (r / radius) ** 1.5))
        glow_draw.ellipse([cx - r, cy - r, cx + r, cy + r], fill=primary_color + (alpha,))
    glow = glow.filter(ImageFilter.GaussianBlur(60))
    img.alpha_composite(glow)

    draw = ImageDraw.Draw(img)

    # Stylized vector silhouettes on the right hero section
    motif = game["motif"]
    if motif == "grid_city":
        for i in range(int(width * 0.4), width, 60):
            draw.line([(i, height), (width * 0.7, height * 0.35)], fill=accent_color + (50,), width=2)
    elif motif == "orbital_radar":
        for r in [220, 360, 520]:
            draw.ellipse([cx - r, cy - r, cx + r, cy + r], outline=primary_color + (60,), width=2)
    elif motif == "speed_lines":
        for i in range(int(width * 0.35), width + 200, 50):
            draw.line([(i, 0), (i - 400, height)], fill=primary_color + (40,), width=4)
    elif motif == "digital_matrix":
        for row in range(100, height, 70):
            draw.line([(int(width * 0.4), row), (width, row)], fill=primary_color + (35,), width=1)
    elif motif == "targeting_hud":
        draw.rectangle([cx - 240, cy - 240, cx + 240, cy + 240], outline=primary_color + (80,), width=2)

    # Left Darkening Mask so UI text stays crystal clear
    mask = Image.new("RGBA", (width, height), (0, 0, 0, 0))
    mask_draw = ImageDraw.Draw(mask)
    for x in range(0, width):
        progress = x / width
        if progress < 0.45:
            alpha = 240
        elif progress < 0.85:
            alpha = int(240 * (1.0 - ((progress - 0.45) / 0.40) ** 1.2))
        else:
            alpha = 0
        mask_draw.line([(x, 0), (x, height)], fill=(6, 8, 12, alpha))
    img.alpha_composite(mask)

    return img

def main():
    print(f"Generating high-resolution artwork into: {ART_DIR}")
    for game in GAMES:
        gid = game["id"]
        poster_path = ART_DIR / f"{gid}-poster.png"
        hero_path = ART_DIR / f"{gid}-hero.png"

        print(f"  Rendering {game['title']} (Poster & Hero)...")
        poster = create_poster(game)
        poster.save(str(poster_path), "PNG")

        hero = create_hero(game)
        hero.save(str(hero_path), "PNG")

    print("[SUCCESS] All game artwork successfully rendered!")

if __name__ == "__main__":
    main()

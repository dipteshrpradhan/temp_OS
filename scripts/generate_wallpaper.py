#!/usr/bin/env python3
"""
generate_wallpaper.py - Generates an elite ARENA OS Crimson Waves & Deep Obsidian 4K Wallpaper.
Features:
- Pure Deep Obsidian Black background (#040608 & #07090E)
- Flowing, glowing crimson neon waves / sinusoidal ribbons (#DC2626 & #EF4444)
- Glowing monolithic "ARENA" typography in center (instead of single letter 'A')
"""

from PIL import Image, ImageDraw, ImageFilter
import math
from pathlib import Path

WALLPAPER_DIR = Path(__file__).resolve().parent.parent / "src" / "desktop" / "wallpaper"
WALLPAPER_DIR.mkdir(parents=True, exist_ok=True)

def create_crimson_waves_wallpaper(width=3840, height=2160):
    img = Image.new("RGBA", (width, height), (4, 6, 8, 255)) # Pure Deep Obsidian
    draw = ImageDraw.Draw(img)

    # 1. Atmospheric Ambient Lighting
    glow = Image.new("RGBA", (width, height), (0, 0, 0, 0))
    glow_draw = ImageDraw.Draw(glow)

    # Ambient Crimson Energy Core in bottom-center
    cx, cy = int(width * 0.5), int(height * 0.58)
    radius = int(height * 0.70)
    for r in range(radius, 0, -30):
        alpha = int(75 * (1.0 - (r / radius) ** 1.8))
        glow_draw.ellipse([cx - r, cy - r, cx + r, cy + r], fill=(220, 38, 38, alpha))
    glow = glow.filter(ImageFilter.GaussianBlur(110))
    img.alpha_composite(glow)

    # 2. Fluid Crimson Neon Waves (Smooth Multi-Frequency Sine Waves)
    wave_layer = Image.new("RGBA", (width, height), (0, 0, 0, 0))
    wave_draw = ImageDraw.Draw(wave_layer)

    # Generate 14 cascading glowing wave ribbons across the canvas
    base_y = int(height * 0.55)
    wave_configs = [
        # (freq1, amp1, freq2, amp2, y_offset, alpha, stroke_width, color_rgb)
        (0.0012, 180, 0.0035, 60, -260, 110, 4, (239, 68, 68)),
        (0.0014, 210, 0.0028, 80, -200, 140, 5, (220, 38, 38)),
        (0.0016, 240, 0.0032, 70, -140, 160, 6, (248, 113, 113)),
        (0.0013, 270, 0.0026, 90,  -80, 180, 7, (239, 68, 68)),
        (0.0015, 290, 0.0031, 85,  -20, 200, 8, (255, 120, 120)),
        (0.0012, 310, 0.0024, 95,   40, 180, 7, (220, 38, 38)),
        (0.0014, 280, 0.0033, 75,  100, 160, 6, (239, 68, 68)),
        (0.0016, 250, 0.0027, 80,  160, 140, 5, (220, 38, 38)),
        (0.0013, 220, 0.0030, 65,  220, 120, 4, (185, 28, 28)),
        (0.0015, 190, 0.0025, 60,  280, 95,  3, (185, 28, 28)),
    ]

    for f1, a1, f2, a2, y_off, alpha, swidth, col in wave_configs:
        points = []
        for x in range(0, width + 20, 10):
            # Complex organic wave formula
            y = (base_y + y_off) + (math.sin(x * f1) * a1) + (math.cos(x * f2) * a2)
            points.append((x, y))
        wave_draw.line(points, fill=col + (alpha,), width=swidth)

    # Soft wave glow pass
    wave_glow = wave_layer.filter(ImageFilter.GaussianBlur(18))
    img.alpha_composite(wave_glow)
    img.alpha_composite(wave_layer)

    # 3. Deep Obsidian Vignette & Atmospheric Contrast
    vignette = Image.new("RGBA", (width, height), (0, 0, 0, 0))
    vig_draw = ImageDraw.Draw(vignette)
    for x in range(0, width):
        # Edge darkening
        dist_x = abs(x - width / 2) / (width / 2)
        if dist_x > 0.65:
            val = (dist_x - 0.65) / 0.35
            alpha = int(220 * (val ** 1.5))
            vig_draw.line([(x, 0), (x, height)], fill=(4, 6, 8, alpha))
    for y in range(0, int(height * 0.40)):
        alpha = int(240 * (1.0 - (y / (height * 0.40)) ** 1.4))
        vig_draw.line([(0, y), (width, y)], fill=(4, 6, 8, alpha))
    for y in range(int(height * 0.75), height):
        progress = (y - height * 0.75) / (height * 0.25)
        alpha = int(230 * (progress ** 1.3))
        vig_draw.line([(0, y), (width, y)], fill=(4, 6, 8, alpha))

    vignette = vignette.filter(ImageFilter.GaussianBlur(40))
    img.alpha_composite(vignette)

    # 4. Bold Centered "ARENA" Typography & Emblem
    text_layer = Image.new("RGBA", (width, height), (0, 0, 0, 0))
    tdraw = ImageDraw.Draw(text_layer)

    center_x = width // 2
    center_y = int(height * 0.36)

    # Crimson Subtitle Tag
    tag_text = "DESKTOP WORKSTATION"
    tdraw.text((center_x - 175, center_y - 75), tag_text, fill=(239, 68, 68, 240), font_size=24)

    # Bold Monolithic "ARENA" Wordmark
    wordmark = "A R E N A"
    tdraw.text((center_x - 365, center_y - 45), wordmark, fill=(255, 255, 255, 255), font_size=110)

    # Accent Crimson Underline Bar with glow
    bar_width = 740
    tdraw.line([(center_x - bar_width // 2, center_y + 90), (center_x + bar_width // 2, center_y + 90)],
               fill=(239, 68, 68, 255), width=6)
    tdraw.text((center_x - 145, center_y + 115), "POWERED BY WAYLAND", fill=(148, 163, 184, 190), font_size=18)

    # Text Bloom Pass
    text_glow = text_layer.filter(ImageFilter.GaussianBlur(12))
    img.alpha_composite(text_glow)
    img.alpha_composite(text_layer)

    target_path = WALLPAPER_DIR / "arena-crimson-4k.png"
    img.save(str(target_path), "PNG")
    print(f"[SUCCESS] Generated 4K Crimson Waves Wallpaper with 'ARENA' wordmark: {target_path}")

if __name__ == "__main__":
    create_crimson_waves_wallpaper()

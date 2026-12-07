"""Compose the component finish tour from Folio's style-<Finish>-<view>.png captures.

Pass the simulator capture directory. Coordinates are in the original 402 dp viewport.
"""
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont, ImageOps
from tour_animation import save_tour

package = Path(__file__).resolve().parents[2]
captures = Path(sys.argv[1])
background = "#172019"
base_finishes = ("Preset", "Tonal", "Outlined")
groups = [
    ("Cards", [("work", (10, 440, 392, 619))]),
    ("Controls", [("work", (14, 382, 299, 439))]),
    ("Fields", [("field", (13, 122, 389, 188)), ("work", (207, 58, 341, 120))]),
    ("Tabs", [("work", (81, 781, 321, 840))]),
    ("Menus", [("menu", (215, 114, 353, 222))]),
]


def font(size, weight):
    return ImageFont.truetype(str(package / "assets/fonts" / f"{weight}.ttf"), size)


def render(group, specimens, finishes, active):
    canvas = Image.new("RGB", (760, 340), background)
    draw = ImageDraw.Draw(canvas)
    draw.text((24, 22), group, font=font(33, 600), fill="#eff6e9", anchor="lt")
    x = 736
    for finish in reversed(finishes):
        selected = finish == active
        face = font(18, 500)
        w = round(draw.textlength(finish, font=face)) + 24
        if selected:
            draw.rounded_rectangle((x-w, 17, x, 52), radius=17, fill="#c6e6a2")
        draw.text((x-w/2, 35), finish, font=face, fill=background if selected else "#c5d2c4", anchor="mm")
        x -= w + 4

    # Use the app's own canvas behind each specimen to retain the true surface contrast.
    crops = []
    for view, rect in specimens:
        with Image.open(captures / f"style-{active}-{view}.png") as screen:
            scale = screen.width / 402
            region = screen.convert("RGB").crop(tuple(round(v * scale) for v in rect))
            canvas_color = screen.convert("RGB").getpixel((0, round(65 * scale)))
            if group in ("Tabs", "Menus"):
                # Isolate the panel from nearby chart ticks and the list behind the navigation.
                outline = Image.new("L", region.size)
                radius = region.height // 2 if group == "Tabs" else round(16 * scale)
                ImageDraw.Draw(outline).rounded_rectangle(
                    (0, 0, region.width - 1, region.height - 1), radius=radius, fill=255)
                region = Image.composite(region, Image.new("RGB", region.size, canvas_color), outline)
            crops.append(region)
    area = (712, 242)
    stage = Image.new("RGB", area, canvas_color)
    if len(crops) == 1:
        size = (638, 216)
        shot = ImageOps.contain(crops[0], size, Image.Resampling.LANCZOS)
        stage.paste(shot, ((area[0]-shot.width)//2, (area[1]-shot.height)//2))
    else:
        for crop, center, size in zip(crops, (69, 170), ((596, 92), (205, 90))):
            shot = ImageOps.contain(crop, size, Image.Resampling.LANCZOS)
            stage.paste(shot, ((area[0]-shot.width)//2, center-shot.height//2))
    mask = Image.new("L", area)
    ImageDraw.Draw(mask).rounded_rectangle((0, 0, area[0]-1, area[1]-1), radius=16, fill=255)
    canvas.paste(stage, (24, 74), mask)
    return canvas


pages, holds = [], []
for group, specimens in groups:
    finishes = base_finishes + (("Underline",) if group == "Tabs" else ())
    for finish in finishes:
        pages.append(render(group, specimens, finishes, finish))
        holds.append(1450 if finish == "Preset" else 1250)
save_tour(pages, package / "media/component-styles.gif", header_height=68,
          background=background, holds=holds, header_split=245)

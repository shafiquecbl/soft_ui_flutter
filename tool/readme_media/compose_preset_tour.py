"""Build a smoothly looping comparison from the paired Folio Work simulator captures.

Pass the directory containing <preset>-light.png and <preset>-dark.png plus
their accessibility bounds in matching JSON files. Requires Pillow.
"""

import json
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

from tour_animation import save_tour

package = Path(__file__).resolve().parents[2]
captures = Path(sys.argv[1])
media = package / "media"
presets = [
    ("Soft Surface", "White cards sit above the pale grey page."),
    ("Tonal", "A white page brings the grey cards into view."),
    ("Studio", "Thin card outlines pair with softly filled filters."),
    ("Outlined", "The card edge continues into the idle filters."),
    ("Layered outline", "A fine edge sits around a contrasting card surface."),
    ("Flat", "Tasks share the page surface and its leading edge."),
]


def font(size, weight=500):
    return ImageFont.truetype(str(package / "assets" / "fonts" / f"{weight}.ttf"), size)


def task_crop(stem):
    entries = json.loads((captures / f"{stem}.json").read_text())
    viewport = entries[0][1]
    chip = next(box for label, box in entries if label == "To do")
    task = next(box for label, box in entries if label.startswith("Spring campaign handoff"))
    with Image.open(captures / f"{stem}.png") as screen:
        scale = screen.width / viewport["width"]
        top = chip["y"] - 8
        bottom = task["y"] + task["height"] + 8
        crop = screen.convert("RGB").crop((0, round(top * scale), screen.width, round(bottom * scale)))
    return crop.resize((450, round(450 * crop.height / crop.width)), Image.Resampling.LANCZOS)


def frame_for(name, caption):
    frame = Image.new("RGB", (960, 423), "#172019")
    draw = ImageDraw.Draw(frame)
    draw.text((24, 13), name, font=font(36, 600), fill="#eff6e9", anchor="lt")
    draw.text((24, 62), caption, font=font(21, 400), fill="#d1dfcc", anchor="lt")
    for x, mode in ((24, "light"), (486, "dark")):
        draw.text((x, 112), mode.title(), font=font(18), fill="#c6e6a2", anchor="lt")
        shot = task_crop(f"{name.lower().replace(' ', '-')}-{mode}")
        assert shot.height <= frame.height - 146
        frame.paste(shot, (x, 146))
    return frame


frames = [frame_for(name, caption) for name, caption in presets]
save_tour(frames, media / "folio-preset-tour.gif", header_height=100,
          background="#172019", holds=[2200] * len(frames))

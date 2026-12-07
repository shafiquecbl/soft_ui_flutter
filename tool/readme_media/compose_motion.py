"""Turn deterministic Flutter captures into independently looping README studies.

Run capture_motion_test.dart first, then pass the same MOTION_MEDIA_DIR here.
"""

from pathlib import Path
import sys

from PIL import Image, ImageDraw, ImageFont

package = Path(__file__).resolve().parents[2]
captures = Path(sys.argv[1])
destination = package / "media" / "motion"
destination.mkdir(parents=True, exist_ok=True)
scenes = [
    ("press", "Button press", "SoftPress"),
    ("progress", "Value change", "SoftAnimatedValue"),
    ("expand", "Card expansion", "SoftExpandCard"),
    ("list", "List changes", "SoftAnimatedList"),
    ("reveal", "Section reveal", "SoftReveal"),
    ("recovery", "Loading & recovery", "SoftAsyncContent"),
]


def face(size, weight):
    return ImageFont.truetype(str(package / "assets/fonts" / f"{weight}.ttf"), size)


for name, title, api in scenes:
    directory = captures / name
    delays = [int(ms) for ms in (directory / "timings.txt").read_text().splitlines()]
    frames = []
    for index, duration in enumerate(delays):
        with Image.open(directory / f"{index}.png") as source:
            screen = source.convert("RGB")
        width, height = screen.size
        margin = 24
        frame = Image.new("RGB", (width + 2 * margin, height + 108), "#e5e9df")
        draw = ImageDraw.Draw(frame)
        draw.text((margin, 17), title, font=face(27, 600), fill="#182419", anchor="lt")
        draw.text((frame.width-margin, 23), api, font=face(17, 500), fill="#475b48", anchor="rt")
        mask = Image.new("L", screen.size)
        ImageDraw.Draw(mask).rounded_rectangle((0, 0, width - 1, height - 1), radius=22, fill=255)
        frame.paste(screen, (margin, 68), mask)
        frames.append(frame)
    palette_samples = Image.new("RGB", (144, 147 * len(frames)))
    for i, frame in enumerate(frames):
        palette_samples.paste(frame.resize((144, 147)), (0, i * 147))
    palette = palette_samples.quantize(colors=256)
    indexed = [f.quantize(palette=palette, dither=Image.Dither.NONE) for f in frames]
    indexed[0].save(destination / f"{name}.gif", save_all=True, append_images=indexed[1:],
                    duration=delays, loop=0, optimize=True)

"""Compose the README comparison GIFs. Supply the Flutter captures directory."""
from pathlib import Path
import sys

from PIL import Image, ImageDraw, ImageFont

package = Path(__file__).resolve().parents[2]
captures = Path(sys.argv[1])
media = package / "media"
ink, pale, muted, accent = "#182019", "#f4f6ef", "#bfcbbb", "#cef391"
width, height = 380, 445

def label(canvas, x, y, value, size, weight=500, color=pale):
    face = ImageFont.truetype(str(package / "assets/fonts" / f"{weight}.ttf"), size)
    ImageDraw.Draw(canvas).text((x, y), value, font=face, fill=color, anchor="lt")

def specimen(name):
    with Image.open(captures / f"{name}.png") as source:
        return source.convert("RGB").resize((width, height), Image.Resampling.LANCZOS)

def inset(canvas, screen, x, y):
    mask = Image.new("L", screen.size)
    ImageDraw.Draw(mask).rounded_rectangle((0, 0, width - 1, height - 1), radius=12, fill=255)
    canvas.paste(screen, (x, y), mask)

def save(name, frames, durations):
    # One palette for all frames keeps type and surfaces stable during playback.
    palette_source = Image.new("RGB", (frames[0].width, frames[0].height * len(frames)))
    for i, frame in enumerate(frames):
        palette_source.paste(frame, (0, i * frame.height))
    palette = palette_source.quantize(colors=256)
    indexed = [f.quantize(palette=palette, dither=Image.Dither.NONE) for f in frames]
    indexed[0].save(media / name, save_all=True, append_images=indexed[1:],
                    duration=durations, loop=0, optimize=True)

comparisons = []
for state in ["", "-team", "-offline", "-team"]:
    frame = Image.new("RGB", (802, 526), ink)
    label(frame, 15, 19, "Flutter default", 25)
    label(frame, 405, 19, "Soft Surface", 25, color=accent)
    inset(frame, specimen("default" + state), 14, 62)
    inset(frame, specimen("original" + state), 408, 62)
    comparisons.append(frame)
save("form-before-after.gif", comparisons, [2400, 1300, 1800, 1100])

radii = [("original", "Original", "SoftSurfaceTheme.light()"),
         ("8", "8 dp", "ThemeSettings(radius: 8)"),
         ("4", "4 dp", "ThemeSettings(radius: 4)"),
         ("0", "Square", "ThemeSettings(radius: 0)")]
radius_frames = []
for name, title, code in radii:
    frame = Image.new("RGB", (720, 475), ink)
    label(frame, 25, 35, "CORNER RADIUS", 15, color=muted)
    label(frame, 24, 151, title, 56, color=accent)
    label(frame, 26, 236, code, 19)
    ImageDraw.Draw(frame).line((26, 285, 290, 285), fill="#465447")
    for i, (candidate, _, _) in enumerate(radii):
        x = 27 + i * 52
        ImageDraw.Draw(frame).rounded_rectangle(
            (x, 310, x + 37, 336), radius=[13, 8, 4, 0][i],
            outline=accent if candidate==name else muted,
            fill=accent if candidate==name else None)
    inset(frame, specimen(name), 324, 14)
    radius_frames.append(frame)
save("form-radius.gif", radius_frames, [2150, 1800, 1800, 2150])

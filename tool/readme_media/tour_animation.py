"""Encode a circular tour with a readable hold and an eased, feathered wipe."""
from PIL import Image


def save_tour(pages, path, header_height, background, holds, header_split=None):
    width, height = pages[0].size
    # Keep one palette for all frames so the type and neutral surfaces stay stable.
    atlas = Image.new("RGB", (width, height * len(pages)))
    for i, page in enumerate(pages):
        atlas.paste(page, (0, i * height))
    palette = atlas.quantize(colors=256)
    frames, delays = [], []
    steps, frame_ms = 16, 40
    feather = width * .24
    for index, page in enumerate(pages):
        following = pages[(index + 1) % len(pages)]
        frames.append(page.quantize(palette=palette, dither=Image.Dither.NONE))
        delays.append(holds[index])
        boundaries = [0, width] if header_split is None else [0, header_split, width]
        headers = []
        for left, right in zip(boundaries, boundaries[1:]):
            box = (left, 0, right, header_height)
            before, after = page.crop(box), following.crop(box)
            if before.tobytes() != after.tobytes():
                headers.append((left, before, after, Image.new("RGB", before.size, background)))
        for step in range(1, steps):
            t = step / steps
            ease = t * t * (3 - 2 * t)
            edge = ease * (width + feather)
            scan = Image.new("L", (width, 1))
            scan.putdata([round(255 * max(0, min(1, (edge - x) / feather))) for x in range(width)])
            frame = Image.composite(following, page, scan.resize((width, height)))
            for left, before, after, blank in headers:
                header = (Image.blend(before, blank, 2 * t) if t <= .5
                          else Image.blend(blank, after, 2 * t - 1))
                frame.paste(header, (left, 0))
            frames.append(frame.quantize(palette=palette, dither=Image.Dither.NONE))
            delays.append(frame_ms)
    frames[0].save(path, save_all=True, append_images=frames[1:], duration=delays,
                   loop=0, disposal=1, optimize=True)

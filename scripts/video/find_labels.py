"""Finds the browser extension's orange action labels ("Clicking", "Typing", "Finding on page") in
the Chrome takes, so build_cut.ps1 can cover them with a clean patch. Writes <takes>/label-masks.csv:
take|t1|t2|x|y|w|h in take seconds and take pixels.

The extension draws its pointer and a pill-shaped label beside it while it acts. The pointer is
kept (it shows where the action is); only the pill, which names the automation, is removed.
"""
import argparse
import subprocess
from pathlib import Path

import numpy as np

FPS = 10
SCALE = 2  # frames are read at half size; coordinates are scaled back


def frames(ffmpeg: str, path: Path, w: int, h: int):
    cmd = [ffmpeg, "-v", "error", "-i", str(path), "-vf", f"fps={FPS},scale={w}:{h}",
           "-f", "rawvideo", "-pix_fmt", "rgb24", "-"]
    p = subprocess.Popen(cmd, stdout=subprocess.PIPE)
    size = w * h * 3
    while True:
        buf = p.stdout.read(size)
        if len(buf) < size:
            break
        yield np.frombuffer(buf, np.uint8).reshape(h, w, 3)
    p.wait()


def pill(frame: np.ndarray):
    """The bounding box of the widest orange blob away from the window edges, or None."""
    f = frame.astype(np.int16)
    r, g, b = f[..., 0], f[..., 1], f[..., 2]
    mask = (r > 170) & (r - g > 55) & (g - b > 15)
    h, w = mask.shape
    mask[:112 // SCALE, :] = False  # the extension's own bar and toast; the cut starts below them
    mask[:, :12 // SCALE] = False
    mask[:, w - 12 // SCALE:] = False
    mask[h - 12 // SCALE:, :] = False
    cols = np.where(mask.sum(axis=0) >= 3)[0]
    if cols.size == 0:
        return None
    # Split the columns into runs; the label is a run at least 30 px wide (the pointer is narrower).
    runs = np.split(cols, np.where(np.diff(cols) > 2)[0] + 1)
    best = max(runs, key=len)
    if len(best) * SCALE < 30:
        return None
    x0, x1 = best[0], best[-1]
    rows = np.where(mask[:, x0:x1 + 1].sum(axis=1) >= 3)[0]
    # Other orange lines (a verdict card's border) can share those columns; keep the densest run.
    rruns = np.split(rows, np.where(np.diff(rows) > 2)[0] + 1)
    band = max(rruns, key=lambda r: mask[r[0]:r[-1] + 1, x0:x1 + 1].sum())
    y0, y1 = band[0], band[-1]
    if not 16 <= (y1 - y0 + 1) * SCALE <= 60:
        return None
    return (x0 * SCALE, y0 * SCALE, (x1 - x0 + 1) * SCALE, (y1 - y0 + 1) * SCALE)


def spans(hits):
    """Joins hits in consecutive frames at about the same place into one span."""
    out = []
    for t, box in hits:
        if out and t - out[-1][1] <= 1.5 / FPS and abs(box[0] - out[-1][2][0]) < 40 and abs(box[1] - out[-1][2][1]) < 40:
            x = min(out[-1][2][0], box[0]); y = min(out[-1][2][1], box[1])
            x1 = max(out[-1][2][0] + out[-1][2][2], box[0] + box[2]); y1 = max(out[-1][2][1] + out[-1][2][3], box[1] + box[3])
            out[-1] = (out[-1][0], t, (x, y, x1 - x, y1 - y))
        else:
            out.append((t, t, box))
    return out


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--takes", required=True)
    ap.add_argument("--ffmpeg", default="ffmpeg")
    ap.add_argument("names", nargs="+", help="take names, e.g. T03a T06")
    a = ap.parse_args()
    lines = ["take|t1|t2|x|y|w|h"]
    for name in a.names:
        path = Path(a.takes) / f"{name}.mp4"
        hits = [(k / FPS, box) for k, fr in enumerate(frames(a.ffmpeg, path, 960, 540)) if (box := pill(fr))]
        for t1, t2, (x, y, w, h) in spans(hits):
            pad = 6
            x, y = max(2, x - pad), max(2, y - pad)
            w, h = min(1916 - x, w + 2 * pad), min(1076 - y, h + 2 * pad)
            # The label fades in and out, paler than the colour test, so the span is widened.
            lines.append(f"{name}|{max(0, t1 - 0.4):.2f}|{t2 + 0.4:.2f}|{x}|{y}|{w}|{h}")
        print(name, len(hits), "frames with a label")
    (Path(a.takes) / "label-masks.csv").write_text("\n".join(lines) + "\n", encoding="utf-8")


if __name__ == "__main__":
    main()

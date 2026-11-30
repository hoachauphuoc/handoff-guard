"""Removes the browser extension's orange action labels ("Clicking", "Typing", "Scrolling down") from
the Chrome takes. Writes <takes>/clean/<take>.mp4, a copy of the take that build_cut.ps1 uses in its
place, and <takes>/label-masks.csv (take|t1|t2|x|y|w|h, in take seconds and pixels), the record of what
was covered, for checking the cut frame by frame.

The extension draws its pointer and a pill-shaped label beside it while it acts. The pointer is kept
(it shows where the action is); only the pill, which names the automation, is removed. Each frame gets
its own patch, because the page under a label often moves while the label is up (typing, a click, a
scroll): one patch for a whole label left chips and erased text. A patch comes from nearby frames in
which the label is not there (often a moment between two actions, when the page is most like the frame
under the label), lined up with the page, or from the rows beside the label, whichever matches the page
around it best, and it covers only what the label covers in that frame. The extension slides a label
from one action to the next over a few frames, between the places where the search (ten frames a
second) saw it; a last pass over every frame gives each label it finds outside those places a patch of
its own for that frame.
"""
import argparse
import bisect
import subprocess
from pathlib import Path

import numpy as np

W, H, RATE = 1920, 1080, 30  # the takes
FPS, SCALE = 10, 2  # labels are looked for at 10 frames a second, at half size
# Pixels covered around a label's pill: the detected box misses the pill's rounded ends, so the right
# side gets more. The pointer ends just above and left of the pill.
PAD, PAD_RIGHT = 6, 10
SCROLL = 128  # the farthest the page may move between a reference frame and a frame under a label (seen: 120)
RING = 10  # the band around a label that lines a reference frame up with the frame
NEAR = 3.0  # seconds before and after a label in which frames without it are kept as references
# Frames on each side of a reference that must be free of the label too: it fades in and out over about
# 0.2 s, and on a tinted page (lavender, beige) its faint frames pass the colour test as no label.
QUIET = 6


def frames(ffmpeg: str, path: Path, w: int, h: int, rate: int):
    vf = f"fps={rate}" + ("" if (w, h) == (W, H) else f",scale={w}:{h}")
    p = subprocess.Popen([ffmpeg, "-v", "error", "-i", str(path), "-vf", vf, "-f", "rawvideo", "-pix_fmt", "rgb24", "-"],
                         stdout=subprocess.PIPE)
    size = w * h * 3
    while len(buf := p.stdout.read(size)) == size:
        yield np.frombuffer(buf, np.uint8).reshape(h, w, 3)
    p.wait()


def orange(a: np.ndarray, loose: bool = False) -> np.ndarray:
    """The extension's orange; loose also takes the pale edges of its pointer."""
    a = a.astype(np.int16)
    r, g, b = a[..., 0], a[..., 1], a[..., 2]
    return (r - b > 50) & (r - g > 30) if loose else (r > 170) & (r - g > 55) & (g - b > 15)


def label_hue(region: np.ndarray) -> np.ndarray:
    """Pixels of the label's hue, however pale (down to the faint frames of its fade). The page's reds and
    pinks have a lower hue, its yellows a higher one."""
    a = region.astype(np.int16)
    r, g, b = a[..., 0], a[..., 1], a[..., 2]
    hue = (g - b) / np.maximum(r - b, 1)
    return (r >= g) & (g >= b) & (r - b >= 15) & (hue >= 0.12) & (hue <= 0.4)


def label_there(region: np.ndarray) -> bool:
    """Whether any of a label shows in the box: a row of its hue wider than the pointer."""
    return int(label_hue(region).sum(1).max()) >= 25


def label_rect(region: np.ndarray):
    """The rows and columns of the box that the label covers in this frame, with a margin for its soft
    edge, or None. The rest of the box stays as filmed: the box is padded, and its padding can take in the
    edge of a button or a focus line that no frame without the label shows in the same state. Columns
    need the hue in a few rows, so the pointer's tip beside the label does not widen it (a label seen as
    one faint row has no column with more)."""
    hued = label_hue(region)
    rows = np.where(hued.sum(1) >= 25)[0]
    if rows.size == 0:
        return None
    counts = hued[rows[0]:rows[-1] + 1].sum(0)
    cols = np.where(counts >= min(3, counts.max()))[0]
    m, (h, w) = 4, hued.shape
    return max(rows[0] - m, 0), min(rows[-1] + m + 1, h), max(cols[0] - m, 0), min(cols[-1] + m + 1, w)


def pill(frame: np.ndarray):
    """The bounding box of the widest orange blob away from the window edges, or None."""
    mask = orange(frame)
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


def labels_in(fr: np.ndarray):
    """Every label in a full-size frame, as boxes: a band of rows with more of the extension's orange
    than the pointer has, and in it a run of columns at least 30 px wide. The extension's bar at the top
    and the window edges, where its border glows, are left out; the cut shows neither."""
    m = orange(fr)
    m[:112, :] = False
    m[H - 12:, :] = False
    m[:, :32] = False
    m[:, W - 32:] = False
    out = []
    rows = np.where(m.sum(axis=1) >= 25)[0]
    # Gaps stay inside one label: the rows of its white text hold little orange, and a sliding label's
    # paler frames less, so they can miss the count over half its height (about 24 px).
    for band in np.split(rows, np.where(np.diff(rows) > 12)[0] + 1) if rows.size else []:
        cols = np.where(m[band[0]:band[-1] + 1].sum(axis=0) >= 3)[0]
        for run in np.split(cols, np.where(np.diff(cols) > 6)[0] + 1) if cols.size else []:
            if run[-1] - run[0] + 1 >= 30:
                out.append((int(run[0]), int(band[0]), int(run[-1] - run[0] + 1), int(band[-1] - band[0] + 1)))
    return out


def pad(box):
    """A label's box with room for its rounded ends; the ring around it stays inside the frame."""
    x, y, w, h = box
    x, y = max(RING + 1, x - PAD), max(2, y - PAD)
    return x, y, min(W - 20 - x, w + PAD + PAD_RIGHT), min(H - 4 - y, h + 2 * PAD)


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


def shared(p, q):
    """The area two boxes have in common."""
    w = min(p[0] + p[2], q[0] + q[2]) - max(p[0], q[0])
    h = min(p[1] + p[3], q[1] + q[3]) - max(p[1], q[1])
    return max(w, 0) * max(h, 0)


def merge(found):
    """Joins labels that overlap in time and mostly in place (one label seen as two), so each spot gets
    one patch per frame. A label passing through on its way to the next spot shares only an edge with it
    and keeps its own box: joined, it widened the patch for the whole stay and covered the pointer."""
    out = sorted(found)
    k = 0
    while k < len(out):
        for j in range(k + 1, len(out)):
            (a1, a2, p), (b1, b2, q) = out[k], out[j]
            if a1 <= b2 and b1 <= a2 and 2 * shared(p, q) >= min(p[2] * p[3], q[2] * q[3]):
                x, y = min(p[0], q[0]), min(p[1], q[1])
                x2, y2 = max(p[0] + p[2], q[0] + q[2]), max(p[1] + p[3], q[1] + q[3])
                out[k] = (min(a1, b1), max(a2, b2), (x, y, x2 - x, y2 - y))
                del out[j]
                break
        else:
            k += 1
    return out


def collect(ffmpeg: str, src: Path, found):
    """First pass over a take. For each spot: the frames in which a label shows in it, and the page
    around it in each nearby frame in which none does, nor in the QUIET frames on each side."""
    shows = [set() for _ in found]
    bands = [{} for _ in found]
    for n, fr in enumerate(frames(ffmpeg, src, W, H, RATE)):
        for k, (t1, t2, (x, y, w, h)) in enumerate(found):
            if t1 - NEAR <= n / RATE <= t2 + NEAR:
                if label_there(fr[y:y + h, x:x + w]):
                    shows[k].add(n)
                else:
                    lo, hi = min(SCROLL, y - RING), min(SCROLL, H - (y + h + RING))
                    bands[k][n] = fr[y - RING - lo:y + h + RING + hi, x - RING:x + w + RING].copy()
    refs = []
    for k in range(len(found)):
        quiet = [n for n in sorted(bands[k]) if not shows[k] & set(range(n - QUIET, n + QUIET + 1))]
        refs.append((quiet, [bands[k][n] for n in quiet]))
    return shows, refs


def patch(c: np.ndarray, refs, n: int, box, prev):
    """The patch for frame n (c, as int16) and its source. Candidates: reference frames on each side of
    n, the nearest and those half a second, one and two seconds further out, each lined up with the page
    around the box (the page may have scrolled since); and the rows carried on from the right of the box
    (lines, buttons and plain background run on under a label). A reference is scored by how well the
    page in a ring around the box matches once lined up, the carried rows by how well they continue the
    rows on both sides of the box; both are root mean squares, so a line drawn in another colour outweighs
    faint noise all round. The box's edge itself is not scored: text that runs across it differs from one
    column to the next, which made a blank patch look better than the right one. The carried rows are
    only a stand-in, so they win only when no reference matches clearly better. The source of the last
    frame is kept unless another is clearly better, so a patch does not flicker between near-equal choices.
    Under a reference, a row is still carried across where that clearly continues the page better than
    the reference does on each side of the box: a field's focus line or a button's edge that changed while
    the label was up, which no frame without the label shows, runs on at both sides. The pointer's soft
    edge beside one side made the reference look worse there than it was, and carried rows erased text."""
    x, y, w, h = box
    ctx = c[y - RING:y + h + RING, x - RING:x + w + RING]
    m = np.ones(ctx.shape[:2], bool)
    m[RING:RING + h, RING:RING + w] = False
    m &= ~orange(ctx, loose=True)
    idx, bands = refs
    i = bisect.bisect_left(idx, n)  # idx[i - 1] < n < idx[i]: frame n shows a label, so it is no reference
    picks = set()
    for step in (0, RATE // 2, RATE, 2 * RATE):
        if i > 0:
            picks.add(bisect.bisect_right(idx, idx[i - 1] - step) - 1)
        if i < len(idx):
            picks.add(bisect.bisect_left(idx, idx[i] + step))
    scores, cands, besides = {}, {}, {}
    for j in picks - {-1, len(idx)}:
        band = bands[j]
        win = np.lib.stride_tricks.sliding_window_view(band, h + 2 * RING, axis=0).transpose(0, 3, 1, 2)
        d = win.astype(np.int32) - ctx
        err = ((d * d).sum(-1) * m).sum((1, 2), dtype=np.int64)
        dy = int(err.argmin())
        p = band[dy + RING:dy + RING + h, RING:RING + w].astype(np.int16)
        key = ("ref", idx[j])
        cands[key] = p
        besides[key] = np.concatenate([band[dy + RING:dy + RING + h, :RING], band[dy + RING:dy + RING + h, RING + w:]], axis=1)
        # Orange in the reference where the frame has none: the pointer, or a label, stood elsewhere then.
        stale = (orange(p) & ~orange(c[y:y + h, x:x + w])).sum() > 3
        scores[key] = float(np.sqrt(err[dy] / max(3 * m.sum(), 1))) + (50 if stale else 0)
    side = c[y:y + h, x + w + 1:x + w + 9]
    rows = np.median(side[:, :3], axis=1)
    cands[("row",)] = np.repeat(rows[:, None], w, axis=1).astype(np.int16)
    beside = np.concatenate([c[y:y + h, x - RING:x], c[y:y + h, x + w:x + w + RING]], axis=1)
    keep = ~orange(beside, loose=True)
    count = np.maximum(3 * keep.sum(1), 1)

    def missed(q):  # per row and side (left, right), the summed squares by which q differs from the page beside the box
        d = (q - beside).astype(np.int32)
        e = (d * d).sum(-1) * keep
        return np.stack([e[:, :RING].sum(1), e[:, RING:].sum(1)], axis=1)

    carried = missed(rows[:, None])
    uneven = (side.max(1) - side.min(1)).max(-1).mean() >= 12  # text runs on to the right: rows would streak
    scores[("row",)] = float(np.sqrt(carried.sum() / count.sum())) + 2 + (50 if uneven else 0)
    best = min(scores, key=scores.get)
    if prev in scores and scores[prev] <= scores[best] + 1.5:
        best = prev
    if best not in besides:
        return best, cands[best]
    sides = np.maximum(3 * np.stack([keep[:, :RING].sum(1), keep[:, RING:].sum(1)], axis=1), 1)
    better = np.sqrt(carried / sides) + 2 < np.sqrt(missed(besides[best]) / sides)
    across = (better | (sides == 1)).all(axis=1) & (sides > 1).any(axis=1)  # a side all orange has no say
    return best, np.where(across[:, None, None], cands[("row",)], cands[best])


def covered(fr: np.ndarray, found, shows, last, n: int):
    """The spots live in frame n, each with the part of its box to patch (or None). A spot is live while
    its label shows and for two frames after (over the label's last place); elsewhere the page stays as
    filmed. The part is the label's rectangle in this frame joined with the spot's last one, kept in last:
    a label stays put while it fades, and its faint frames show less of it."""
    live = []
    for k, (t1, t2, (x, y, w, h)) in enumerate(found):
        if t1 <= n / RATE <= t2 and shows[k] & {n, n - 1, n - 2}:
            r = label_rect(fr[y:y + h, x:x + w])
            if r and last[k]:
                r = (min(r[0], last[k][0]), max(r[1], last[k][1]), min(r[2], last[k][2]), max(r[3], last[k][3]))
            last[k] = r or last[k]
            live.append((k, last[k]))
    return live


def strays(ffmpeg: str, src: Path, found):
    """Spots for the frames in which a label shows where no spot covers it: the frames of a label sliding
    from one spot to the next. Each frame is covered as clean() will cover it, then searched for a label
    left; one found gets a spot that is live in that frame only."""
    shows, last, out = [set() for _ in found], [None] * len(found), []
    for n, fr in enumerate(frames(ffmpeg, src, W, H, RATE)):
        for k, (t1, t2, (x, y, w, h)) in enumerate(found):
            if t1 - NEAR <= n / RATE <= t2 + NEAR and label_there(fr[y:y + h, x:x + w]):
                shows[k].add(n)
        bare = orange(fr)
        for k, r in covered(fr, found, shows, last, n):
            if r:
                x, y = found[k][2][:2]
                bare[y + r[0]:y + r[1], x + r[2]:x + r[3]] = False
        for box in labels_in(fr):
            x, y, w, h = box
            spot = pad(box)
            # More than the pointer's tip beside a covered label, and in the picture of the cut.
            if bare[y:y + h, x:x + w].sum() >= 60 and spot[1] + spot[3] <= 1000:
                out.append(((n - 0.5) / RATE, (n + 0.5) / RATE, spot))
    return out


def clean(ffmpeg: str, src: Path, dst: Path, found):
    shows, refs = collect(ffmpeg, src, found)
    dst.parent.mkdir(exist_ok=True)
    enc = subprocess.Popen([ffmpeg, "-v", "error", "-y", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", f"{W}x{H}",
                            "-r", str(RATE), "-i", "-", "-c:v", "libx264", "-preset", "veryfast", "-crf", "12",
                            "-pix_fmt", "yuv420p", str(dst)], stdin=subprocess.PIPE)
    prev, last = [None] * len(found), [None] * len(found)
    for n, fr in enumerate(frames(ffmpeg, src, W, H, RATE)):
        live = covered(fr, found, shows, last, n)
        if live:
            c = fr.astype(np.int16)  # every patch is judged against the page as filmed
            fr = fr.copy()
            for k, r in live:
                prev[k], p = patch(c, refs[k], n, found[k][2], prev[k])
                if r:
                    x, y = found[k][2][:2]
                    fr[y + r[0]:y + r[1], x + r[2]:x + r[3]] = p[r[0]:r[1], r[2]:r[3]]
        enc.stdin.write(fr.tobytes())
    enc.stdin.close()
    if enc.wait():
        raise SystemExit(f"ffmpeg could not write {dst}")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--takes", required=True)
    ap.add_argument("--ffmpeg", default="ffmpeg")
    ap.add_argument("names", nargs="+", help="take names, e.g. T03a T06")
    a = ap.parse_args()
    lines = ["take|t1|t2|x|y|w|h"]
    for name in a.names:
        path = Path(a.takes) / f"{name}.mp4"
        hits = [(k / FPS, box) for k, fr in enumerate(frames(a.ffmpeg, path, W // SCALE, H // SCALE, FPS)) if (box := pill(fr))]
        found = []
        for t1, t2, box in spans(hits):
            x, y, w, h = pad(box)
            if y + h > 1000:
                continue  # below the picture of every row of the cut (a base-112 row shows take rows 127-981)
            # The label fades in and out, paler than the colour test, so the span is widened.
            found.append((max(0, t1 - 0.4), t2 + 0.4, (x, y, w, h)))
        found = merge(found)
        moving = strays(a.ffmpeg, path, found)
        found += moving
        clean(a.ffmpeg, path, Path(a.takes) / "clean" / f"{name}.mp4", found)
        lines += [f"{name}|{t1:.2f}|{t2:.2f}|{x}|{y}|{w}|{h}" for t1, t2, (x, y, w, h) in found]
        print(name, len(hits), "frames with a label,", len(found), "spots covered,", len(moving), "of them a label on its way")
    (Path(a.takes) / "label-masks.csv").write_text("\n".join(lines) + "\n", encoding="utf-8")


if __name__ == "__main__":
    main()

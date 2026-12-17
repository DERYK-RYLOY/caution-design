#!/usr/bin/env python3
"""caution design :: turn the brand source PNG into truecolor half-block ANSI banners.

Usage: make-banner.py SOURCE.png OUT_DIR

Stdlib only (zlib + struct) so it runs on a bare Termux python. The source is
an 8-bit, non-interlaced RGB/RGBA PNG with a transparent ground; glyph cells
with no ink stay blank so the wordmark floats on whatever background the
terminal already has. Uses upper/lower half blocks (U+2580 / U+2584) and full
blocks (U+2588) with truecolor foreground; background color is only set where
two opaque subpixels stack in one cell.
"""
import os
import struct
import sys
import zlib

SIZES = (("xs", "banner-xs.ans", 34), ("sm", "banner-sm.ans", 46), ("base", "banner.ans", 56), ("lg", "banner-lg.ans", 64))
FRAMES = 9  # frame 0 is the static banner, 1..8 sweep a soft white shimmer left to right
INK_ALPHA = 96  # alpha at or above this counts as ink after area averaging


def _paeth(a, b, c):
    p = a + b - c
    pa, pb, pc = abs(p - a), abs(p - b), abs(p - c)
    if pa <= pb and pa <= pc:
        return a
    return b if pb <= pc else c


def read_png(path):
    with open(path, "rb") as fh:
        data = fh.read()
    if data[:8] != b"\x89PNG\r\n\x1a\n":
        raise SystemExit("make-banner: not a PNG: %s" % path)
    pos, idat, w = 8, [], 0
    h = depth = ctype = 0
    while pos < len(data):
        ln, kind = struct.unpack(">I4s", data[pos:pos + 8])
        chunk = data[pos + 8:pos + 8 + ln]
        pos += 12 + ln
        if kind == b"IHDR":
            w, h, depth, ctype, _, _, interlace = struct.unpack(">IIBBBBB", chunk)
            if depth != 8 or interlace != 0 or ctype not in (2, 6):
                raise SystemExit("make-banner: need 8-bit RGB/RGBA non-interlaced PNG")
        elif kind == b"IDAT":
            idat.append(chunk)
        elif kind == b"IEND":
            break
    raw = zlib.decompress(b"".join(idat))
    bpp = 3 if ctype == 2 else 4
    stride = w * bpp
    rows = []
    prev = bytearray(stride)
    p = 0
    for _ in range(h):
        ft = raw[p]
        p += 1
        cur = bytearray(raw[p:p + stride])
        p += stride
        if ft == 1:
            for i in range(bpp, stride):
                cur[i] = (cur[i] + cur[i - bpp]) & 255
        elif ft == 2:
            for i in range(stride):
                cur[i] = (cur[i] + prev[i]) & 255
        elif ft == 3:
            for i in range(stride):
                a = cur[i - bpp] if i >= bpp else 0
                cur[i] = (cur[i] + ((a + prev[i]) >> 1)) & 255
        elif ft == 4:
            for i in range(stride):
                a = cur[i - bpp] if i >= bpp else 0
                c = prev[i - bpp] if i >= bpp else 0
                cur[i] = (cur[i] + _paeth(a, prev[i], c)) & 255
        elif ft != 0:
            raise SystemExit("make-banner: bad filter %d" % ft)
        rows.append(cur)
        prev = cur
    return w, h, bpp, rows


def resample(w, h, bpp, rows, cols, out_rows):
    """Area-average the source into cols x (out_rows*2) premultiplied RGBA pixels."""
    th = out_rows * 2
    out = []
    xw = w / cols
    yh = h / th
    xspans = []
    for cx in range(cols):
        x0, x1 = cx * xw, (cx + 1) * xw
        segs = []
        sx = int(x0)
        while sx < x1 and sx < w:
            cover = min(x1, sx + 1) - max(x0, sx)
            if cover > 0:
                segs.append((sx, cover))
            sx += 1
        xspans.append(segs)
    for cy in range(th):
        y0, y1 = cy * yh, (cy + 1) * yh
        ysegs = []
        sy = int(y0)
        while sy < y1 and sy < h:
            cover = min(y1, sy + 1) - max(y0, sy)
            if cover > 0:
                ysegs.append((sy, cover))
            sy += 1
        line = []
        for cx in range(cols):
            r = g = b = a = wt = 0.0
            for sy, yc in ysegs:
                row = rows[sy]
                for sx, xc in xspans[cx]:
                    k = sx * bpp
                    c = xc * yc
                    al = row[k + 3] if bpp == 4 else 255
                    r += row[k] * al * c
                    g += row[k + 1] * al * c
                    b += row[k + 2] * al * c
                    a += al * c
                    wt += c
            if wt <= 0 or a <= 0:
                line.append((0, 0, 0, 0))
            else:
                line.append((int(r / a + 0.5), int(g / a + 0.5), int(b / a + 0.5), int(a / wt + 0.5)))
        out.append(line)
    return out


def emit(pix, cols, out_rows):
    lines = []
    for ry in range(out_rows):
        top = pix[ry * 2]
        bot = pix[ry * 2 + 1]
        parts = []
        last_fg = last_bg = None
        for cx in range(cols):
            t = top[cx]
            b = bot[cx]
            t_ink = t[3] >= INK_ALPHA
            b_ink = b[3] >= INK_ALPHA
            if not t_ink and not b_ink:
                if last_fg is not None or last_bg is not None:
                    parts.append("\x1b[0m")
                    last_fg = last_bg = None
                parts.append(" ")
                continue
            fg3 = t[:3] if t_ink else b[:3]
            if t_ink and b_ink:
                bg3 = b[:3]
                if fg3 == bg3:
                    if last_bg is not None or fg3 != last_fg:
                        parts.append("\x1b[38;2;%d;%d;%dm\x1b[49m" % fg3)
                    parts.append("\u2588")
                    last_fg, last_bg = fg3, None
                    continue
                if fg3 != last_fg and bg3 != last_bg:
                    parts.append("\x1b[38;2;%d;%d;%dm\x1b[48;2;%d;%d;%dm" % (fg3 + bg3))
                elif fg3 != last_fg:
                    parts.append("\x1b[38;2;%d;%d;%dm" % fg3)
                elif bg3 != last_bg:
                    parts.append("\x1b[48;2;%d;%d;%dm" % bg3)
                parts.append("\u2580")
                last_fg, last_bg = fg3, bg3
            elif t_ink:
                if last_bg is not None or fg3 != last_fg:
                    parts.append("\x1b[38;2;%d;%d;%dm\x1b[49m" % fg3)
                parts.append("\u2580")
                last_fg, last_bg = fg3, None
            else:
                if last_bg is not None or fg3 != last_fg:
                    parts.append("\x1b[38;2;%d;%d;%dm\x1b[49m" % fg3)
                parts.append("\u2584")
                last_fg, last_bg = fg3, None
        if last_fg is not None or last_bg is not None:
            parts.append("\x1b[0m")
        lines.append("".join(parts).rstrip())
    return "\n".join(lines) + "\n"


def shimmer(pix, cols, frame):
    """Brighten a soft wave crossing the texture; alpha and layout stay put."""
    progress = frame / float(FRAMES - 1)
    center = (cols + 12.0) * progress - 6.0
    sigma = max(2.2, cols * 0.085)
    out = []
    for row in pix:
        line = []
        for x, (r, g, b, a) in enumerate(row):
            if a < INK_ALPHA:
                line.append((r, g, b, a))
                continue
            d = (x - center) / sigma
            k = 2.718281828 ** (-0.5 * d * d)
            if k < 0.02:
                line.append((r, g, b, a))
                continue
            if r > 235 and g > 235 and b > 215:
                # white paint catches a warm gold sheen as the wave crosses it
                nr = r + (255 - r) * k
                ng = g + (240 - g) * k
                nb = b + (170 - b) * k
            else:
                # ribbon bands flash toward white at the wave crest
                k *= 0.55
                nr = r + (255 - r) * k
                ng = g + (255 - g) * k
                nb = b + (255 - b) * k
            line.append((min(255, int(nr + 0.5)), min(255, int(ng + 0.5)), min(255, int(nb + 0.5)), a))
        out.append(line)
    return out


def main():
    if len(sys.argv) != 3:
        raise SystemExit(__doc__)
    src, outdir = sys.argv[1], sys.argv[2]
    w, h, bpp, rows = read_png(src)
    os.makedirs(outdir, exist_ok=True)
    fdir = os.path.join(outdir, "banner-frames")
    os.makedirs(fdir, exist_ok=True)
    for variant, name, cols in SIZES:
        out_rows = max(2, int(cols * h / w / 2 + 0.5))
        pix = resample(w, h, bpp, rows, cols, out_rows)
        content = emit(pix, cols, out_rows)
        dest = os.path.join(outdir, name)
        with open(dest, "w", encoding="utf-8", newline="\n") as fh:
            fh.write(content)
        for f in range(1, FRAMES):
            frame = emit(shimmer(pix, cols, f), cols, out_rows)
            with open(os.path.join(fdir, "%s-%d.ans" % (variant, f)), "w", encoding="utf-8", newline="\n") as fh:
                fh.write(frame)
        print("%-16s %2d cols x %d rows, %d bytes, %d shimmer frames" % (name, cols, out_rows, len(content.encode("utf-8")), FRAMES - 1))


if __name__ == "__main__":
    main()

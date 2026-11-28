#!/usr/bin/env python3
"""Inspect a .pptx/.potx without python-pptx: slide size, theme, text, tables, notes.

Usage:
    python inspect_pptx.py deck.pptx
    python inspect_pptx.py deck.pptx --theme-only
"""
import sys, zipfile, re, argparse
import xml.etree.ElementTree as ET

A = "{http://schemas.openxmlformats.org/drawingml/2006/main}"
P = "{http://schemas.openxmlformats.org/presentationml/2006/main}"


def slide_size(z):
    try:
        pres = z.read("ppt/presentation.xml").decode("utf-8", "ignore")
        m = re.search(r'<p:sldSz[^>]*cx="(\d+)"[^>]*cy="(\d+)"', pres)
        if m:
            return int(m.group(1)) / 914400, int(m.group(2)) / 914400
    except KeyError:
        pass
    return None


def theme(z):
    name = "ppt/theme/theme1.xml"
    if name not in z.namelist():
        return
    s = z.read(name).decode("utf-8", "ignore")
    print("== THEME COLORS ==")
    for m in re.finditer(r'<a:(dk1|lt1|dk2|lt2|accent\d|hlink|folHlink)>.*?val="([0-9A-Fa-f]{6})"', s, re.S):
        print(m.group(1), m.group(2))
    print("\n== THEME FONTS ==")
    for typ in ("majorFont", "minorFont"):
        m = re.search(r'<a:%s>\s*<a:latin typeface="([^"]*)".*?<a:ea typeface="([^"]*)"' % typ, s, re.S)
        if m:
            print(typ, m.group(1), "|", m.group(2))


def notes_text(z, idx):
    n = f"ppt/notesSlides/notesSlide{idx}.xml"
    if n not in z.namelist():
        return ""
    root = ET.fromstring(z.read(n))
    parts = []
    for p in root.iter(A + "p"):
        t = "".join(x.text or "" for x in p.iter(A + "t")).strip()
        if t:
            parts.append(t)
    return "\n".join(parts)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("deck")
    ap.add_argument("--theme-only", action="store_true")
    args = ap.parse_args()
    try:
        sys.stdout.reconfigure(encoding="utf-8")
    except Exception:
        pass

    z = zipfile.ZipFile(args.deck)
    size = slide_size(z)
    if size:
        print(f"SLIDE SIZE: {size[0]:.3f} x {size[1]:.3f} inches")
    theme(z)
    if args.theme_only:
        return

    slides = sorted(
        [n for n in z.namelist() if re.match(r"ppt/slides/slide\d+\.xml$", n)],
        key=lambda s: int(re.search(r"(\d+)", s.split("/")[-1]).group(1)),
    )
    print(f"\nTOTAL SLIDES: {len(slides)}")
    for i, n in enumerate(slides, 1):
        root = ET.fromstring(z.read(n))
        print(f"\n===== {n} =====")
        for sp in root.iter(P + "sp"):
            lines = []
            for p in sp.iter(A + "p"):
                t = "".join(x.text or "" for x in p.iter(A + "t")).strip()
                if t:
                    lines.append(t)
            if lines:
                print(" / ".join(lines))
        for tbl in root.iter(A + "tbl"):
            print("[TABLE]")
            for tr in tbl.iter(A + "tr"):
                cells = []
                for tc in tr.iter(A + "tc"):
                    cells.append("".join(x.text or "" for x in tc.iter(A + "t")))
                print(" | ".join(cells))
        nt = notes_text(z, i)
        if nt:
            print("[NOTES]")
            print(nt)


if __name__ == "__main__":
    main()

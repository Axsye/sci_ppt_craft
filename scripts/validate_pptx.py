#!/usr/bin/env python3
"""Basic structural checks for a .pptx: zip, slides, notes, rels, zero-size shapes.

Usage:
    python validate_pptx.py deck.pptx
    python validate_pptx.py deck.pptx --original template.pptx
"""
import sys, zipfile, re, argparse, posixpath
import xml.etree.ElementTree as ET

P = "{http://schemas.openxmlformats.org/presentationml/2006/main}"
A = "{http://schemas.openxmlformats.org/drawingml/2006/main}"


def resolve(base, target):
    return posixpath.normpath(posixpath.join(posixpath.dirname(base), target))


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("deck")
    ap.add_argument("--original", help="baseline template (only reported for context)")
    args = ap.parse_args()
    try:
        sys.stdout.reconfigure(encoding="utf-8")
    except Exception:
        pass

    problems = []
    warnings = []
    z = zipfile.ZipFile(args.deck)
    bad = z.testzip()
    if bad:
        problems.append(f"ZIP corrupt at {bad}")

    slides = [n for n in z.namelist() if re.match(r"ppt/slides/slide\d+\.xml$", n)]
    notes = [n for n in z.namelist() if re.match(r"ppt/notesSlides/notesSlide\d+\.xml$", n)]
    media = [n for n in z.namelist() if n.startswith("ppt/media/")]
    print(f"slides={len(slides)} notes={len(notes)} media={len(media)} "
          f"media_MB={sum(z.getinfo(m).file_size for m in media)/1048576:.1f}")

    for n in sorted(slides, key=lambda s: int(re.search(r"(\d+)", s.split("/")[-1]).group(1))):
        try:
            root = ET.fromstring(z.read(n))
        except ET.ParseError as e:
            problems.append(f"{n}: XML parse error: {e}")
            continue
        raw = z.read(n).decode("utf-8", "ignore")
        zeros = 0
        for m in re.finditer(r"<p:(sp|pic)>.*?</p:\1>", raw, re.S):
            seg = m.group(0)
            if re.search(r'<a:ext[^>]*cx="0"|<a:ext[^>]*cy="0"', seg):
                zeros += 1
        if zeros:
            warnings.append(f"{n}: {zeros} zero-size shape(s) — PowerPoint may refuse to open")

        rels = n.replace("slides/", "slides/_rels/") + ".rels"
        if rels in z.namelist():
            r = z.read(rels).decode("utf-8", "ignore")
            for m in re.finditer(r'Target="([^"]+)"', r):
                target = m.group(1)
                if target.startswith(("http://", "https://", "mailto:")):
                    continue
                if 'TargetMode="External"' in m.group(0):
                    continue
                path = resolve(n, target)
                if path not in z.namelist():
                    problems.append(f"{n}: missing relationship target {path}")

    if len(notes) not in (0, len(slides)):
        warnings.append(f"notes count {len(notes)} != slides {len(slides)}")

    if args.original:
        print(f"baseline: {args.original} (schema errors of template are not re-checked)")

    for w in warnings:
        print("WARN:", w)
    for p in problems:
        print("ERROR:", p)
    print("RESULT:", "FAIL" if problems else ("WARN" if warnings else "OK"))
    sys.exit(1 if problems else 0)


if __name__ == "__main__":
    main()

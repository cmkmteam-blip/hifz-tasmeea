"""Converts assets/qcf/fonts/p<n>.woff to p<n>.ttf (Flutter loads TTF).

Usage: python tools/qcf/woff_to_ttf.py
"""
from pathlib import Path

from fontTools.ttLib import TTFont

fonts = Path(__file__).resolve().parents[2] / "assets" / "qcf" / "fonts"
for woff in sorted(fonts.glob("p*.woff")):
    font = TTFont(woff)
    font.flavor = None
    font.save(woff.with_suffix(".ttf"))
    woff.unlink()
print(len(list(fonts.glob("p*.ttf"))), "ttf")

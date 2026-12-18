"""Shared path helpers: scripts live in tools/python/, motor binaries at repo root."""
import os

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "..", ".."))


def root(*parts: str) -> str:
    return os.path.join(ROOT, *parts)

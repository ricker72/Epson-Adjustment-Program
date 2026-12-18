# Shim -> tools/python/embed_manifest.py
import os, runpy
runpy.run_path(os.path.join(os.path.dirname(os.path.abspath(__file__)), "tools", "python", "embed_manifest.py"), run_name="__main__")

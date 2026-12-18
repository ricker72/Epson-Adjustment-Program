# Shim -> tools/python/analisis_pe.py
import os, runpy
runpy.run_path(os.path.join(os.path.dirname(os.path.abspath(__file__)), "tools", "python", "analisis_pe.py"), run_name="__main__")

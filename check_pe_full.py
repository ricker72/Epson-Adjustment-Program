# Shim -> tools/python/check_pe_full.py
import os, runpy
runpy.run_path(os.path.join(os.path.dirname(os.path.abspath(__file__)), "tools", "python", "check_pe_full.py"), run_name="__main__")

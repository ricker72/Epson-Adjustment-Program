import os, sys
_HERE = os.path.dirname(os.path.abspath(__file__))
if _HERE not in sys.path:
    sys.path.insert(0, _HERE)
from repo_paths import root

def main():
    import pefile
    exe = root("AdjProg.exe")
    if not os.path.exists(exe):
        print("AdjProg.exe no encontrado"); return
    pe = pefile.PE(exe)
    print("File:", exe)
    print("Machine=%s NumSec=%d" % (hex(pe.FILE_HEADER.Machine), pe.FILE_HEADER.NumberOfSections))
    print("Magic=%s Subsystem=%d" % (hex(pe.OPTIONAL_HEADER.Magic), pe.OPTIONAL_HEADER.Subsystem))
    print("\n== SECTIONS ==")
    for s in pe.sections:
        nm = s.Name.decode(errors="ignore").strip("\x00")
        print(nm, hex(s.VirtualAddress), "RawSz=%d" % s.SizeOfRawData)
    if hasattr(pe, "DIRECTORY_ENTRY_IMPORT"):
        print("\n== IMPORTS ==")
        for entry in pe.DIRECTORY_ENTRY_IMPORT:
            print(entry.dll.decode(errors="ignore"), len(entry.imports))

if __name__ == "__main__":
    main()

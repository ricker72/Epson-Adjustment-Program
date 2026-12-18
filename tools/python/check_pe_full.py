import os, sys
_HERE = os.path.dirname(os.path.abspath(__file__))
if _HERE not in sys.path:
    sys.path.insert(0, _HERE)
from repo_paths import ROOT, root

def main():
    import pefile
    print("root =", ROOT)
    for name in ["AdjProg.exe", "AdjProg_Win10_x64ready.exe", "apdadrv.dll", "StrGene.dll"]:
        p = root(name)
        if not os.path.exists(p):
            print(name, "NO EXISTE"); continue
        pe = pefile.PE(p)
        fh = pe.FILE_HEADER; oh = pe.OPTIONAL_HEADER
        print(f"== {name} ==")
        print(f" Machine=0x{fh.Machine:04X} Char=0x{fh.Characteristics:04X} LAA={'SI' if fh.Characteristics & 0x20 else 'NO'}")
        print(f" Magic=0x{oh.Magic:03X} OSVer={oh.MajorOperatingSystemVersion}.{oh.MinorOperatingSystemVersion} CheckSum=0x{oh.CheckSum:08X}")
        if hasattr(pe, "DIRECTORY_ENTRY_RESOURCE"):
            for et in pe.DIRECTORY_ENTRY_RESOURCE.entries:
                if et.id == 24:
                    print(f" RT_MANIFEST entries={len(et.directory.entries)}")
        raw = open(p, "rb").read()
        print(f" GetVersionExA={raw.count(b'GetVersionExA')} Epson={raw.count(b'EPSON')}\n")

if __name__ == "__main__":
    main()

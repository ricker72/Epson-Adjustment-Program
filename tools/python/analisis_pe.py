"""PE overview of AdjProg.exe at repo root."""
import os
from repo_paths import root

def main():
    import pefile
    exe = root("AdjProg.exe")
    if not os.path.exists(exe):
        print("AdjProg.exe no encontrado en", root()); return
    pe = pefile.PE(exe)
    print("File:", exe)
    print("Machine=%s NumSec=%d TimeStamp=%s" % (
        hex(pe.FILE_HEADER.Machine), pe.FILE_HEADER.NumberOfSections, hex(pe.FILE_HEADER.TimeDateStamp)))
    print("Magic=%s ImageBase=%s Subsystem=%d Entry=%s" % (
        hex(pe.OPTIONAL_HEADER.Magic), hex(pe.OPTIONAL_HEADER.ImageBase),
        pe.OPTIONAL_HEADER.Subsystem, hex(pe.OPTIONAL_HEADER.AddressOfEntryPoint)))
    print("CLR RVA=%s Size=%d" % (
        hex(pe.OPTIONAL_HEADER.DATA_DIRECTORY[14].VirtualAddress),
        pe.OPTIONAL_HEADER.DATA_DIRECTORY[14].Size))
    print("\n== SECTIONS ==")
    for s in pe.sections:
        nm = s.Name.decode(errors="ignore").strip("\x00")
        print(nm, hex(s.VirtualAddress), "VSz=%d RawSz=%d Ent=%.2f" % (s.Misc_VirtualSize, s.SizeOfRawData, s.get_entropy()))
    print("\n== IMPORTS ==")
    if hasattr(pe, "DIRECTORY_ENTRY_IMPORT"):
        for entry in pe.DIRECTORY_ENTRY_IMPORT:
            dll = entry.dll.decode(errors="ignore")
            funcs = []
            for f in entry.imports[:40]:
                if f.name:
                    funcs.append(f.name.decode(errors="ignore"))
                else:
                    funcs.append("ord%d" % f.ordinal)
            print("%s (%d): %s" % (dll, len(entry.imports), ", ".join(funcs[:15])))

if __name__ == "__main__":
    main()

"""Resource + interesting strings from AdjProg.exe at repo root."""
import os, re, datetime
from repo_paths import root

def main():
    import pefile
    exe = root("AdjProg.exe")
    if not os.path.exists(exe):
        print("AdjProg.exe no encontrado"); return
    pe = pefile.PE(exe)
    print("== RESOURCE TYPES ==")
    if hasattr(pe, "DIRECTORY_ENTRY_RESOURCE"):
        for et in pe.DIRECTORY_ENTRY_RESOURCE.entries:
            tname = str(et.name) if et.name else str(et.id)
            print("Type id=%s name=%s count=%d" % (et.id, tname, len(et.directory.entries)))
    else:
        print("sin recursos")
    ts = pe.FILE_HEADER.TimeDateStamp
    print("\nTimeStamp %s UTC = %s" % (hex(ts), datetime.datetime.utcfromtimestamp(ts)))
    data = open(exe, "rb").read()
    texts = re.findall(rb"[\x20-\x7E]{6,}", data)
    seen = set(); outs = []
    keys = ["Waste", "EEPROM", "Model", "Ink charge", "Head ID", "Cleaning", "Counter", "Adjustment", "EPSON Adjustment"]
    for t in texts:
        s = t.decode(errors="ignore")
        if any(k in s for k in keys) and s not in seen:
            seen.add(s); outs.append(s)
    out_path = root("strings_interesantes.txt")
    open(out_path, "w", encoding="utf-8").write("\n".join(outs))
    print("Guardado", out_path, "con", len(outs), "lineas")
    for s in outs[:80]:
        print(s)

if __name__ == "__main__":
    main()

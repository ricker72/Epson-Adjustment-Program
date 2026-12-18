"""AdjProg Modern Launcher (tkinter) - experimental; motor at repo root."""
import os, sys, subprocess, ctypes, tkinter as tk
from tkinter import ttk, messagebox

_HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(_HERE, "..", ".."))
BASE = ROOT
EXE_PAR = os.path.join(BASE, "AdjProg_Win10_x64ready.exe")
EXE_ORI = os.path.join(BASE, "AdjProg.exe")
BG = "#1e2126"; CARD = "#262b33"; ACC = "#2f7cf6"; TXT = "#e8ecf1"; MUT = "#9aa3b2"

def exe_target():
    return EXE_PAR if os.path.exists(EXE_PAR) else EXE_ORI

def is_admin():
    try:
        return ctypes.windll.shell32.IsUserAnAdmin()
    except Exception:
        return False

class App(tk.Tk):
    def __init__(self):
        super().__init__()
        self.title("EPSON Adjustment Program  v2.0 | tools/python | @Ricker")
        self.configure(bg=BG)
        self.geometry("860x560"); self.minsize(820, 520)
        s = ttk.Style(self)
        try:
            s.theme_use("clam")
        except Exception:
            pass
        s.configure("TFrame", background=BG)
        s.configure("Card.TFrame", background=CARD)
        s.configure("TLabel", background=BG, foreground=TXT, font=("Segoe UI", 10))
        s.configure("Card.TLabel", background=CARD, foreground=TXT)
        s.configure("Title.TLabel", background=BG, foreground="#3b82f6", font=("Segoe UI", 22, "bold"))
        s.configure("Sub.TLabel", background=BG, foreground=MUT, font=("Segoe UI", 10))
        s.configure("Acc.TButton", background=ACC, foreground="white", font=("Segoe UI", 10, "bold"), padding=10)
        s.map("Acc.TButton", background=[("active", "#1f6feb")])
        s.configure("TButton", font=("Segoe UI", 10), padding=8)
        self._build(); self.refresh()

    def _build(self):
        top = ttk.Frame(self); top.pack(fill="x", padx=24, pady=(18, 6))
        ttk.Label(top, text="EPSON Adjustment Program", style="Title.TLabel").pack(side="left")
        ttk.Label(self, text="L1210-L5290 | panel tkinter experimental | @Ricker", style="Sub.TLabel").pack(anchor="w", padx=24)
        mid = ttk.Frame(self); mid.pack(fill="both", expand=True, padx=24, pady=10)
        mid.columnconfigure(0, weight=1); mid.columnconfigure(1, weight=1)
        left = ttk.Frame(mid, style="Card.TFrame", padding=16)
        left.grid(row=0, column=0, sticky="nsew", padx=(0, 8))
        ttk.Label(left, text="Acciones", style="Card.TLabel", font=("Segoe UI", 12, "bold")).pack(anchor="w")
        ttk.Button(left, text="Abrir AdjProg (motor)", style="Acc.TButton", command=self.launch).pack(fill="x", pady=4)
        ttk.Button(left, text="Aplicar compat WIN7RTM", command=self.compat).pack(fill="x", pady=4)
        ttk.Button(left, text="Salir", command=self.destroy).pack(fill="x", pady=4)
        right = ttk.Frame(mid, style="Card.TFrame", padding=16)
        right.grid(row=0, column=1, sticky="nsew", padx=(8, 0))
        ttk.Label(right, text="Estado", style="Card.TLabel", font=("Segoe UI", 12, "bold")).pack(anchor="w")
        self.st = tk.Text(right, height=14, bg="#1b1f25", fg=TXT, relief="flat", font=("Consolas", 9), wrap="word")
        self.st.pack(fill="both", expand=True, pady=(8, 12))
        ttk.Button(right, text="Diagnosticar", command=self.refresh).pack(anchor="w")

    def log(self, m):
        self.st.insert("end", m + "\n"); self.st.see("end")

    def refresh(self):
        self.st.delete("1.0", "end")
        t = exe_target()
        self.log("ROOT: %s" % BASE)
        self.log("EXE: %s" % (os.path.basename(t) if os.path.exists(t) else "FALTA"))
        self.log("Admin: %s" % ("SI" if is_admin() else "NO"))
        for f in ["apdadrv.dll", "StrGene.dll"]:
            self.log("%s: %s" % (f, "OK" if os.path.exists(os.path.join(BASE, f)) else "FALTA"))

    def compat(self):
        t = exe_target()
        try:
            import winreg
            k = winreg.CreateKey(winreg.HKEY_CURRENT_USER, r"Software\Microsoft\Windows NT\CurrentVersion\AppCompatFlags\Layers")
            winreg.SetValueEx(k, t, 0, winreg.REG_SZ, "WIN7RTM HIGHDPIAWARE RUNASADMIN DISABLEDXMAXIMIZEDWINDOWEDMODE DISABLEFULLSCREENOPTIMIZATIONS DPIUNAWARE")
            winreg.CloseKey(k)
            messagebox.showinfo("OK", "Compatibilidad aplicada.")
        except Exception as e:
            messagebox.showerror("Error", str(e))
        self.refresh()

    def launch(self):
        t = exe_target()
        if not os.path.exists(t):
            messagebox.showerror("Error", "No hay AdjProg en la raiz del repo"); return
        if not is_admin():
            ctypes.windll.shell32.ShellExecuteW(None, "runas", sys.executable, '"%s"' % os.path.abspath(__file__), None, 1)
            return
        subprocess.Popen([t], cwd=BASE)

if __name__ == "__main__":
    App().mainloop()

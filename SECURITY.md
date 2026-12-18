# Security Policy

**Project:** [ricker72/Epson-Adjustment-Program](https://github.com/ricker72/Epson-Adjustment-Program)  
**Scope:** Community layer (scripts, panel, installer, diagnostics, documentation) and handling of third-party service binaries redistributed for personal use on equipment owned by the end user.

This repository is **not** an official Seiko Epson Corporation product. Security expectations differ for (A) our MIT-licensed layer and (B) third-party Adjustment Program binaries (`AdjProg*.exe`, `apdadrv.dll`, `StrGene.dll`, and related components).

---

## 1. Supported versions

| Component | Version identifier | Security fixes |
|:---|:---|:---|
| User layer (scripts, panel, Doctor USB, installer, docs) | SemVer `2.x` (see `layer/VERSION.json`) | Yes — current `2.x` branch on `main` |
| Motor (AdjProg kit) | `RAW 1.0.1.1` (see `motor/VERSION.json`) | **No** — third-party binary; we do not patch its internal logic |
| Legacy one-off scripts / experimental folders under `Motores/` | As shipped | Best-effort only |

Only the **latest commit on `main`** and **published GitHub Releases** for the layer are considered supported for vulnerability reports against *our* code.

---

## 2. What this project does and does not claim

### 2.1 Our layer (in scope for this policy)

- PowerShell / batch launchers and diagnostics (`Doctor-USB`, installers, compatibility helpers)
- Modern panel / wizard UI
- Documentation, tests for port classification, version metadata
- Packaging scripts (zip, Inno Setup project files) **authored in this repository**

### 2.2 Third-party motor (limited scope)

- `AdjProg.exe`, `AdjProg_Win10_x64ready.exe`, and companion DLLs are **not** authored by this project.
- We may document hashes, recommend antivirus scanning, and apply **external** compatibility measures (e.g. embedded application manifest, OS compatibility flags).
- We **cannot** provide vendor security patches for those binaries. Reports that only affect closed third-party code should still be sent so we can warn users, adjust documentation, or stop redistributing a known-bad build when feasible.

### 2.3 Explicit non-goals

- Official Epson warranty or support channels
- Guaranteeing that redistributed binaries are free of malware (users must verify)
- Remote EEPROM access over untrusted networks as a supported, hardened product feature

---

## 3. Reporting a vulnerability

**Please do not open a public GitHub Issue for security-sensitive findings** if they could enable remote code execution, supply-chain compromise, credential theft, or widespread abuse before a fix or advisory is ready.

### Preferred channel

1. Use GitHub **[Privately report a vulnerability](https://github.com/ricker72/Epson-Adjustment-Program/security/advisories/new)** (Security Advisories) if available on this repository.  
2. If that UI is unavailable, email the maintainer contact listed on the GitHub profile associated with **@ricker72**, with subject:

   `SECURITY: Epson-Adjustment-Program <short title>`

### Include in your report

- Description of the issue and affected paths/versions (`layer` SemVer, commit SHA, or Release tag)
- Impact (e.g. local privilege issues in *our* scripts, unsafe download guidance, path traversal in packaging scripts, weak permissions on install directory)
- Steps to reproduce (minimal, local preferred)
- Whether a public PoC already exists
- Your preferred credit name (or anonymous)

### What to expect

| Stage | Target |
|:---|:---|
| Acknowledgement | Within **7 days** |
| Initial assessment | Within **14 days** |
| Fix or advisory for layer issues | As soon as practical; we aim for **90 days** coordinated disclosure unless you agree otherwise |

We may decline reports that are purely theoretical, require unrealistic physical access already implied by running service tools as Administrator, or only restate known risks documented in `docs/DISCLAIMER.md` (e.g. “resetting counters can void warranty”).

---

## 4. Safe use recommendations (users)

1. **Download only from this GitHub repository or its Releases** — not third-party mirrors or random drive links.  
2. **Verify Release assets** when hashes are published (SHA-256).  
3. **Scan** executables and DLLs with up-to-date antivirus / Defender before first run.  
4. **Run as Administrator only when required** (AdjProg / installers). Prefer least privilege for documentation viewing.  
5. **Use a direct USB data cable** to the PC; avoid untrusted hubs when performing EEPROM-related operations.  
6. **Do not disable security products permanently** to “make AdjProg work”; use documented compatibility flags and USB diagnostics instead.  
7. **Treat SmartScreen / Authenticode warnings seriously** — unsigned third-party service tools will often trigger them; that is expected, not a reason to ignore malware alerts on *unexpected* files.  
8. **Keep Windows and printer firmware updated** for general platform security; note that some EcoTank firmware builds restrict network EEPROM access (see community tools documentation).  
9. **Physical pad maintenance** remains the user’s responsibility; counter reset does not remove ink saturation risk.  
10. **Session logs** written under `logs\` may contain printer model and port names — avoid sharing logs that include sensitive machine names if that matters in your environment.

---

## 5. Maintainer / development practices

- Prefer **explicit paths** under the repository root; avoid writing scripts that download and execute remote payloads without review.  
- Bootstrap or self-update scripts (if any) must pin to **known commits or Release assets** and should be reviewed carefully.  
- Do not commit secrets, certificates, or private keys. Signing scripts (`Firmar-Setup.ps1`) should read cert material from the local machine store or CI secrets, never from the git tree.  
- Automated tests under `tests\` should not require disabling system security features.  
- Document motor vs layer boundaries so users know what is MIT-licensed and what is third-party (`docs/ARCHITECTURE.md`, `LICENSE`).  
- When a malicious or trojanized third-party build is confirmed, remove or quarantine the asset from Releases and publish a short advisory in the Security tab or README.

---

## 6. Supply chain and third-party binaries

| Risk | Mitigation |
|:---|:---|
| Unofficial AdjProg builds from the internet | Ship only builds you control in Releases; publish hashes |
| DLL search order / sideloading | Keep `apdadrv.dll` / `StrGene.dll` beside the EXE; avoid untrusted working directories |
| Zone.Identifier (downloaded-from-Internet) blocks | Document `Unblock-File` only for files from *this* repo after hash check |
| Installer writing to `Program Files (x86)` | Require elevation; do not weaken ACLs to “Everyone Full Control” |
| PowerShell `ExecutionPolicy` | Prefer signed scripts or explicit `-File` launches from trusted paths; do not recommend permanently setting `Unrestricted` machine-wide |

---

## 7. Privilege and EEPROM safety

This tooling is designed for **local, owner-operated** printers. It often requires **Administrator** rights and can modify device-side counters.

- Mis-selecting the model or using a non-USB port can cause failed communication or, in adverse cases, bad EEPROM writes.  
- We document power-cycle and verification steps in the user manual and modern wizard; skipping them is a user operational risk, not a remote vulnerability.  
- Security reports about “anyone with admin on the PC can run AdjProg” are generally **out of scope** (equivalent to physical/admin control of the machine).

---

## 8. Scope summary for triage

| In scope | Out of scope |
|:---|:---|
| RCE or unexpected code execution in *our* PS1/BAT/Python packaging code | Bugs solely inside closed-source AdjProg with no layer involvement |
| Path traversal / unsafe extract in *our* zip/install scripts | Social engineering via unofficial Telegram/Drive copies |
| Cleartext secrets committed to git | Warranty loss from counter reset (documented) |
| Misleading security guidance in docs that causes unsafe downloads | Issues requiring already-compromised admin sessions |
| Proven trojanized binary shipped from *this* repo’s Releases | Feature requests for open-source EEPROM reimplementation |

---

## 9. Disclosure policy

- We prefer **coordinated disclosure**.  
- We will credit reporters who wish to be named.  
- We may publish a GitHub Security Advisory and release notes when a layer fix ships.  
- Public discussion of third-party motor malware indicators is encouraged **after** users have a safe download path.

---

## 10. Related documents

| Document | Purpose |
|:---|:---|
| [docs/DISCLAIMER.md](./docs/DISCLAIMER.md) | Legal disclaimer and user risk (Spanish) |
| [LICENSE](./LICENSE) | MIT for layer; motor excluded |
| [docs/ARCHITECTURE.md](./docs/ARCHITECTURE.md) | Motor vs layer versioning |
| [docs/STRUCTURE.md](./docs/STRUCTURE.md) | Repository layout |

---

**Last updated:** December 2026  
**Maintainer:** @ricker72

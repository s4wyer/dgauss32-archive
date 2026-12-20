# dgauss32-archive

Primary source archive and notes for the 2003 Windows XP `dgauss32.exe` synchronized degauss incident, recovered from an offline NNTP mirror of `comp.os.ms-windows.nt.admin.misc` by Sawyer W. Andrews (`s4wyer`).

In Windows XP RTM and SP1, an undocumented background service (`DGaussSched`, backed by `C:\WINDOWS\system32\dgauss32.exe`) issued a weekly VESA DDC/CI degauss command to attached CRT monitors at 03:00 Sunday local time. On standalone machines this was harmless. On domain-joined workstations synchronized to an Active Directory PDC Emulator via `w32time`, every CRT on a floor energized its degauss coil within the same second. With 5 to 7 workstations sharing a 20 A branch circuit, the overlapping PTC thermistor inrush current was enough to trip the breakers every Sunday morning.

Microsoft never published a Knowledge Base article for the behavior, though `dgauss32.exe` was quietly reduced to a no-op stub in Windows XP SP2.

`usenet-2003-04-13.txt` contains the original post from April 13, 2003, preserved verbatim with personal contact details stripped. `disable_dgauss32.reg` is the registry mitigation used on RTM/SP1 boxes to set `DGaussSched` to disabled (`0x4`).

Build note (Dec 2026): Based on follow-up checks against retail XP Professional SP1 ISOs, `dgauss32.exe` does not appear to have shipped in standard retail media. It was likely bundled exclusively in specific OEM or Volume License (VLK) enterprise deployment images (such as early-2003 Dell OptiPlex corporate builds).

Canonical writeup: https://sawyer.systems/dgauss32  
Zenodo archival note: https://doi.org/10.5281/zenodo.25429224

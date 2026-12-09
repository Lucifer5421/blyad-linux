#!/usr/bin/env python3
import re, subprocess, sys, tempfile, shutil
from pathlib import Path

MARKER = 'BLYAD-PERSIST'

def run(cmd):
    r = subprocess.run(cmd, capture_output=True, text=True)
    if r.returncode != 0:
        sys.stderr.write(r.stdout[-4000:])
        sys.stderr.write(r.stderr[-4000:])
        raise SystemExit(r.returncode)
    return r

def patch_grub(text):
    if MARKER in text:
        return text, False
    m = re.search(r"search\s+--no-floppy\s+--set=root\s+-l\s+'[^']+'", text)
    if not m:
        raise SystemExit('could not find search --set=root line in grub.cfg')
    old = m.group(0)
    inject = old + r"""

### BEGIN BLYAD-PERSIST ###
# Si existe una partición etiquetada BLYAD-OVRLY (creada por blyad-persist),
# se usa como overlay persistente: se guardan archivos, apps y configuraciones.
set ovl_dev=""
search --no-floppy --set=ovl_dev --label BLYAD-OVRLY
if [ -n "$ovl_dev" ]; then
  set persistargs="rd.live.overlay=LABEL=BLYAD-OVRLY rd.live.overlay.overlayfs=1"
else
  set persistargs=""
fi
### END BLYAD-PERSIST ###"""
    text = text.replace(old, inject, 1)
    # add persistargs to boot entries
    replacements = [
        ("linux /images/pxeboot/vmlinuz root=live:CDLABEL=Linux-45-x86_64  rd.live.image quiet rhgb",
         "linux /images/pxeboot/vmlinuz root=live:CDLABEL=Linux-45-x86_64  rd.live.image quiet rhgb ${persistargs}"),
        ("linux /images/pxeboot/vmlinuz root=live:CDLABEL=Linux-45-x86_64  rd.live.image rd.live.check quiet",
         "linux /images/pxeboot/vmlinuz root=live:CDLABEL=Linux-45-x86_64  rd.live.image rd.live.check quiet ${persistargs}"),
        ("linux /images/pxeboot/vmlinuz root=live:CDLABEL=Linux-45-x86_64  rd.live.image nomodeset vga=791 quiet rhgb",
         "linux /images/pxeboot/vmlinuz root=live:CDLABEL=Linux-45-x86_64  rd.live.image nomodeset vga=791 quiet rhgb ${persistargs}"),
    ]
    for a,b in replacements:
        if a in text:
            text = text.replace(a,b)
    # add explicit menu entry
    persist_entry = r"""
menuentry 'BlyadLinux (persistente: guarda tus cambios)' --class fedora --class gnu-linux --class gnu --class os {
	linux /images/pxeboot/vmlinuz root=live:CDLABEL=Linux-45-x86_64  rd.live.image quiet rhgb rd.live.overlay=LABEL=BLYAD-OVRLY rd.live.overlay.overlayfs=1
	initrd /images/pxeboot/initrd.img
}
"""
    needle = "menuentry 'Test this media & start Linux 45'"
    if needle in text and "modo persistente" not in text and 'persistente: guarda tus cambios' not in text:
        text = text.replace(needle, persist_entry + needle, 1)
    return text, True

def main():
    if len(sys.argv) != 2:
        print('usage: patch-iso-persistence.py ISO', file=sys.stderr); sys.exit(2)
    iso = Path(sys.argv[1])
    if not iso.exists():
        print(f'missing {iso}', file=sys.stderr); sys.exit(2)

    work = Path(tempfile.mkdtemp(prefix='blyad-iso-'))
    try:
        paths = ['/boot/grub2/grub.cfg','/EFI/BOOT/grub.cfg']
        changed = False
        for p in paths:
            out = work / p.lstrip('/')
            out.parent.mkdir(parents=True, exist_ok=True)
            r = subprocess.run(['osirrox','-indev',str(iso),'-extract',p,str(out)], capture_output=True, text=True)
            if r.returncode != 0:
                sys.stderr.write(r.stdout+r.stderr)
                raise SystemExit(3)
            s = out.read_text()
            s2, ch = patch_grub(s)
            if ch:
                out.write_text(s2)
                changed = True
                print(f'patched: {p}')
            else:
                print(f'already patched: {p}')
        if not changed:
            print('no changes needed')
            return
        out_iso = iso.with_suffix('.persist.iso')
        if out_iso.exists():
            out_iso.unlink()
        cmd = [
            'xorriso',
            '-indev', str(iso),
            '-outdev', str(out_iso),
            '-map', str(work/'boot/grub2/grub.cfg'), '/boot/grub2/grub.cfg',
            '-map', str(work/'EFI/BOOT/grub.cfg'), '/EFI/BOOT/grub.cfg',
            '-boot_image', 'any', 'replay',
            '-commit'
        ]
        run(cmd)
        out_iso.replace(iso)
        print('ok:', iso)
    finally:
        shutil.rmtree(work, ignore_errors=True)

if __name__ == '__main__':
    main()

# AppImage (`tlg-x86_64.AppImage`)

An x86_64 Linux AppImage wrapping the regular `tlg-linux-x86_64` package. It is built from the
same staged folder as the `.tar.gz` (`packaging/linux/package.sh`); no second build is involved.

## Building

```bash
# in port/, after packaging/linux/package.sh (or with dist/tlg-linux-x86_64.tar.gz present)
bash packaging/appimage.sh
```

`packaging/appimage.sh` needs `desktop-file-utils` and `squashfs-tools` for `appimagetool`, which
it downloads (release 1.9.1) unless `APPIMAGETOOL=/path/to/appimagetool` is set. Output:
`port/dist/tlg-x86_64.AppImage`. The CI `appimage` job in `.github/workflows/build.yml` runs it on
the `tlg-linux-x86_64` artifact of the `linux` job and uploads the AppImage as its own artifact.

## Layout

```
AppRun                      -> packaging/appimage/AppRun
tlg.desktop, tlg.png        -> menu entry and icon (packaging/icon or launcher/tlg.png)
usr/lib/tlg/                -> the complete tlg-linux-x86_64 folder (launcher, out/, scripts/, ...)
```

## How it runs

The AppImage squashfs is read-only, but the port writes generated files (`out/boot-linked.bin`,
`out/logs`, caches) and saves (`user/`) next to its launcher. So `AppRun`:

1. copies `usr/lib/tlg` into a writable folder on first start (and again when the AppImage's
   `VERSION` changes):
   `$TLG_APPIMAGE_DIR`, else `${XDG_DATA_HOME:-~/.local/share}/tlg-definitive`;
2. runs `The Last Guardian` from there: the launcher window by default, or the game directly when
   started with `--play` (for example from Steam).

`user/` (saves, `tlg.ini`, mods), `system_lib/` and generated files are never deleted by an
AppImage update: the copy only adds/replaces the program files. Optional PS4 firmware audio:
`<data folder>/system_lib/libSceNgs2.sprx`. `TLG_DATA_DIR` defaults to the data folder (NVIDIA
ICD cache of `tlg_vulkan.py`).

On systems where the AppImage cannot mount itself (no FUSE 2), run it with
`--appimage-extract-and-run` or `APPIMAGE_EXTRACT_AND_RUN=1`.

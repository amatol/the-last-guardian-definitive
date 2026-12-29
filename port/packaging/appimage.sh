#!/usr/bin/env bash
# Builds dist/tlg-x86_64.AppImage: the regular tlg-linux-x86_64 package wrapped with the AppImage
# runtime. Uses out/stage/tlg-linux-x86_64 from packaging/linux/package.sh, or unpacks
# dist/tlg-linux-x86_64.tar.gz (for example the artifact of the linux CI job) when the staged
# folder is missing. AppRun copies the read-only payload to a writable per-user folder
# ($TLG_APPIMAGE_DIR, default ${XDG_DATA_HOME:-~/.local/share}/tlg-definitive) and starts the
# launcher from there (see packaging/appimage/README.md).
# APPIMAGETOOL=/path/to/appimagetool uses an existing appimagetool instead of downloading 1.9.1.
set -euo pipefail
cd -- "$(dirname -- "$0")/../.."
# shellcheck source=port.env
source packaging/port.env
name=${TLG_PACKAGE_NAME:-$PORT_SLUG-linux-x86_64}
stage=${TLG_STAGE_DIR:-out/stage/$name}
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
if [[ ! -f "$stage/The Last Guardian" ]]; then
    tarball=dist/$name.tar.gz
    [[ -f $tarball ]] || { echo "Package first: bash packaging/linux/package.sh (or provide $tarball)" >&2; exit 1; }
    tar -C "$work" -xzf "$tarball"
    stage=$work/$name
fi
[[ -f "$stage/The Last Guardian" ]] || { echo "The $name package has no The Last Guardian executable" >&2; exit 1; }

appdir=$work/$PORT_SLUG.AppDir
mkdir -p "$appdir/usr/lib" "$appdir/usr/share/applications" \
    "$appdir/usr/share/icons/hicolor/256x256/apps"
cp -a "$stage" "$appdir/usr/lib/tlg"
install -m755 packaging/appimage/AppRun "$appdir/AppRun"
install -m644 packaging/appimage/tlg.desktop "$appdir/$PORT_SLUG.desktop"
install -m644 "launcher/$PORT_ICON.png" "$appdir/$PORT_SLUG.png"
ln -s "$PORT_SLUG.png" "$appdir/.DirIcon"
install -m644 packaging/appimage/tlg.desktop "$appdir/usr/share/applications/$PORT_SLUG.desktop"
install -m644 "launcher/$PORT_ICON.png" "$appdir/usr/share/icons/hicolor/256x256/apps/$PORT_SLUG.png"

appimagetool=${APPIMAGETOOL:-}
if [[ -z $appimagetool ]]; then
    appimagetool=$work/appimagetool-x86_64.AppImage
    curl -fsSL --retry 3 -o "$appimagetool" \
        https://github.com/AppImage/appimagetool/releases/download/1.9.1/appimagetool-x86_64.AppImage
    chmod +x "$appimagetool"
fi
mkdir -p dist
out=$PWD/dist/$PORT_SLUG-x86_64.AppImage
# No FUSE on CI runners: the appimagetool AppImage extracts itself and runs from there.
ARCH=x86_64 APPIMAGE_EXTRACT_AND_RUN=1 "$appimagetool" --no-appstream "$appdir" "$out"
ls -lh "$out"

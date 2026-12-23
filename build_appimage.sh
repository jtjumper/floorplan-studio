#!/bin/bash
set -e

# Simple AppImage builder for FloorPlan Studio
# Requires: python3, pip, pyinstaller, appimagetool

APP_NAME="FloorPlanStudio"
VERSION="1.0.0"

echo "Installing build dependencies..."
pip install --user pyinstaller PySide6

echo "Building standalone binary with PyInstaller..."
pyinstaller --name "$APP_NAME" \
    --windowed \
    --onefile \
    --clean \
    --noconfirm \
    floorplan.py

# Create AppDir
APPDIR="$APP_NAME.AppDir"
rm -rf "$APPDIR"
mkdir -p "$APPDIR/usr/bin" "$APPDIR/usr/share/applications" "$APPDIR/usr/share/icons/hicolor/256x256/apps"

cp "dist/$APP_NAME" "$APPDIR/usr/bin/"

# Desktop file
cat > "$APPDIR/$APP_NAME.desktop" << EOF
[Desktop Entry]
Name=FloorPlan Studio
Exec=$APP_NAME
Icon=$APP_NAME
Type=Application
Categories=Graphics;Utility;
EOF

# Simple icon (placeholder - you can replace with a real PNG)
# For a real build, put a 256x256 PNG named FloorPlanStudio.png in the icons dir
echo "Note: Add a proper icon at $APPDIR/usr/share/icons/hicolor/256x256/apps/$APP_NAME.png"

# AppRun
cat > "$APPDIR/AppRun" << 'EOF'
#!/bin/bash
HERE="$(dirname "$(readlink -f "${0}")")"
exec "$HERE/usr/bin/FloorPlanStudio" "$@"
EOF
chmod +x "$APPDIR/AppRun"

echo "Creating AppImage..."
if command -v appimagetool >/dev/null 2>&1; then
    appimagetool "$APPDIR" "${APP_NAME}-${VERSION}-x86_64.AppImage"
    echo "Done: ${APP_NAME}-${VERSION}-x86_64.AppImage"
else
    echo "appimagetool not found. Download it from:"
    echo "https://github.com/AppImage/AppImageKit/releases"
    echo "Then re-run this script."
    echo "AppDir is ready at: $APPDIR"
fi

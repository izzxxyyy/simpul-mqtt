# App icon

The SVGs are the source. To change the icon:

1. Edit `icon.svg` (full icon), `icon_foreground.svg` (Android adaptive
   foreground: the mark only, inside the centre 66%; no extra inset is added) and
   `icon_monochrome.svg` (Android 13 themed icon: one colour).
2. Render each to a 1024×1024 PNG with a transparent background, e.g. with
   Chrome:

   ```sh
   for n in icon icon_foreground icon_monochrome; do
     "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" --headless=new \
       --default-background-color=00000000 --window-size=1024,1024 \
       --screenshot="$PWD/assets/icon/$n.png" "file://$PWD/assets/icon/$n.svg"
   done
   ```

3. Regenerate the platform icons: `dart run flutter_launcher_icons`.

`icon.png` is also used by `scripts/package_linux.sh`.

# Silverskin SDDM — Buddy-List Sign On Window

A white Sign On window on the chrome wallpaper: users listed under a black header bar, a big clock, and pill buttons.

![screenshot-1-login.png](screenshots/screenshot-1-login.png)

Part of **[Silverskin](https://github.com/numbpill3d/silverskin)**, an early-2000s white-skin suite for KDE Plasma 6.

The login screen that matches the Silverskin desktop: a small white Sign On window floating over the steel-cable wallpaper, laid out like an old buddy list.

  • Users: listed under a black "Users ▼" header bar. Click a name and the screen name fills in.
  • A big clock and date, thin-ruled Screen name and Password fields, a session switcher, and a black Sign On button.
  • Sleep, Restart and Shut Down buttons along the status strip.
  • Clear feedback: "Sign-on failed. Check the password." on a wrong password, and if the login service doesn't answer within 12 seconds it tells you instead of spinning forever.
  • Fonts are bundled (DejaVu), so it looks the same on any machine.

Requires SDDM 0.21 or newer with the Qt 6 greeter (the default on current Plasma 6 distros).

Preview it without logging out:
  sddm-greeter-qt6 --test-mode --theme /usr/share/sddm/themes/silverskin
(In test mode the Sign On button can't log you in; that's normal.)

Tested on Plasma 6.8 (Wayland, Arch Linux). Made for Plasma 6; it will not load on Plasma 5.

## Install

System Settings → Colors & Themes → Login Screen (SDDM) → Get New… → "Silverskin", then select it and Apply.
By hand: sudo tar -xzf silverskin-sddm-1.0.tar.gz -C /usr/share/sddm/themes/ and set Current=silverskin under [Theme] in /etc/sddm.conf.d/kde_settings.conf.

Release archive: see [Releases](https://github.com/numbpill3d/silverskin-sddm/releases).

## More screenshots

![screenshot-2-closeup.png](screenshots/screenshot-2-closeup.png)

## The Silverskin Suite

Every part is its own upload, so you can take the whole look or just the pieces you like.
  • Global Theme ........ https://github.com/numbpill3d/silverskin-global
  • Plasma Style ........ https://github.com/numbpill3d/silverskin-plasma
  • Window Decorations .. https://github.com/numbpill3d/silverskin-aurorae
  • Colors .............. https://github.com/numbpill3d/silverskin-colors
  • Kvantum ............. https://github.com/numbpill3d/silverskin-kvantum
  • Icons ............... https://github.com/numbpill3d/silverskin-icons
  • Cursors ............. https://github.com/numbpill3d/silverskin-cursors
  • Login Screen (SDDM) . https://github.com/numbpill3d/silverskin-sddm
  • Splash Screen ....... https://github.com/numbpill3d/silverskin-splash
  • Konsole and kitty ... https://github.com/numbpill3d/silverskin-terminal
  • Wallpaper ........... https://github.com/numbpill3d/silverskin-wallpaper
  • Player widget ....... https://github.com/numbpill3d/silverskin-player
  • Meter widget ........ https://github.com/numbpill3d/silverskin-meter
  • Boot splash ......... https://github.com/numbpill3d/silverskin-plymouth
Everything, plus matching vim, btop, Halloy and Spotify (spicetify) skins and the build scripts: https://github.com/numbpill3d/silverskin

## Changelog

- 1.0: first release.

## License

GPL-3.0-or-later (theme) · Bitstream Vera / DejaVu licence (bundled fonts). Made by splicer scorn (voidrane).

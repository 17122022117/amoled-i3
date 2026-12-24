# amoled-i3

A pure black i3 setup with a Quickshell bar, matching app themes and live dictation.

![Desktop](screenshots/desktop.png)

| Dashboard | Media |
|---|---|
| ![Dashboard](screenshots/dashboard.png) | ![Media](screenshots/media.png) |
| **Notifications** | **Launcher** |
| ![Notifications](screenshots/notifications.png) | ![Launcher](screenshots/rofi.png) |

## Install

Made for Arch with i3 4.20 or newer on X11.

```sh
git clone https://github.com/17122022117/amoled-i3
cd amoled-i3
./install.sh
```

It adds one line to your i3 config and turns off i3's own bar. Keys you already use are not changed. Your old files are backed up, and `./uninstall.sh` puts them back.

On other distros, install the packages listed in `install.sh` yourself and run `./install.sh --no-packages`.

If you use polybar or dunst, remove them from your i3 config. This replaces both.

## Keys

| Key | Opens |
|---|---|
| Mod+p | Launcher |
| Mod+n | Notifications |
| Mod+m | Media and volume |
| Mod+d | Dashboard |

The default i3 config already uses Mod+d, so there you open the dashboard by clicking the CPU pill, or change the key in `~/.config/i3/amoled.conf`.

## Dictation

![Dictation](screenshots/dictation.gif)

Text is typed as you talk and corrects itself. It runs on your own GPU, nothing is sent online.

```sh
./voice/install.sh
```

Tap **Mod+x** to start, talk, tap it again to stop. **Mod+Shift+x** cancels.

This builds [voxtype](https://github.com/peteonrails/voxtype) 1.3.2 with a [patch](voice/live-typing.patch) that fixes repeated and missing words in live typing. The build takes a few minutes. The default model needs about 1.6 GB of video memory. For a slower GPU, pick a smaller one:

```sh
./voice/install.sh small.en
```

Other languages: change `language` in `~/.config/voxtype/config.toml`, and don't use an `.en` model.

## Notes

- Colors, font and monitor: `~/.config/quickshell/Theme.qml`
- Themed: Quickshell, i3, rofi, alacritty, btop, fastfetch, Mousepad, GTK and Qt apps
- For Qt apps, add `export QT_QPA_PLATFORMTHEME=qt6ct` to `~/.xprofile` or `~/.xinitrc`
- GPU stats in the dashboard need an NVIDIA card
- Windows VM button: shows up if libvirt has a VM named `win11` (change it in `~/.config/quickshell/services/Vm.qml`). Click to start it and open [Looking Glass](https://looking-glass.io), right-click twice to shut it down. The VM and `looking-glass-client` are not set up by this repo
- The tray shows only modern tray icons. For the network icon, start `nm-applet --indicator`
- If an app's tray icon is missing, start it with `~/.config/quickshell/scripts/after-tray.sh <app>`
- Wallpaper: [wallhaven po55pp](https://wallhaven.cc/w/po55pp)

## License

MIT. The voxtype patch is based on voxtype, also MIT.

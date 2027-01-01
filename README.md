# sharefit

[![Checks](https://github.com/pmpfl/sharefit/actions/workflows/checks.yml/badge.svg)](https://github.com/pmpfl/sharefit/actions/workflows/checks.yml)
[![Security](https://github.com/pmpfl/sharefit/actions/workflows/security.yml/badge.svg)](https://github.com/pmpfl/sharefit/actions/workflows/security.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

**Connect to your Mac with Screen Sharing and get a desktop that fits your MacBook.**

![Without sharefit, an ultrawide desktop is squeezed onto the MacBook. With sharefit, it fills the screen.](docs/before-after.svg)

When you connect to a Mac mini with a big or ultrawide monitor, Apple's Screen Sharing shows that whole monitor,
squeezed onto your laptop. sharefit runs on the Mac you connect **to**. When you connect, it switches to a screen in
your MacBook's shape. When you disconnect, your monitor goes back to normal.

## Do you need it?

If **both** Macs have Apple silicon and macOS 14 or later, try Apple's
[High Performance mode](https://support.apple.com/guide/mac-help/mchl1883115d/mac) first. It adapts the resolution by
itself, and you don't need sharefit.

sharefit is for everyone else: **Intel MacBooks**, and connections that have to use Standard mode.

## Install

On the Mac you connect to, with [Xcode or Apple's command line tools](https://developer.apple.com/xcode/resources/):

```bash
git clone https://github.com/pmpfl/sharefit.git
cd sharefit
./install.sh macbook-pro-15-2015
```

Use the name of **your** MacBook:

| Name | MacBook | Size |
|---|---|---|
| `macbook-12` | 12-inch | 1280x800 |
| `macbook-air-13` | Air 13-inch, up to M1 | 1440x900 |
| `macbook-air-13-m2` | Air 13-inch, M2 or later | 1470x956 |
| `macbook-air-15` | Air 15-inch | 1710x1107 |
| `macbook-pro-13` | Pro 13-inch | 1440x900 |
| `macbook-pro-14` | Pro 14-inch | 1512x982 |
| `macbook-pro-15-2015` | Pro 15-inch, 2012 to 2015 | 1440x900 |
| `macbook-pro-15` | Pro 15-inch, 2016 to 2019 | 1680x1050 |
| `macbook-pro-16-intel` | Pro 16-inch, Intel | 1792x1120 |
| `macbook-pro-16` | Pro 16-inch, Apple silicon | 1728x1117 |

Not in the list, or you changed the scaling? Use a size, such as `./install.sh 1920x1200`. This command, run on the
MacBook, shows the right one:

```bash
system_profiler SPDisplaysDataType | grep -E "UI Looks like|Resolution"
```

Now connect with Screen Sharing as usual. The screen changes after a few seconds.

## Change the size

```bash
cd ~/"Library/Application Support/sharefit"
./sharefit use macbook-pro-14
./sharefit use macbook-pro-14 --no-retina   # less sharp, but faster on a slow connection
./sharefit status
```

The change also works while you are connected. `./sharefit test` shows the screen for 5 seconds, without a connection.

## Uninstall

```bash
./uninstall.sh
```

## Good to know

- **It uses a private Apple feature** (`CGVirtualDisplay`), so a macOS update could break it. If that happens, Screen
  Sharing still works, just without the fitted screen.
- **Tested on one setup so far:** an M6 Mac mini on macOS 27 with one ultrawide monitor, used from a 2015 MacBook Pro.
  It should run on macOS 13 or later. [Tell me](https://github.com/pmpfl/sharefit/issues) how it goes on yours.
- **High Performance mode:** sharefit is designed to step aside when another display appears, but this is not tested with
  a real High Performance connection yet.
- **One size at a time.** It can't tell which MacBook connected.
- Your open windows may move when the screen changes size.
- It works after you log in, not on the login screen.

## Is it safe?

sharefit opens no network ports, never sees your password and needs no admin rights. Apple's Screen Sharing still does
the connection and the login. To connect from outside your home, use a VPN, and don't open Screen Sharing to the
internet.

## How it works

1. macOS starts a process called `ScreensharingAgent` when someone connects. sharefit checks for it every 2 seconds.
2. It starts a small child process that creates a virtual display and makes your real monitors mirror it. That leaves
   one desktop, so it is the only thing Screen Sharing shows.
3. About 10 seconds after you disconnect, it ends the child process, and macOS restores your monitors. The same happens
   if sharefit crashes, so you can't get stuck.

Want to help? See [CONTRIBUTING.md](CONTRIBUTING.md).

## License

[MIT](LICENSE)

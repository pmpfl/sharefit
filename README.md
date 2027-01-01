# sharefit

[![Checks](https://github.com/pmpfl/sharefit/actions/workflows/checks.yml/badge.svg)](https://github.com/pmpfl/sharefit/actions/workflows/checks.yml)
[![Security](https://github.com/pmpfl/sharefit/actions/workflows/security.yml/badge.svg)](https://github.com/pmpfl/sharefit/actions/workflows/security.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

**Connect to your Mac with Screen Sharing and get a desktop that fits your MacBook.**

![Without sharefit, an ultrawide desktop is squeezed onto the MacBook. With sharefit, it fills the screen.](docs/before-after.svg)

When you connect to a Mac mini with a big or ultrawide monitor, Apple's Screen Sharing shows that whole monitor,
squeezed onto your laptop: the wrong resolution, tiny text and black bars. sharefit runs on the Mac you connect **to**.
When you connect, it switches to a virtual display in your MacBook's shape. When you disconnect, your monitor goes back
to normal.

## Install

On the Mac you connect **to**, open Terminal and paste:

```bash
curl -fsSL https://raw.githubusercontent.com/pmpfl/sharefit/main/install.sh | bash
```

It asks which MacBook you have, and that's it. Connect with Screen Sharing as usual, and the screen changes after a few
seconds. No Xcode, no admin password.

| To do this | Run |
|---|---|
| Choose another MacBook or size | `~/.sharefit/sharefit setup` |
| Use a faster, less sharp screen | `~/.sharefit/sharefit use macbook-pro-14 --no-retina` |
| See what is going on | `~/.sharefit/sharefit status` |
| Try the screen for 5 seconds | `~/.sharefit/sharefit test` |
| Update | paste the install command again |
| Remove it | `~/.sharefit/sharefit uninstall` |

<details>
<summary>Install without questions, or from source</summary>

Add the MacBook name or a size at the end:

```bash
curl -fsSL https://raw.githubusercontent.com/pmpfl/sharefit/main/install.sh | bash -s -- macbook-pro-14
```

Names: `macbook-12`, `macbook-air-13` (up to M1), `macbook-air-13-m2` (M2 or later), `macbook-air-15`,
`macbook-pro-13`, `macbook-pro-14`, `macbook-pro-15-2015` (2012 to 2015), `macbook-pro-15` (2016 to 2019),
`macbook-pro-16-intel`, `macbook-pro-16` (Apple silicon).

From source, with Xcode installed:

```bash
git clone https://github.com/pmpfl/sharefit.git
cd sharefit
swift run -c release sharefit setup
```

Each release is built by GitHub Actions. To check that a download came from this code:
`gh attestation verify sharefit.zip --repo pmpfl/sharefit`

</details>

## Questions

### Why does Mac Screen Sharing not match my MacBook's resolution?

In Standard mode, Screen Sharing shows the remote Mac's own monitor and scales it to your window. If that monitor is
ultrawide, or just a different shape, you get black bars and small text. sharefit gives the remote Mac a screen in the
right shape while you are connected.

### Do I need it if both Macs have Apple silicon?

Probably not. With Apple silicon and macOS 14 or later on **both** Macs, use Apple's
[High Performance mode](https://support.apple.com/guide/mac-help/mchl1883115d/mac), which adapts the resolution by
itself. sharefit is for **Intel MacBooks** and for connections that have to use Standard mode.

### Does it work on a headless Mac mini, with no monitor?

It should, because it creates its own screen, but I have not tested it. Please tell me if you try.

### Can I connect from an iPad, Windows or another VNC app?

sharefit reacts to Apple's Screen Sharing server, which VNC apps also use, so it should work. Pick a size that fits your
device, such as `~/.sharefit/sharefit use 1366x1024`. Only tested with Apple's Screen Sharing app.

### My MacBook is not in the list. Which size do I use?

Run this on the MacBook, and use the "UI Looks like" size:

```bash
system_profiler SPDisplaysDataType | grep -E "UI Looks like|Resolution"
```

### How is it different from BetterDisplay or a dummy HDMI plug?

[BetterDisplay](https://github.com/waydabber/BetterDisplay) is a full display manager and also has virtual screens. A
dummy plug fakes a monitor all the time. sharefit does one thing: it adds the right screen when you connect, and removes
it when you disconnect.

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
2. It starts a small child process that creates a virtual display (`CGVirtualDisplay`) and makes your real monitors mirror it. That leaves
   one desktop, so it is the only thing Screen Sharing shows.
3. About 10 seconds after you disconnect, it ends the child process, and macOS restores your monitors. The same happens
   if sharefit crashes, so you can't get stuck.

Want to help? See [CONTRIBUTING.md](CONTRIBUTING.md).

## License

[MIT](LICENSE)

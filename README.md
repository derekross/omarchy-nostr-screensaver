# Nostr Screensaver

A screensaver for [Omarchy](https://omarchy.org), made to go with the
[Nostr Purple](https://github.com/derekross/omarchy-nostr-purple-theme) theme.
Nostr event text falls down the screen and forms, in turn, the Nostr ostrich, a
relay network, "cypherpunks write code" and the secp256k1 curve.

Colors come from the current theme, so it is purple with Nostr Purple and
matches any other theme too. Any key, click, scroll or mouse movement closes it.

![Nostr Screensaver](preview.gif)

The preview is sped up: each scene really lasts about 26 seconds.

## Install

Add the plugin, then turn Omarchy's own screensaver off so both don't start:
in `~/.config/omarchy/shell.json`, set `idle.screensaver` to `0`.

```bash
omarchy plugin add https://github.com/derekross/omarchy-nostr-screensaver --enable
```

It starts after 150 seconds without input (`startAfter` in `Service.qml`). It
stays off while Omarchy is set to stay awake, while an app is keeping the
screen on, and while `omarchy toggle screensaver` is off. The lock still
happens at `idle.lock`.

To see it now:

```bash
~/.config/omarchy/plugins/derekross.nostr-screensaver/bin/nostr-screensaver
```

_System > Screensaver_ in the Omarchy menu still shows Omarchy's own.

## Undo

Set `idle.screensaver` back to `150`, then:

```bash
omarchy plugin disable derekross.nostr-screensaver
```

## Changing it

The animation is `saver/saver.frag`. After editing it, rebuild it with
`/usr/lib/qt6/bin/qsb --qt6 -o saver.frag.qsb saver.frag` (from `qt6-shadertools`).
`saver/masks.png` holds the four drawings side by side, white on black.

## Credits

The ostrich is from [mbarulli/nostr-logo](https://github.com/mbarulli/nostr-logo),
released under CC0. MIT; see [LICENSE](LICENSE).

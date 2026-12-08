# Koi Pond

A Japanese koi pond for Omarchy, seen from above. Koi in kohaku red,
yamabuki gold and white glide between lily pads and lotus blossoms. There are
two animated backgrounds, made for this theme as 45-second seamless loops:
the pond in daylight, and the pond at night under the moon, with paper
lanterns drifting on the water.

![Koi Pond](preview.png)

## Install

```bash
omarchy theme install https://github.com/ricardopera/omarchy-koi-pond-theme
```

You can also open the Omarchy menu (`Super + Space`), choose
*Install > Style > Theme* and paste the URL. Either way, the theme is applied
as soon as it is installed.

### With the animated lock screen

The night pond can be your lock screen too, with ripples on the water as you
type. That part is a separate shell plugin,
[Koi Pond Lock](https://github.com/ricardopera/omarchy-koi-pond-lock). One line
installs both:

```bash
omarchy theme install https://github.com/ricardopera/omarchy-koi-pond-theme && omarchy plugin add https://github.com/ricardopera/omarchy-koi-pond-lock --enable
```

Only one lock screen can be active. If you already use another lock plugin,
read the plugin's README first.

## Backgrounds

![Koi Pond by day](backgrounds/1-koi-pond-day.jpg)
![Koi Pond at night](backgrounds/2-koi-pond-night.jpg)

Each background ships the way Omarchy's own themes ship theirs: a still image,
its loop in `backgrounds/loops/` and a 3-second intro in `backgrounds/intros/`.
The wallpaper engine plays the loop over the still, and the intro when you
switch to the theme. Pick day or night in the background switcher
(`Super + Ctrl + Space`), or flip between them with `omarchy theme bg next`.

- With Hyprland animations off, the still stays on screen.
- To skip the intros: `omarchy theme bg intro disable`.

## Palette

Deep jade water, kohaku red, yamabuki gold, lily-pad green and lotus pink.
The accent is `#e8673a`, the background `#0e1a1b` and the foreground `#e6dfcf`.
See [colors.toml](colors.toml) for the rest.

## Lock Explorer design

If you use [Lock Explorer](https://github.com/SirJul1337/omarchy-lock-explorer)
rather than the Koi Pond Lock plugin, `extras/lock-explorer/KoiPond.qml` is a
Koi Pond design for it. It plays the night loop from this theme behind the
clock, with ripples as you type. Copy it into Lock Explorer's designs folder
and pick it in Lock Explorer:

```bash
mkdir -p ~/.config/omarchy/lock-designs
cp ~/.config/omarchy/themes/koi-pond/extras/lock-explorer/KoiPond.qml ~/.config/omarchy/lock-designs/
```

## Remove

```bash
omarchy theme remove koi-pond
```

## Credits

The backgrounds are original renders from a WebGL shader written for this
theme. They contain no stock photos and no AI-generated images. MIT licensed;
see [LICENSE](LICENSE).

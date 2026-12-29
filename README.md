# Weather Widget for Omarchy

Current weather and the next three readings from Open-Meteo, as a glass desktop card on the monitor named by `targetScreen` in `~/.config/omarchy/weather-widget.json` (second screen, then first, when it is absent). Changes apply without a shell restart.

## Look and placement

The card sits in the left column of the DP-4 widget grid (photo frame, Weather, System), 16px below the photo frame. `Glass.qml` is the token file shared with the other desktop widgets: Aether background at 58% alpha over compositor blur (a Hyprland layer rule installed by arch-setup), 1.2× body text, every colour from the live palette.

- Header: the place, then the condition, humidity (󰖎) and wind (󰖝).
- The temperature large beside a Material weather glyph for the condition, and three tiles for the readings three, six and nine hours ahead.
- Auto-Hide (left edge, 14px reveal strip, 6×80 handle, 700ms delay) and Pin (Overlay layer); both persist in `~/.local/state/omarchy/weather-widget/settings.json`. Motion follows Omarchy's animation setting.

## Data

`bin/weather-widget refresh` asks Open-Meteo and writes `~/.local/state/omarchy/weather-widget/state.json`; the widget refreshes every 15 minutes. A failed check never invents weather: it keeps the last real reading, marked "last known", or shows "Weather unavailable" when there is none.

## Tests

`python3 -m unittest discover -s tests`

## Staying clickable over a video wallpaper

While a video wallpaper plays, Omarchy shows a transparent full-screen `omarchy-background` window on the same bottom layer as the desktop widgets, to catch desktop double-clicks. Hyprland stacks windows in a layer by the order they appear, so whenever that catcher appears after the widget it sits on top and swallows every click. `StayClickable.qml` watches Hyprland's `openlayer>>omarchy-background` event and, 150ms later, moves the widget to the background layer for 80ms and back, which puts it on top of the bottom layer again. Pinned widgets are on the overlay layer and are unaffected. `StayClickable.qml` is identical in all six desktop widgets.

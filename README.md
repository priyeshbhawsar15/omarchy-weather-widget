# Weather Widget for Omarchy

Current weather and the next three readings from Open-Meteo, as a glass desktop card on monitor DP-4.

## Look and placement

The card sits in the left column of the DP-4 widget grid (photo frame, Weather, System), 16px below the photo frame. `Glass.qml` is the token file shared with the other desktop widgets: Aether background at 58% alpha over compositor blur (a Hyprland layer rule installed by arch-setup), 1.2× body text, every colour from the live palette.

- Header: the place, then the condition, humidity (󰖎) and wind (󰖝).
- The temperature large beside a Material weather glyph for the condition, and three tiles for the readings three, six and nine hours ahead.
- Auto-Hide (left edge, 14px reveal strip, 6×80 handle, 700ms delay) and Pin (Overlay layer); both persist in `~/.local/state/omarchy/weather-widget/settings.json`. Motion follows Omarchy's animation setting.

## Data

`bin/weather-widget refresh` asks Open-Meteo and writes `~/.local/state/omarchy/weather-widget/state.json`; the widget refreshes every 15 minutes. A failed check never invents weather: it keeps the last real reading, marked "last known", or shows "Weather unavailable" when there is none.

## Tests

`python3 -m unittest discover -s tests`

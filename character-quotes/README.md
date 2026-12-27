# Character Quotes

One quote, a small illustration and a source credit. Designed for a single
quadrant of an 800 × 480 e-paper screen. The same markup centres the panel
when shown full-screen.

![Character Quotes starter card](preview.svg)

## Install on LaraPaper

1. In **Plugins → Add … → Add Recipe**, name the recipe **Character Quotes**,
   select **Static**, then select **Create Recipe**.
2. Open the new recipe. Paste the contents of [data.json](data.json) into
   **Data Payload** and save the settings.
3. Select **Liquid** under **Markup**. Paste [markup.liquid](markup.liquid)
   into **Responsive** and use the Save button below the editor.
4. Reload and choose **Preview**. You should see a quote and its illustration.
5. In **Playlists**, use **Item actions → Edit layout** on a 2×2 mashup.
   Choose **Character Quotes** in one slot and save. A new playlist needs an
   active item before the device can display it.

The screen changes on the first render after a time boundary. A device
refresh every five minutes will show the same quote throughout the hour.
The recipe does not wake the device or call an external service.

## Make it yours

Each item in `quotes` or `thursday` uses the same five fields in order.

```json
["Put the hard part on the bench first.", "The Builder", "First things first", "Workshop", "flask"]
```

| Field | Where it appears |
| --- | --- |
| Quote | Main text. Aim for 85 characters or fewer. |
| Speaker | Bottom left |
| Theme | Small heading above the quote |
| Source | Bottom right |
| Art key | Looks up an illustration in `art`. Use an empty string for text alone. |

Add, remove or reorder rows to choose people and balance themes. The included
illustrations are `rocket`, `book` and `flask`. Each entry in `art` contains
two SVG path strings on a 140 × 140 canvas. The first is filled using the
even-odd rule and the second is stroked. Text and path values are escaped.

- **hours_per_quote** accepts a positive whole number of hours. Use `1` for
  hourly or `24` for daily rotation. Divisors of 24 keep changes aligned with midnight.
- **clock** supports `UTC` and `Europe/London`. London follows the last-Sunday
  rules for March and October. Its spring clock change skips one slot and its
  autumn clock change holds one slot twice.
- **thursday** replaces the main list on Thursdays. Use `[]` to use the main
  list every day. Each list advances independently and repeats after its last
  entry. Selection follows the clock, so a sleeping device may miss some rows.

The sample lines and speakers are fictional. Keep personal collections on
your own instance or outside the repository. Share only material you have
permission to distribute.

## Test a collection

With Ruby and the Liquid gem installed, run these commands from this directory.

```sh
gem install liquid -v 5.8.7
ruby test.rb
ruby test.rb /path/to/quotes.private.json
```

The checks exercise every supplied row, two weeks of simulated refreshes,
the winter and summer Thursday boundaries, text escaping and both supported
payload shapes. Check the final layout in LaraPaper after changing text or art.

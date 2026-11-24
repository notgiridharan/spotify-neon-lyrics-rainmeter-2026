# Spotify Neon Lyrics for Rainmeter

A real-time synced lyrics panel for Spotify Desktop using WebNowPlaying and LRCLIB.

- Modern neon aesthetic
- Real-time synced LRC lyric parsing
- Lightweight (no Spotify API tokens required)
- Designed for 2026 desktop setups

Official Website: https://spotifyneonlyrics.wixsite.com/neonlyrics

Premium $2.50: https://neonlyrics.gumroad.com/l/neonlyricspremium

## What's new in 5.0

Just the lyrics on your screen, nothing else, and they stay there while you game or work.

- **Wrong lyrics? Pick another match** — the ⇄ corner button (or right-click → *Wrong lyrics?*) shows the next LRCLIB result;
  *Settings → Lyrics* lets you go back and forth or **search with your own words**. Your pick is **remembered for that song**.
- **Real word-by-word timing** — lyrics with word timestamps (enhanced LRC) light each word exactly when it's sung.
- **Works over games and fullscreen apps** — on by default (*Settings → More*). Use *Borderless* or *Windowed* mode in the game;
  exclusive fullscreen hides every desktop overlay. The **Game overlay** preset (Layout tab) sets 2 lines, click-through and a locked position.
- **Black & White by default** — white text with a dark outline, readable on any background. The other themes are one click away.
- **Better matching** — results are ranked by synced lyrics, artist, title and song length; a looser search runs if the exact one finds nothing.
- **Lighter** — the skin only redraws when something changes, so it costs next to nothing while you play.
- **Redesigned settings** — sidebar with 8 tabs: Layout · Style · Box · Motion · Lyrics · Saved · More · About.
- **Four corner buttons** — ⇄ next match · ⚙ settings · ↖ click-through · ⏻ close. While click-through is on, hover the top-right corner to bring them back.
- Status messages fade out by themselves.

## What's new in 4.x

- **Lyrics Only mode** — just the text: no box, no border, no branding
- **Live settings panel** — every change applies instantly (no Apply button), opens beside the lyrics
- **Box themes** — Neon, Glass and AMOLED (from the original skin), corner styles and size presets
- **Customizable** — layout mode (Lyrics only / Card / Now playing), **1-11 lyric lines**, alignment, size, width, spacing,
  fonts, 8 themes, glow, shadow, box opacity and corner radius
- **Smooth scrolling** and **word-by-word glow** (both optional), **fade between songs**
- **Status messages** — Searching / No lyrics found / Instrumental / Can't reach the lyrics service
- **Saved layouts** (name them, up to 6) and **per-song timing offsets**
- **Always reachable settings** — ⚙ (settings), click-through and power (close) buttons appear in the top-right corner after hovering for 2 seconds (always visible when click-through is on)
- **20 scripts supported** with an automatic font for the song's language (Tamil, Hindi, Japanese, Korean, Chinese, Thai, Arabic, Cyrillic…) — see [Languages](#languages)
- Preview lyrics when nothing is playing, so you can style it without Spotify running
- Lyrics are fetched **once per track change** (retried up to 3×) instead of polling LRCLIB
- **Calm idle state** — when Spotify isn't open you get a small faded message, not flashing sample lyrics
- **Close from the skin** — hover the lyrics → x (or the power button under ⚙); two clicks to confirm
- **Debug log** — one toggle gives you a log file to attach to bug reports

See [CHANGELOG.md](CHANGELOG.md) for the full list.

## Links

- Quick setup guide (video): https://www.youtube.com/watch?v=TNNlO35z9I8
- Rainmeter forum thread: https://forum.rainmeter.net/viewtopic.php?t=45826
- GitHub (original project): https://github.com/SpiritFlux/spotify-neon-lyrics-rainmeter-2026
- Releases: https://github.com/SpiritFlux/spotify-neon-lyrics-rainmeter-2026/releases/tag/SpotifyNeonLyricsv3

The same links are in the skin: **Settings → About**.

## Languages

- **Interface (Settings panel, messages):** English only for now.
- **Lyrics:** any language LRCLIB has lyrics for and Windows can draw — **20 scripts** (hundreds of languages):
  Latin (incl. accents / Vietnamese), Cyrillic, Greek, Armenian, Georgian, Hebrew, Arabic, Devanagari (Hindi, Marathi, Nepali),
  Bengali, Gurmukhi (Punjabi), Gujarati, Tamil, Telugu, Kannada, Malayalam, Sinhala, Thai, Japanese, Korean and Chinese.
- **Automatic font:** the skin detects the lyrics' script and switches to a Windows font that has those glyphs
  (*Settings → Text → Auto-pick font*; on by default). Latin/Cyrillic/Greek keep your chosen font.
- **How this was checked:** glyph coverage of the Windows fonts was measured for all of the scripts above; the script detection and
  font choice were tested on 10 scripts; real songs were verified in Latin (Portuguese) and Tamil. Other scripts are not yet verified
  on real songs — please report problems with the debug log attached.
- **Known limits:** Arabic and Hebrew are right-to-left, so line breaks and ordering may not be perfect. Languages without spaces
  (Japanese, Chinese, Thai) are wrapped between characters. Needs the matching Windows fonts (present on a normal Windows 10/11 install).
## Requirements

- Rainmeter 4.5+
- WebNowPlaying plugin
- WebNowPlaying browser extension
- Spicetify with WebNowPlaying enabled
- Spotify Desktop

## Install

0. **Missing something?** Double-click [`Install-Prerequisites.bat`](Install-Prerequisites.bat) (as a normal user, not admin).
   It checks Rainmeter, the WebNowPlaying plugin, Spotify Desktop, Spicetify + `webnowplaying.js` and `curl`,
   and asks before installing anything that's missing (via winget / the official GitHub release).
   `Install-Prerequisites.bat /check` only reports.
1. Download `SpotifyNeonLyrics_<version>.rmskin` from [`releases/`](releases/) and double-click it
   (or copy the `SpotifyNeonLyrics` folder to `Documents\Rainmeter\Skins\` and load `Main.ini`).
2. Play a song. **Double-click the lyrics**, right-click → *Settings…*, or hover the lyrics for 2 seconds and click the ⚙ button
   that appears in the top-right corner (next to it: ⇄ next match, ↖ click-through on/off, ⏻ close).
3. Tabs: **Layout** · **Style** · **Box** · **Motion** · **Lyrics** · **Saved** · **More** · **About**. *Lyrics only* (the default) shows no box.
4. Gaming? Set the game to *Borderless* / *Windowed*, then pick the **Game overlay** preset on the Layout tab.

### Troubleshooting

| Problem | Fix |
|---|---|
| Nothing shows | Play a song with the WebNowPlaying extension connected (idle shows preview lyrics). |
| "No lyrics found" | LRCLIB may know the song under another name: *Settings → Lyrics → Search LRCLIB…* |
| Wrong song's lyrics | Click ⇄ (or right-click → *Wrong lyrics? Show the next match*). The pick is remembered; *Use the automatic match* undoes it. |
| Lyrics hidden behind a game | *More → Show over games & fullscreen apps* on, and the game in *Borderless* / *Windowed* mode (exclusive fullscreen can't be overlaid). |
| Can't click the game through the lyrics | Turn on click-through (↖ corner button, or the *Game overlay* preset). Hover the top-right corner to get the buttons back. |
| "Can't reach the lyrics service" | Check your connection / that `curl.exe` works (it retries 3 times). |
| Boxes / missing characters | Style tab → pick a font with your script (Nirmala UI for Indic, Yu Gothic UI for CJK), or turn on *Auto font*. |
| Unsynced lyrics drift | Plain-text lyrics are spread evenly over the song; use *Lyrics → Timing → This song*. |
| Something is broken | Settings → More → **Debug log** on, reproduce it, then *Open log file* (or see @Resources/Logs/debug.log). Errors also appear in Rainmeter's log. Attach it to your issue. |
| Lyrics early/late | *Lyrics → Timing*: *This song* or *All songs*. |

## Repository layout

```
SpotifyNeonLyrics/            the Rainmeter skin (this is what gets installed)
  Main.ini                    the lyrics skin
  Hub.ini                     launcher (opens Main + Settings)
  Launcher/Launcher.ini       the ⇄ / ⚙ / click-through / power corner buttons (placed by Main)
  Settings/Settings.ini       GENERATED live settings panel (see tools/)
  @Resources/Scripts/         LyricsParser.lua (engine), Settings.lua (panel logic)
  @Resources/Settings/        User.default.inc (shipped defaults; User.inc and lyrics_picks.txt are per-user, git-ignored)
  @Resources/Logs/            debug.log (git-ignored)
  _Legacy/                    old v1/v2 skins, kept for history (not packaged)
releases/                     packaged .rmskin installers
tools/                        gen_settings.py, check_settings.py, build_rmskin.py
Install-Prerequisites.bat     checks / installs Rainmeter, WebNowPlaying, Spotify, Spicetify, curl
CHANGELOG.md
```

## Contributing / development

- **Lua and INI files must be saved as UTF-16 LE** (with BOM). UTF-8 shows mojibake for non-Latin lyrics, and UTF-8
  *with* BOM stops the script from loading. `.gitattributes` keeps them byte-for-byte.
- `SpotifyNeonLyrics/Settings/Settings.ini` is generated — edit `tools/gen_settings.py`, then `python tools/gen_settings.py`
  and `python tools/check_settings.py`.
- No Spotify handy? `!CommandMeasure MeasureLyrics "Simulate('Artist','Title',215)" "SpotifyNeonLyrics"` pretends a song is playing
  (see [CONTRIBUTING.md](CONTRIBUTING.md)).
- Build an installer: bump `SpotifyNeonLyrics/@Resources/VERSION.txt`, run `python tools/build_rmskin.py` → `releases/`.
- Please keep fetching to **once per track change**; LRCLIB is a free community service.
- Log every change in `CHANGELOG.md`.

## Credits & contact

Original skin by SpiritFlux (NeonLyrics Project). 4.x–5.x live settings, box themes, multi-language support, lyric matching,
word timing and game overlay by notgiridharan.

Discord: `nfoj`

## Support

If you enjoy this project and would like to support continued development and polish, you can do so here:

https://buymeacoffee.com/spiritflux

Support is completely optional, but always appreciated ❤️

## Disclaimer

This project is not affiliated with, endorsed by, or sponsored by Spotify.

Lyrics are fetched dynamically from LRCLIB. This project does not host, store, or redistribute lyrics.

All trademarks and copyrights belong to their respective owners.

## License

MIT License — see [LICENSE](LICENSE).

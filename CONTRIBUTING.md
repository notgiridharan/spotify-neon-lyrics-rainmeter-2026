# Contributing

Thanks for helping! This is a Rainmeter skin, so a few things work differently from a normal codebase.

## Quick start

1. Clone the repo and copy (or symlink) `SpotifyNeonLyrics/` into `Documents\Rainmeter\Skins\`.
2. In Rainmeter: *Manage* → *Refresh all*, then load `SpotifyNeonLyrics\Main.ini`.
3. Edit → save → right-click the skin → *Refresh skin*. (Lua changes also need a refresh.)

## Rules that will bite you

| Rule | Why |
|---|---|
| Save `.ini` / `.lua` as **UTF-16 LE with BOM** | Rainmeter decodes non-ASCII only in that encoding. UTF-8 → garbled Tamil/Hindi/CJK lyrics; UTF-8 **with** BOM → the Lua script won't load. `.gitattributes` keeps these files byte-for-byte, so diffs show as binary — describe changes in the PR. |
| Don't edit `Settings/Settings.ini` by hand (not even temporarily) | It's generated: change `tools/gen_settings.py`, run `python tools/gen_settings.py`, then `python tools/check_settings.py`. To try a tab without clicking, call `Tab(n)` through `!CommandMeasure S ...`. |
| Fetch lyrics **once per track change** | LRCLIB is a free community API. No timers that call it. |
| Meters read variables, Lua does the maths | All layout numbers come from `Layout()` in `LyricsParser.lua`. Meters in `Main.ini` should only use `#Variables#`. |
| Nothing redraws by itself | `Main.ini` sets `DefaultUpdateDivider=-1` (cheap while gaming). After changing a variable from Lua, `!UpdateMeter` the meters that show it (or their group) and `!Redraw`. A new measure that must run every tick needs its own `UpdateDivider=1`. |
| `Main`, `Settings`, `Launcher` are separate configs | Two `.ini` files in the same Rainmeter folder can't be loaded together. That's why Settings lives in `Settings/` and the gear in `Launcher/`. |
| Per-user files are git-ignored | `User.inc`, `offsets.txt`, `lyrics_picks.txt`, saved layouts, cache and logs. Defaults ship in `User.default.inc`. |

## Testing without Spotify

The engine can pretend a song is playing; fetching, matching, word timing and the Settings panel all run for real:

```
!CommandMeasure MeasureLyrics "Simulate('Coldplay','Yellow',269)" "SpotifyNeonLyrics"
!CommandMeasure MeasureLyrics "SimSeek(60)" "SpotifyNeonLyrics"
!CommandMeasure MeasureLyrics "NextMatch(1)" "SpotifyNeonLyrics"
!CommandMeasure MeasureLyrics "Simulate('')" "SpotifyNeonLyrics"
```

`Simulate(artist, title, seconds)` starts it, `SimSeek(seconds)` jumps, and `Simulate('')` stops it. Run these with
`Rainmeter.exe <bang>` from a terminal, or from a skin action.

## Debugging

- Turn on **Settings → More → Debug log**, reproduce the problem, then *Open log file*
  (`SpotifyNeonLyrics/@Resources/Logs/debug.log`). Errors include a stack trace and the current track/fetch state.
- Rainmeter's own log: *Rainmeter → Manage → Log* (errors/warnings from the skin appear with the `[Lyrics]` / `[Settings]` prefix).
- Lyrics cache: `@Resources/Cache/lrclib_<n>.json` is the raw LRCLIB response of request *n* (one file per request).
  `Cache/song_state.txt` is what the engine tells the Settings panel about the current song (key, offset, match, fetch state).
- Lyric picks: `@Resources/Settings/lyrics_picks.txt`, one `<LRCLIB id><TAB><Artist — Title>` per line.

## Making a release

1. Update `CHANGELOG.md` (every change goes in) and bump `SpotifyNeonLyrics/@Resources/VERSION.txt`.
2. `python tools/build_rmskin.py` → `releases/SpotifyNeonLyrics_<version>.rmskin`.
3. Test the `.rmskin` on a clean Rainmeter profile: double-click, play a song, open Settings, change a few things.

## Pull request checklist

- [ ] Tested in Rainmeter with a song playing **and** with Spotify closed
- [ ] Tested a non-Latin song (e.g. Tamil/Japanese) if you touched text/wrapping code
- [ ] Tested over a borderless game or fullscreen video if you touched the window / click-through / on-top code
- [ ] `CHANGELOG.md` updated
- [ ] Regenerated `Settings.ini` if you touched `tools/gen_settings.py`, then ran `python tools/check_settings.py`
- [ ] Lua/INI files still UTF-16 LE
- [ ] No per-user files (`User.inc`, `offsets.txt`, `lyrics_picks.txt`, logs, cache) committed

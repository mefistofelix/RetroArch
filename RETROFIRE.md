# RetroFire

RetroArch for the Fire TV, set up from a USB stick: plug the stick in, open the app, play.
A fork of [libretro/RetroArch](https://github.com/libretro/RetroArch) v1.22.2, branch `retrofire`.

Rules for the patches:
- small, in the style of the upstream code, easy to rebase on a new RetroArch release;
- every new behaviour is switched on by the config; with the defaults the app behaves as
  upstream RetroArch;
- the only exception: an external disk with `RetroFire/retroarch.cfg` (see below) is used at
  start-up.

## Install

The APK is `com.retroarch.retrofire` ("RetroFire"). It sits next to the Appstore RetroArch
(`com.retroarch`), which can stay or go.

1. On the Fire TV: Settings → My Fire TV → Developer options → ADB debugging on.
2. Download `RetroFire.apk` from the release
   [build-retrofire](https://github.com/mefistofelix/RetroFire/releases/tag/build-retrofire)
   and install it: `adb install -r RetroFire.apk` (the RetroFire PC tools do this).
3. Open RetroFire once and allow access to files.
4. Plug in the stick prepared as below and open RetroFire again.

## The USB stick

```
<stick>/RetroFire/              read only for the app, never deleted by Android
  retroarch.cfg                 the config (template, see below)
  cores/                        *.so and *.info: copied to the app at start-up
  roms/ bios/ playlists/ thumbnails/ autoconfig/ ...
<stick>/Android/data/com.retroarch.retrofire/files/
                                written by the app: saves, states, history, screenshots
                                (Android lets an app write only here on a USB stick;
                                uninstalling the app deletes this folder)
```

### External config

At start-up the app looks at every external disk and takes the first one with
`RetroFire/retroarch.cfg`. That file is a template: its keys are written over the app's own
`retroarch.cfg` at every start; keys it does not set keep the value the user chose in the menu.
Tokens expanded in the values:

| Token | Becomes |
|---|---|
| `{cfgdir}` | the folder of the external config, e.g. `/storage/988E-E016/RetroFire` |
| `{appdata}` | the app's writable folder on the same disk, `/storage/<id>/Android/data/com.retroarch.retrofire/files` |
| `{appdir}` | the app's internal folder, `/data/user/0/com.retroarch.retrofire` |

So the config never contains the stick's serial number. Example:

```
system_directory = "{cfgdir}/bios"
playlist_directory = "{cfgdir}/playlists"
savefile_directory = "{appdata}/saves"
content_history_path = "{appdata}/history/content_history.lpl"
libretro_directory = "{appdir}/cores"
```

Playlists: with `playlist_portable_paths = "true"` and `rgui_browser_directory = "{cfgdir}"`,
RetroArch rewrites the playlist entries from the playlist's `base_content_directory` to the
current stick (upstream feature, nothing patched).

### Cores

Android does not run code from a USB stick. The `.so` files in `RetroFire/cores` are copied
to the app's internal `cores` folder (the `.info` files to `info`) at start-up when new or
changed (size or date). Nothing is deleted. No Core Downloader needed.

## Input

| Option | Values | What it does |
|---|---|---|
| `materialui_thumbnail_view_landscape` / `_portrait` | `5` / `4` = Grid (new) | MaterialUI playlists as a grid of pictures, see below |
| `materialui_grid_show_time` | ms, default `6000` | Grid: how long each picture stays |
| `materialui_grid_fade_time` | ms, default `2000` | Grid: how long the cross-fade between the two pictures takes |
| `menu_startup_playlist` | playlist file name, e.g. `Giochi.lpl` (new, default empty) | the home screen: open that playlist when the app starts; Back on the in-game Quick Menu and Close Content return to it (the main menu never shows up); OK on the game already running resumes it |
| `playlist_recent_first` | `true` / `false` (new, default `false`) | in playlists, content that is in the history comes first, most recent first |
| `quick_menu_show_disk_control` | `true` / `false` (new, default `true`) | show Disk Control in the in-game menu (a game override can turn it back on for multi-disk games) |
| Delete State (in-game menu, new) | shown with `savestate_auto_save` and `savestate_auto_load` on, when the game has an automatic state | deletes that state and its picture, restarts the game |
| `savestate_auto_stamp` | `true` / `false` (new, default `false`) | with `savestate_auto_save`/`_load`: the automatic state gets a stamp next to it (`<state>.auto.stamp`: RetroArch build, core name, version, size and date). A state saved by another app build or another core build is deleted at load, with its picture and stamp, without asking: the game starts afresh with the current settings. States without a stamp count as stale. A repository game that is updated (new settings) loses its automatic state too |
| `input_start_inserts_coin` | `true` / `false` (new, default `false`) | arcade cores (set in a core override): Start first presses that player's Select (the coin slot) for 6 frames, waits 20 frames, then presses Start for 6; player 2 and up also drop a coin in slot 1. Start becomes coin + start, no separate coin button needed |
| `input_remote_centre_select` | `true` / `false` (new, default `true`) | Android: in a game the Fire TV remote's centre is Select (and Play/Pause is Start); `false` (pointer cores and games, in an override) keeps the centre as button B, the left click |
| `input_remote_centre_key` | key name, e.g. `space` (new, default empty) | Android, in a core override: in a game the remote's centre types this key for the core instead of a pad button (DOS keyboard games) |
| `input_start_keys` | comma-separated key names, e.g. `a,enter` (new, default empty) | in a core override: Start (any user) types these keys one after the other (6 frames each, one every 10) instead of reaching the core; the keys are also reported held to the core's keyboard state (DOS) |
| `input_button_keys` | `button:key` pairs, e.g. `l3:escape` (new, default empty) | in a core override: that RetroPad button, on any user, types the key instead of reaching the core (DOS: Esc on L3) |
| `input_remote_rewind_button` | RetroPad button name, e.g. `l3` (new, default empty = Select) | Android, in a core override: in a game the remote's Rewind (<<) presses this button |
| `content_scummvm_ini_path` | `true` / `false` (new, default `false`) | ScummVM: before a `.scummvm` game starts, the `path=` of its target's section in `<system>/scummvm.ini` is set to the folder of the `.scummvm` file (the core starts a target from that path). Per-game ScummVM settings work wherever the game is: stick or repository download |
| `input_android_native_keyboard` | `true` / `false` (new, default `false`) | search opens an Android dialog with a text field: the system keyboard, voice dictation included (Fire TV remote microphone). It starts from the current search, the text replaces the filter, "Show All" (or an empty text) removes it |
| `input_android_physical_keyboard` | `auto` (new) | every full (alphabetic) keyboard is a keyboard, whatever its name; gamepads and remotes are not. The upstream values (one device name, or `vvvv:pppp Name`) still work |

## Self-update

Like FireBro: the installed app updates itself from GitHub, no app store and no PC needed.

- At start-up from the launcher (not when a game is started directly with `ROM`) the app reads
  `retrofire.json` in the public repository
  [mefistofelix/firetv-apps](https://github.com/mefistofelix/firetv-apps):
  `{"versionCode", "versionName", "url", "sha256", "size"}`. At most one check every 2 minutes.
- A newer `versionCode` is offered in a dialog ("Installa" / "Più tardi"; "Più tardi" hides that
  build for 12 hours). The APK is downloaded, checked against the SHA-256 and given to the system
  installer, which asks once more. Android refuses an APK signed with another key.
- The first time Fire OS asks to allow "Installa app sconosciute" for RetroFire (Developer options).
- After the update the app opens again by itself (`Relauncher`, `MY_PACKAGE_REPLACED`).
- Only the `retrofire` flavor has it: `pkg/android/retrofire` (manifest, `Updater`, `Relauncher`);
  `RetroActivityFuture` calls it by reflection, so the other flavors are unchanged.

Publishing, as FireBro does it (no token in CI): after the workflow has built the `retrofire`
branch, run on the PC (Git Bash, gh logged in)

    bash pkg/android/retrofire/publish-latest.sh

It takes `RetroFire.apk` and `version.txt` from the release `build-retrofire` and runs
`publish-update.sh`, which creates the release `retrofire-<run>` with `RetroFire-<run>.apk` in
`firetv-apps` and rewrites `retrofire.json`. `versionName` is `1.22.2-rf<run>`; `versionCode`
stays the build time in seconds. `rf install` allows "install unknown apps" for RetroFire over adb.

## Remote repositories

Games on demand from encrypted repositories (format in REPOS.md of the RetroFire project,
built by `rf repo`). Code: `pkg/android/retrofire/src/com/retroarch/retrofire/repo`.

- Grid side menu "Repository": the list, "+ Aggiungi repository (con il telefono)" (QR code ->
  `retrofire-pages/addrepo` on the phone -> a pkarr record (signed DNS record on public pkarr
  relays, as iroh uses them) for the QR's key, encrypted with the QR's AES key), update the
  lists, remove a repository.
- The games of every repository go into one playlist (`menu_startup_playlist`, else
  `Repository.lpl`) with their thumbnails. A start-up list the repositories did not write (no "retrofire_repo" key and no repository game: RetroArch drops the key when it saves the list; the
  stick's own list, a test list) is left alone: their games go to `Repository.lpl` then. A game not downloaded has the path
  `/rfrepo/<repo id>/<main file>`: the grid marks it with a small download arrow on a round badge (top left; the system icon is top right, same badge; the selected cell adds "Da scaricare"), and OK
  hands it to Java (`android_repo_launch`), which downloads what it needs (game, core, BIOS,
  config) with a progress box and starts the game: no questions, OK means play. The only
  question is when space is short: games to delete (least played first, checkboxes).
  `repoStart` loads it on the main thread (and gives the window its focus back after the box).
- Indexes are checked at start and every 6 h, downloaded only when changed (MEGA: size and
  date of `index.rfi`). Without network nothing waits: downloaded games have their real path.
- Updates: each installed package records its `blob` (the build in the index). When a package
  changes in the repository (a game's settings, a new core build, BIOS files added), the game
  and the games that need it show up as "to download" again and their next start downloads
  only the changed packages. Packages installed before builds were recorded count as current
  when their size matches. Files under `disks/` (hard disks the emulated machine writes) are
  never replaced by an update.
- Without a disk config the app uses its bundled RetroFire config (`assets/retrofire`, written
  by `rf app-config`: template, pad profiles, per-core options and remaps), copied to
  `<files>/RetroFire` at the first start of each version. Repositories hold only data (games
  with their own settings, cores, BIOS): adding one never needs a restart. The start-up game
  list always exists, so the app opens on the grid (empty: "Ancora nessun gioco" and an
  "Aggiungi repository" button).
- `video_driver_set_stub_frame()` called twice (Android: focus lost twice when one dialog
  replaces another) used to lose the real frame function: nothing was drawn again. Fixed
  in `gfx/video_driver.c` (upstream bug).

## Development status

| Feature | Status |
|---|---|
| Actions build: only the Fire TV APK (armeabi-v7a), assets bundled, rolling release | done |
| Stable signing key (in-place updates) | done: secrets `RELEASE_KEYSTORE_B64` / `RELEASE_KEYSTORE_PASSWORD`, APK signed `CN=RetroFire` |
| External config + tokens | works on the Fire TV 4K Max (8 Nov 2026) |
| Cores copied from the stick | works: 12 cores in about 5 s on the first start, a game starts with them |
| Keyboard `auto` | works: the Logitech USB keyboard drives the menu, no "fallback" pad |
| Grid view (`materialui_thumbnail_view_landscape = "5"`, portrait `"4"`): cells, box art and screenshot cross-fading, title and info over the picture, D-pad between cells | works on the Fire TV. Each cell fades by its own opacity (no jumps when the selection moves on); at most 3 image loads in flight (they cannot be cancelled), cells on screen first, so fast scrolling never queues the cells passed over |
| Grid: back from a game, the launched game is selected again (in its section: a game played from the recent ones is now their first) | works on the Fire TV (9 Nov 2026) |
| Quick Menu > Close Content goes back to the game list (`menu_startup_playlist`), like the hotkey: before, it stopped at the main menu; for a game started from the list it went back to the entry's Run list, where the OK press that closed the game started it again. The list also ignores OK for 0.6 s after it opens | done (8 Dec 2026) |
| The remote's Back opens the menu during a game (runloop.c, port 0 key 4); in menus it stays Back | done (8 Dec 2026) |
| N64: the remote (user 1) has only a D-pad, its arrows push the left stick (`[input] remote_stick_cores` in retrofire.toml, written into the core remap) | done (8 Dec 2026) |
| The remote changes roles with the screen (runloop.c, retrofire_remote_roles): in a game centre = Select and Play/Pause = Start (coin + start on arcade cores); in menus centre = OK and Play/Pause = menu. The switch waits until both keys are released | done (10 Dec 2026) |
| A stopped audio driver (menu open, content closing) is not written to: Mupen64Plus-Next sends audio while it unloads, the blocking OpenSL write waited forever and Android killed the app (ANR) on Close Content | done (7 Dec 2026) |
| Grid search: side menu shows the filter and "Show All"; Back removes the filter | works on the Fire TV (9 Nov 2026); voice dictation to be tried by the user |
| Start on a playlist (`menu_startup_playlist`), recently played first (`playlist_recent_first`) | start on the playlist works on the Fire TV; recent-first waits for a saved history (fixed: folders created) |
| Fire TV: port 1 is always the remote's, pads take ports 2, 3... in the order they are first used; the remote no longer resets the ports | done (7 Dec 2026): before, a pad used before the remote could share player 1 with the second pad |
| Device reservation: a pad moved to its reserved port loses its buttons | to investigate |
| RetroFire PC tools (`rf install`, `rf cores`, `rf push`) write the stick layout and install the APK | done, in use on the Fire TV 4K Max since 8 Nov 2026 |

## To do later

## Build

Push to `retrofire` (or run the workflow by hand): `.github/workflows/retrofire.yml` builds
the `retrofire` flavor (`./gradlew assembleRetrofireRelease`) and replaces the pre-release
`build-retrofire` with `RetroFire.apk`, the unstripped `libretroarch-activity.debug.so` and
`SHA256SUMS.txt`. Upstream workflows are removed on this branch.

The builds run on [mefistofelix/RetroFire](https://github.com/mefistofelix/RetroFire), a
standalone public copy of this branch (`sh pkg/android/retrofire/push-build.sh`: one
snapshot commit per push, the full RetroArch history stays here): GitHub stopped running
workflows on the fork ("due to the scale of GitHub Actions usage", Dec 2026). Its builds are
numbered from `rf101` (run number + 100), after the fork's last `rf54`. Secrets there:
`RELEASE_KEYSTORE_B64`, `RELEASE_KEYSTORE_PASSWORD` (the RetroFire key, same signature).

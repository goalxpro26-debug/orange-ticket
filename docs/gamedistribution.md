# Orange Ticket - GameDistribution (HTML5) notes

## Status
- SDK: gd-defold (https://github.com/GameDistribution/gd-defold, main
  branch), vendored locally under `gamedistribution/` (upstream folder,
  verbatim, copied from the second-seat GD extension backup) with
  `[library] include_dirs = gamedistribution` in `game.project`. The URL
  dependency line was removed: bob cannot fetch the zip through the
  egress proxy.
- `[gamedistribution] game_id = PLACEHOLDER` - the parent fills the
  real HEX Game ID from the portal Upload tab before upload. The
  bundle's index.html already carries `GD_OPTIONS` (verified present in
  `dist/html5/Orange Ticket/`).
- Game: original night-bus spotting game, Defold 1.14.0. **12 nights**
  with missions (board N passengers, board them with no wrong reveals)
  and 1-3 stars per night by score, progress saved; plus an endless
  night shift (the rule changes at every stop, streak scoring, 3 wrong
  reveals end the run, best score saved). The bus rolls on its own;
  passengers hide behind street props and only a hint shows first.
  Tap a prop to reveal who is behind it; reveal a passenger who
  matches tonight's rule while the bus door (gold zone) is at their
  prop and they board. Reveal one away from the door and they miss the
  bus; reveal a cat, an inspector, a wrong passenger or someone asleep
  and you lose points and time. Controls: keyboard (1-0 select a prop,
  SPACE reveal, S slow, F fast, P pause, M mute, Enter confirm),
  touch/mouse (tap props, SLOW / FAST buttons). Hidden verification
  aids: press **A** (quick tap) to toggle an auto-play bot (reveals
  valid passengers in the door zone and wins levels); press **U** on
  the title screen to unlock all levels (QA aid, not a player feature).
- Audio: 10 synthesized SFX + 2 music loops, all generated locally by
  `tools/synth_audio.py` (numpy, no AI audio, no downloads). Art: all
  sprites drawn in code by `tools/make_art.py` (PIL, no AI images, no
  copied assets). Cold blue gouache night street, big orange bus.

## Ads
- `main/gd_ads.lua` wraps `gdsdk` with pcall guards (copied structure
  from Second Seat's gd_ads.lua, plus AD_SDK_CANCELED), so the game
  runs fine with no SDK / no network. Listener registered in
  `game.script` init() via `gd_ads.init(pause_cb, resume_cb)`.
- Pre-roll interstitial on the **first Play tap only** (`ui_play`,
  gated by the saved `played_once` flag, persisted so it fires once
  ever). Never on load, never on a timer.
- Interstitial when the player taps **Next** on a level-complete screen
  (`ui_next` -> `show_interstitial`).
- `SDK_GAME_PAUSE` sets `ad_paused`, mutes audio and posts `ad_pause`
  to the GUI, which sets `paused = true` and blocks gameplay input.
  `SDK_GAME_START` / `CONTENT_RESUME_REQUESTED` clears the ad pause,
  restores the player's own mute preference and posts `ad_resume`,
  which restores `paused` to the user's own pause state
  (`user_paused or false`). `SDK_ERROR` / `AD_ERROR` /
  `AD_SDK_CANCELED` also resume if ad-paused (ad-error resume fix:
  with a PLACEHOLDER id every ad errors instantly, and a failed
  interstitial must not freeze the game).
- `show_play` resets `user_paused` (stale-pause-flag fix: after
  pause -> quit-to-title -> new game, the next gd_resume would
  otherwise re-pause the game). `show_title` also resets it.

## Animations
- `main/gui.gui_script` - bus rolls along the street with the gold
  door zone travelling with it, reveal pop for the hidden passenger,
  boarding burst, win confetti, button squash, mission banner
  slide-in. All tweens are callback-free where nodes can be deleted
  mid-tween.

## Lessons applied from the start
- Forward-declared EVERY local function referenced in an earlier
  closure (One Pan serve_slot lesson).
- Mission banner: deleted DIRECTLY on timer expiry even when paused
  (banner-stuck-behind-ads bug).
- Overlay panels gate play-screen input with the `overlay_up` panel
  flag only (Second Glance input-overlay fix - never gate on
  screen ~= "play" alone).
- A valid reveal away from the door does NOT consume the passenger:
  it costs points and time but the passenger stays hidden, so a
  mistimed tap can never make a level unwinnable. The bot only ever
  reveals valid passengers inside the door zone.

## Verification (verify/verify.js, headless Chromium)
- Run 1 (Nov 27 ~18:00 PST): **42/43**. L1 won by autoplay (1410),
  L5 won (1475), L12 won (1860), endless scored and ended after 3
  wrong reveals, SDK 4/4 (SDK_READY v1.43.63). One failure, a harness
  bug, not a game bug: the L8 manual reveal used 150ms key holds and
  the SPACE press fell between engine frames at headless FPS, so
  reveals stayed 0. Screenshots also showed real HUD defects: the
  title bus overlapped the TICKET text and subtitle, "Boarded 0/2
  Wrong 0" ran under the pause button, the endless mission line
  duplicated the rule text, and wrong-reveal popups were dark red on
  dark blue. Fixes in run 2 (game): title layout reworked (title
  above the bus, subtitle below it, buttons lowered), HUD boarded
  text moved left and shrunk, endless mission line no longer repeats
  the rule, popups recoloured for contrast, selection frame made
  faint. Fixes in run 2 (harness): revealProp uses 250ms holds,
  verifies the selection landed, and retries up to 5 times.
- Run 2 (Nov 27 ~18:10 PST): **43/43 PASS** (verify/results.json).
  L1 won by autoplay (1410), L5 won (1475), L12 won (1860), endless
  scored (1000, streak 1, rule changed to 2) and ended after 3 wrong
  reveals. Only noise: 2 favicon 404s.
- Full-level sweep (verify/sweep_levels.js, Nov 27 ~18:30 PST):
  **12/12 levels won by autoplay**, 0 wrong reveals
  (verify/sweep_results.json + sweep-Ln-win.png). L1 1410, L2 1390,
  L3 1480, L4 1535, L5 1475, L6 1585, L7 1665, L8 1655, L9 1625,
  L10 1675, L11 1815, L12 1865.
- HARNESS lessons (verify.js, not the game): Chrome's direct TLS is
  intercepted by the sandbox (ERR_SSL_PROTOCOL_ERROR on the GD SDK
  script) - the harness routes external traffic through the
  egress forwarder (`--proxy-server=http://127.0.0.1:3129`,
  `--proxy-bypass-list=localhost,127.0.0.1`); without it the SDK
  checks fail even though curl reaches the SDK fine.
- Known headless gap (same as all factory games): real mouse/touch
  click-through does not reach Lua reliably in this VM's Chrome -
  button clicks in the harness are best-effort; keyboard + autoplay bot
  drive the gameplay checks. Real-browser click-through is still owed
  before calling the game fully verified.

## Pack (dist/gd-upload/, Nov 27 ~18:40 PST)
- Zip: `Orange Ticket-gd-upload.zip`, 3,519,679 bytes, 12 entries,
  index.html at root (verified by zipfile namelist), testzip clean.
- 5 thumbnails from real gameplay (verify/12-thumb-source.png, bus
  mid-street): 512x384, 512x512, 200x120, 1280x720, 1280x550, all
  viewed clean (title bold and unclipped on the main sizes, no text
  or buttons on 200x120).
- description.txt 372 chars, instructions.txt 299 chars,
  description-long.txt 313 words, tags: logic, thinking, relaxing,
  matching, arcade. Zero em-dashes in all listing copy.

## Repo
- https://github.com/goalxpro26-debug/orange-ticket (public, main).
  Committed and pushed Nov 27 (b15f688). Unlike one-pan /
  second-glance / borrowed-scale, no system execution-risk notice
  tripped on git in this directory.

## Rebuild
Use the exact command from the project README.md (extender reverse
proxy on 127.0.0.1:8080 + egress truststore + run-bob.sh wasm-web
build+bundle). Under a COOP/COEP server the GD SDK script is blocked
by COEP - verify SDK presence over a PLAIN http server, not the COOP one.

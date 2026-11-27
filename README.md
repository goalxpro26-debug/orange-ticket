# Orange Ticket

An original night-bus spotting game for GameDistribution (HTML5),
built with Defold 1.14.0. Game 11 of the GD factory queue. Landscape
1136x640. Category: Casual.

## The game

A night bus rolls through a whole town, and its passengers are HIDING
behind bins, benches, kiosks and planters. Only a small hint shows
first: an orange scarf tip, a waving hand, a hat brim, a tail.

- **Spotting, not driving**: the bus rolls on its own. Tap a prop to
  reveal who hides behind it. Hold S (or tap SLOW) to slow the bus,
  hold F (or tap FAST) to speed it up, so the gold door zone lines up
  with the prop you want.
- **The rule changes every night**: 12 nights, 12 different boarding
  rules. Only passengers who match tonight's rule may board: orange
  coats, orange ticket holders, wavers, hats, pairs, orange scarves,
  ticket and waving, any passenger (with double wrong penalties),
  luggage, orange hats, standing passengers, orange coats or wavers.
- **Boarding**: reveal a matching passenger while the bus door (the
  gold zone) is at their prop and they board (+100). Reveal one away
  from the door and they miss the bus: points and time lost, but they
  stay hidden so you can try again when the door comes round. Reveal
  a cat, a fare inspector, a wrong passenger or someone asleep and you
  lose points and time.
- **Missions per level**: board N passengers, or board them with no
  wrong reveals. Stars by score. Progress saved.
- **Endless night shift**: the rule changes at every stop, streak
  scoring, 3 wrong reveals end the run, best score saved.
- **Controls**: mouse / touch (tap props, SLOW / FAST buttons),
  keyboard (number keys 1-0 select a prop, SPACE reveal, S slow,
  F fast, P pause, M mute, Enter confirm). Hidden verification aid:
  quick-tap **A** to toggle an auto-play bot (reveals valid passengers
  in the door zone and wins levels); **U** on the title screen unlocks
  all levels.
- **Audio**: 10 synthesized SFX + 2 music loops, all generated locally
  by `tools/synth_audio.py` (numpy, no AI audio, no downloads).
- **Art**: all sprites drawn in code by `tools/make_art.py` (PIL, no AI
  images, no copied assets). Cold blue gouache night street, big
  orange bus, four street props, passengers in four coat colours, a
  cat, a fare inspector, an orange ticket.
- **Animations**: bus rolls along the street, door zone travels with
  it, reveal pop, boarding burst, win confetti, button squash, mission
  banner slide-in.

## Antialgorithm rationale

Seed roll: verb "hide", constraint "it happens to many at once",
scale "a whole town", pressure "a rule that changes", setting "a night
bus", region "Java", anchor "orange". The default pick was a
bus-driving game, the most average choice. The move kept the night
bus, the whole town and the orange anchor and dropped driving as the
verb: the game is SPOTTING, and the seed's constraint (the rule
changes) IS the mechanic. Visual seed: gouache, cold colors only,
text is the image, old style serif (used for the cold-color look and
the text-as-image thumbnail idea; the salon / skateboard bits were
ignored).

## GameDistribution SDK

- Extension vendored locally under `gamedistribution/` (bob cannot fetch
  the zip through the egress proxy) + `[library] include_dirs =
  gamedistribution` in `game.project`.
- `game.project` has `[gamedistribution] game_id = PLACEHOLDER` - the
  parent fills the real HEX Game ID from the portal Upload tab before
  upload.
- Ads only on user input: pre-roll interstitial on the first Play tap,
  interstitial when the player taps Next on a level-complete screen.
- `SDK_GAME_PAUSE` pauses the game + mutes audio; `SDK_GAME_START` /
  `CONTENT_RESUME_REQUESTED` resumes + unmutes; `SDK_ERROR` / `AD_ERROR`
  / `AD_SDK_CANCELED` also resume if ad-paused (ad-error resume fix).
  `show_play` resets `user_paused` (stale-pause fix). All `gdsdk` calls
  are guarded (`if gdsdk then pcall(...) end`) so the game runs fine
  with no SDK / no network.

## Building (this VM)

```bash
# extender reverse proxy (127.0.0.1:8080) + egress forwarder (127.0.0.1:3129)
# must both be listening; restart per this README if dead:
setsid nohup python3 ~/workspace/tools/extender-reverse-proxy.py \
  >/tmp/extender-rproxy.log 2>&1 &
setsid nohup python3 ~/workspace/tools/egress-proxy-forward.py \
  >/tmp/egress-proxy.log 2>&1 &
cd ~/workspace/defold/projects/orange-ticket
export JAVA_TOOL_OPTIONS="-Djava.net.preferIPv4Stack=true \
  -Djavax.net.ssl.trustStore=$HOME/workspace/tools/egress-truststore.jks \
  -Djavax.net.ssl.trustStorePassword=changeit"
~/workspace/defold/run-bob.sh --build-server http://127.0.0.1:8080 \
  --platform wasm-web --variant release --archive \
  --bundle-output dist/html5 resolve build bundle
# -> dist/html5/Orange Ticket/  (~7.3 MB)
```

HTML5 platform is `wasm-web` (not `js-web`). Engine artifacts are
pre-seeded in `~/workspace/defold/bob-root/wasm_pthread-web/`. The
egress-proxy CA rotates: rebuild `egress-truststore.jks` from
`/run/hatch/egress-tls/ca-bundle.pem` (last cert only) if extender builds
start failing with PKIX errors.

## Verifying

The game reports live state in `document.title`
(`ORANGETICKET|screen=...|level=...|endless=...|score=...|time=...|
reveals=...|revealed=...|boarded=...|target=...|wrong=...|paused=...|
muted=...|auto=...|mission=...|streak=...|rule=...|props=...|door=...|
zone=...|selected=...`) which the verify script polls. Screenshots
land in `verify/`.

```bash
# serve the bundle on port 8909 (PLAIN http server, not COOP/COEP,
# or the GD SDK script is blocked), then:
cd dist/html5/"Orange Ticket" && python3 -m http.server 8909 &
node verify/verify.js \
  "file:///home/hatch/workspace/defold/projects/orange-ticket/verify/redirect.html"
node verify/sweep_levels.js
```

**Headless-verification gotchas (carry over from the other games):**
1. Defold HTML5 input is **polled once per engine frame**; headless
   SwiftShader runs at a few FPS, so quick clicks fall between frames.
   Use **held inputs** (down, hold ~800 ms, up).
2. Input action x/y are in **GUI space (origin bottom-left, y up)**,
   but Playwright clicks in **page space (origin top-left, y down)**.
   A GUI point (x, y) in this 1136x640 game must be clicked at page
   (x, 640 - y).
3. Canvas blankness: decode the screenshot PNG and count distinct
   colors (drawImage returns blank without preserveDrawingBuffer).
4. `bob` without a command only **builds**; the bundle is written only
   when the `bundle` command is passed.
5. Keys are event-driven: a SHORT 150ms tap is reliable; a long hold
   risks OS key-repeat toggling P/A back to where they started.

## Files

- `main/` - `game.script` (controller/save/GD/music), `gui.gui_script`
  (all screens, street, bus, props, input, animations),
  `spot.lua` (pure spotting model + rules + bot helpers),
  `levels.lua` (12 level defs + endless), `audio.lua`, `gd_ads.lua`
- `art/` - PIL-drawn PNGs + `atlas.atlas`
- `audio/` - synthesized WAVs + `.sound` files + `audio.go`
- `tools/` - `make_art.py`, `synth_audio.py`, `make_thumbnails.py`
- `input/game.input_binding` - mouse + touch + keyboard
- `verify/` - Playwright verification script + level sweep + screenshots

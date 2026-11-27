-- Orange Ticket: pure spotting model. No GUI, no Defold APIs - the
-- autoplay bot and the GUI both drive through this module.
--
-- A night bus rolls along a street of hiding props (bins, benches,
-- kiosks, planters). Each prop hides something: a passenger, a cat, or
-- a fare inspector. Only a small hint shows before reveal: an orange
-- scarf tip, a waving hand, a hat brim, a tail. Tap a prop to reveal
-- who is behind it. Tonight's boarding RULE changes every level, and
-- only passengers matching the rule may board. A matching passenger
-- revealed while the bus door is at their prop boards (+100). A
-- matching passenger revealed away from the door misses the bus: it
-- costs points and time, but the passenger stays hidden so you can
-- try again when the door comes round. Revealing a wrong one (a cat,
-- an inspector, a passenger who breaks the rule, someone asleep)
-- costs points and time.
local M = {}

M.WRONG_COST = 5      -- seconds lost on a wrong reveal
M.MISS_COST = 5       -- seconds lost on a missed (out of zone) reveal
M.BOARD_SCORE = 100
M.WRONG_SCORE = 50
M.MAX_WRONG_ENDLESS = 3
M.ENDLESS_TIME = 75
M.ZONE_HALF = 85      -- half-width of the door zone in GUI pixels
M.DOOR_MIN = 150
M.DOOR_MAX = 1000
M.BUS_SPEED = 55      -- px per second at normal speed

local COATS = { "orange", "blue", "grey", "green" }
local PROP_KINDS = { "bin", "bench", "kiosk", "planter" }

-- Does passenger p match rule id r?
function M.matches(p, r)
  if p.kind ~= "passenger" then return false end
  if p.asleep then return false end
  if r == 1 then return p.coat == "orange"
  elseif r == 2 then return p.ticket
  elseif r == 3 then return p.waving
  elseif r == 4 then return p.hat
  elseif r == 5 then return p.pair
  elseif r == 6 then return p.scarf == "orange"
  elseif r == 7 then return p.ticket and p.waving
  elseif r == 8 then return true
  elseif r == 9 then return p.luggage
  elseif r == 10 then return p.hat and p.hat_color == "orange"
  elseif r == 11 then return p.standing
  elseif r == 12 then return p.coat == "orange" or p.waving
  end
  return false
end

function M.is_valid(s, i)
  local p = s.props[i]
  if not p then return false end
  return M.matches(p, s.rule)
end

-- Build a passenger who matches rule r.
local function make_valid(r)
  local p = { kind = "passenger", coat = COATS[math.random(1, 4)],
    ticket = math.random() < 0.5, waving = math.random() < 0.5,
    hat = math.random() < 0.5, hat_color = "grey",
    scarf = "none", luggage = math.random() < 0.5,
    standing = true, pair = false, asleep = false }
  if r == 1 then p.coat = "orange"
  elseif r == 2 then p.ticket = true
  elseif r == 3 then p.waving = true
  elseif r == 4 then p.hat = true
  elseif r == 5 then p.pair = true
  elseif r == 6 then p.scarf = "orange"
  elseif r == 7 then p.ticket = true; p.waving = true
  elseif r == 8 then -- any passenger
  elseif r == 9 then p.luggage = true
  elseif r == 10 then p.hat = true; p.hat_color = "orange"
  elseif r == 11 then p.standing = true
  elseif r == 12 then
    if math.random() < 0.5 then p.coat = "orange" else p.waving = true end
  end
  return p
end

-- Build a passenger who does NOT match rule r.
local function make_invalid_passenger(r)
  local p = { kind = "passenger", coat = COATS[math.random(1, 4)],
    ticket = math.random() < 0.5, waving = math.random() < 0.5,
    hat = math.random() < 0.5, hat_color = "grey",
    scarf = "none", luggage = math.random() < 0.5,
    standing = math.random() < 0.7, pair = false, asleep = false }
  -- Force the rule to fail, then verify.
  if r == 1 then p.coat = COATS[math.random(2, 4)] end
  if r == 2 then p.ticket = false end
  if r == 3 then p.waving = false end
  if r == 4 then p.hat = false end
  if r == 5 then p.pair = false end
  if r == 6 then p.scarf = "none" end
  if r == 7 then
    if math.random() < 0.5 then p.ticket = false else p.waving = false end
  end
  if r == 9 then p.luggage = false end
  if r == 10 then
    if math.random() < 0.5 then p.hat = false else p.hat_color = "blue" end
  end
  if r == 11 then p.standing = false; p.asleep = math.random() < 0.5 end
  if r == 12 then p.coat = COATS[math.random(2, 4)]; p.waving = false end
  if r == 8 then
    -- Rule 8 takes any awake passenger, so an invalid passenger must
    -- be asleep (or not a passenger at all, handled by the caller).
    p.asleep = true; p.standing = false
  end
  if not M.matches(p, r) then return p end
  -- Fallback: asleep always fails.
  p.asleep = true
  p.standing = false
  return p
end

local function make_cat()
  return { kind = "cat", coat = "grey", ticket = false, waving = false,
    hat = false, hat_color = "grey", scarf = "none", luggage = false,
    standing = true, pair = false, asleep = false }
end

local function make_inspector()
  return { kind = "inspector", coat = "grey", ticket = false,
    waving = false, hat = true, hat_color = "grey", scarf = "none",
    luggage = false, standing = true, pair = false, asleep = false }
end

-- The small hint shown before reveal. Truthful about the visible clue,
-- never the full answer.
local function hint_for(p, r)
  if p.kind == "cat" then return "a tail flicking" end
  if p.kind == "inspector" then return "a dark coat and badge" end
  if p.asleep then return "sleeping, Zz" end
  if p.pair then return "two heads peeking" end
  if p.waving then return "a hand waving" end
  if p.scarf == "orange" then return "an orange scarf tip" end
  if p.hat and p.hat_color == "orange" then return "an orange hat brim" end
  if p.hat then return "a hat brim" end
  if p.ticket then return "an orange ticket in hand" end
  if p.luggage then return "a suitcase wheel" end
  if p.coat == "orange" then return "an orange coat edge" end
  if p.standing then return "someone standing" end
  return "someone hiding"
end

local function prop_x(i, n)
  if n <= 1 then return 575 end
  return math.floor(130 + (i - 1) * (880 / (n - 1)))
end

local function deal_props(def, seed, rule)
  math.randomseed(seed)
  local n = def.props
  local target = def.target or 2
  -- Shuffle prop types and positions.
  local order = {}
  for i = 1, n do order[i] = i end
  for i = n, 2, -1 do
    local j = math.random(1, i)
    order[i], order[j] = order[j], order[i]
  end
  -- Slot kinds: first `target` slots are valid passengers, the rest a
  -- mix of invalid passengers, cats and inspectors.
  local slots = {}
  for i = 1, target do slots[i] = "valid" end
  for i = target + 1, n do
    local roll = math.random()
    if roll < 0.55 then slots[i] = "invalid"
    elseif roll < 0.8 then slots[i] = "cat"
    else slots[i] = "inspector" end
  end
  for i = n, 2, -1 do
    local j = math.random(1, i)
    slots[i], slots[j] = slots[j], slots[i]
  end
  local props = {}
  for i = 1, n do
    local p
    if slots[i] == "valid" then p = make_valid(rule)
    elseif slots[i] == "cat" then p = make_cat()
    elseif slots[i] == "inspector" then p = make_inspector()
    else p = make_invalid_passenger(rule) end
    p.prop = PROP_KINDS[order[i] % 4 + 1]
    p.x = prop_x(i, n)
    p.hint = hint_for(p, rule)
    p.revealed = false
    p.boarded = false
    props[i] = p
  end
  return props
end

function M.new(def, endless)
  local rule = def.rule or 1
  local seed = def.seed or (def.number or 1) * 7919 + 13
  local props = deal_props(def, seed, rule)
  return {
    def = def, endless = endless or false,
    props = props, rule = rule,
    target = def.target or 2,
    time_left = endless and M.ENDLESS_TIME or (def.time or 150),
    elapsed = 0, reveals = 0, wrong = 0, boarded = 0, streak = 0,
    score = 0, selected = 0,
    door_x = M.DOOR_MIN, door_dir = 1,
    over = false, won = false, reason = nil,
    level = def.number or 1,
  }
end

function M.revealed_count(s)
  local c = 0
  for _, p in ipairs(s.props) do
    if p.revealed then c = c + 1 end
  end
  return c
end

function M.in_zone(s, i)
  local p = s.props[i]
  if not p then return false end
  return math.abs(p.x - s.door_x) <= M.ZONE_HALF
end

function M.zone_indices(s)
  local out = {}
  for i, p in ipairs(s.props) do
    if not p.revealed and math.abs(p.x - s.door_x) <= M.ZONE_HALF then
      out[#out + 1] = i
    end
  end
  return out
end

-- Reveal prop i. Returns an event table, or nil if it cannot be revealed.
function M.reveal(s, i)
  local p = s.props[i]
  if not p or s.over then return nil end
  if p.revealed or p.boarded then return nil end
  local valid = M.matches(p, s.rule)
  local zone = M.in_zone(s, i)
  s.reveals = s.reveals + 1
  if valid and zone then
    p.revealed = true
    p.boarded = true
    s.boarded = s.boarded + 1
    s.score = s.score + M.BOARD_SCORE
    if s.boarded >= s.target then
      local bonus = 500 + math.max(0, math.floor(s.time_left)) * 5
        - s.wrong * 50
      if bonus < 100 then bonus = 100 end
      s.score = s.score + bonus
      s.streak = s.streak + 1
      if s.endless then
        return { type = "target_hit", bonus = bonus, prop = i }
      end
      s.over = true
      s.won = true
      return { type = "win", bonus = bonus, prop = i }
    end
    return { type = "boarded", prop = i }
  elseif valid and not zone then
    -- Missed the bus: costs points and time, but the passenger stays
    -- hidden so the level stays winnable when the door comes round.
    s.wrong = s.wrong + 1
    s.score = math.max(0, s.score - 25)
    s.time_left = s.time_left - M.MISS_COST
    if s.endless and s.wrong >= M.MAX_WRONG_ENDLESS then
      s.over = true
      s.won = false
      s.reason = "Three wrong reveals - the night shift is over!"
      return { type = "lose", reason = s.reason, prop = i }
    end
    return { type = "missed", prop = i }
  else
    p.revealed = true
    s.wrong = s.wrong + 1
    local penalty = M.WRONG_SCORE
    if s.rule == 8 then penalty = penalty * 2 end
    s.score = math.max(0, s.score - penalty)
    s.time_left = s.time_left - M.WRONG_COST
    if s.endless and s.wrong >= M.MAX_WRONG_ENDLESS then
      s.over = true
      s.won = false
      s.reason = "Three wrong reveals - the night shift is over!"
      return { type = "lose", reason = s.reason, prop = i }
    end
    return { type = "wrong", prop = i, kind = p.kind }
  end
end

-- Deal a fresh endless stop: new rule, new props, fresh clock.
function M.next_endless_stop(s)
  local rules = { 1, 2, 3, 4, 5, 6, 7, 9, 10, 11, 12 }
  local rule = rules[(s.streak % #rules) + 1]
  local def = s.def
  local d = { props = def.props, target = def.target,
    number = s.level,
    seed = (s.level * 7919 + 13) + s.streak * 101 + rule * 7 }
  s.props = deal_props(d, d.seed, rule)
  s.rule = rule
  s.time_left = M.ENDLESS_TIME
  s.selected = 0
  s.over = false
  s.won = false
  s.reason = nil
end

-- Bus movement + countdown. slow/fast are held-key flags.
function M.update(s, dt, slow, fast)
  if s.over then return nil end
  local speed = M.BUS_SPEED
  if slow then speed = speed * 0.5
  elseif fast then speed = speed * 1.7 end
  s.door_x = s.door_x + s.door_dir * speed * dt
  if s.door_x >= M.DOOR_MAX then s.door_x = M.DOOR_MAX; s.door_dir = -1 end
  if s.door_x <= M.DOOR_MIN then s.door_x = M.DOOR_MIN; s.door_dir = 1 end
  s.elapsed = s.elapsed + dt
  s.time_left = s.time_left - dt
  if s.time_left <= 0 then
    s.time_left = 0
    s.over = true
    s.won = false
    s.reason = "Out of time - the last bus left without you!"
    return { type = "lose", reason = s.reason }
  end
  return nil
end

return M

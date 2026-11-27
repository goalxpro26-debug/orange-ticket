-- Orange Ticket: level definitions.
-- 12 nights on a night bus route through a whole town + endless night shift.
-- Each night has ONE boarding rule that changes. Only passengers matching
-- tonight's rule may board. Spot them hiding behind street props, tap a
-- prop to reveal who is behind it, and reveal a matching passenger while
-- the bus door is at that prop so they can board.
-- Rule ids: 1 orange coats, 2 orange ticket holders, 3 wavers,
-- 4 hats, 5 pairs, 6 orange scarves, 7 ticket and waving, 8 any passenger
-- (wrong reveals cost double), 9 luggage, 10 orange hats, 11 standing,
-- 12 orange coats or wavers.
-- Fields: props (count), target (passengers to board), time (seconds),
-- rule (id), mission, stars.
local M = {}

M.NAMES = {
  "First Stop", "Ticket Night", "Wave Hello", "Hat Night",
  "Two Together", "Scarf Night", "Ticket and Wave", "Double Trouble",
  "Packed Bags", "Orange Hats", "Standing Room", "Last Bus Home",
}

M.RULES = {
  [1] = { id = 1, name = "Orange coats only",
    text = "Board only passengers in ORANGE coats" },
  [2] = { id = 2, name = "Orange ticket holders",
    text = "Board only passengers holding an ORANGE TICKET" },
  [3] = { id = 3, name = "Wavers only",
    text = "Board only passengers WAVING at the bus" },
  [4] = { id = 4, name = "Hats only",
    text = "Board only passengers wearing a HAT" },
  [5] = { id = 5, name = "Pairs only",
    text = "Board only passengers travelling in PAIRS" },
  [6] = { id = 6, name = "Orange scarves",
    text = "Board only passengers in ORANGE SCARVES" },
  [7] = { id = 7, name = "Ticket and waving",
    text = "Board only passengers with a ticket AND waving" },
  [8] = { id = 8, name = "Any passenger, double trouble",
    text = "Board ANY passenger, but wrong reveals cost DOUBLE" },
  [9] = { id = 9, name = "Luggage only",
    text = "Board only passengers carrying LUGGAGE" },
  [10] = { id = 10, name = "Orange hats",
    text = "Board only passengers in ORANGE HATS" },
  [11] = { id = 11, name = "Standing only",
    text = "Board only passengers STANDING up" },
  [12] = { id = 12, name = "Orange coats or wavers",
    text = "Board passengers in ORANGE COATS or WAVING" },
}

local DEFS = {
  { props = 6, target = 2, time = 150, rule = 1,
    mission = { type = "board", target = 2, text = "Board 2 passengers in orange coats" },
    stars = { 400, 700, 1000 } },
  { props = 7, target = 2, time = 150, rule = 2,
    mission = { type = "board", target = 2, text = "Board 2 orange ticket holders" },
    stars = { 450, 750, 1050 } },
  { props = 7, target = 2, time = 160, rule = 3,
    mission = { type = "board", target = 2, text = "Board 2 waving passengers" },
    stars = { 500, 800, 1100 } },
  { props = 8, target = 3, time = 160, rule = 4,
    mission = { type = "board", target = 3, text = "Board 3 passengers wearing hats" },
    stars = { 550, 850, 1150 } },
  { props = 8, target = 2, time = 170, rule = 5,
    mission = { type = "board", target = 2, text = "Board 2 pairs of passengers" },
    stars = { 600, 900, 1200 } },
  { props = 8, target = 3, time = 170, rule = 6,
    mission = { type = "board", target = 3, text = "Board 3 passengers in orange scarves" },
    stars = { 650, 950, 1250 } },
  { props = 9, target = 3, time = 180, rule = 7,
    mission = { type = "board", target = 3, text = "Board 3 ticket holders who are waving" },
    stars = { 700, 1000, 1300 } },
  { props = 9, target = 3, time = 180, rule = 8,
    mission = { type = "nowrong", target = 0, text = "Board 3 passengers with no wrong reveals" },
    stars = { 750, 1050, 1350 } },
  { props = 9, target = 3, time = 180, rule = 9,
    mission = { type = "board", target = 3, text = "Board 3 passengers carrying luggage" },
    stars = { 800, 1100, 1400 } },
  { props = 10, target = 3, time = 190, rule = 10,
    mission = { type = "board", target = 3, text = "Board 3 passengers in orange hats" },
    stars = { 850, 1150, 1450 } },
  { props = 10, target = 4, time = 190, rule = 11,
    mission = { type = "board", target = 4, text = "Board 4 standing passengers" },
    stars = { 900, 1200, 1500 } },
  { props = 10, target = 4, time = 200, rule = 12,
    mission = { type = "board", target = 4, text = "Board 4 passengers in orange coats or waving" },
    stars = { 950, 1250, 1600 } },
}

function M.get(n)
  local d = DEFS[n]
  local out = {}
  for k, v in pairs(d) do out[k] = v end
  out.name = M.NAMES[n]
  out.number = n
  out.seed = n * 7919 + 13
  out.rule_def = M.RULES[d.rule]
  return out
end

M.LEVELS = {}
for i = 1, 12 do M.LEVELS[i] = M.get(i) end

-- Endless night shift: the rule changes every stop. Board the target,
-- a new stop is dealt with a new rule, streak scoring, 3 wrong reveals
-- end the run, best score saved.
M.ENDLESS = {
  name = "Endless Night Shift", number = 1, props = 7, target = 2,
  time = 75, rule = 1, seed = 7919 + 13,
  mission = { type = "endless", target = 0,
    text = "Board the right passengers - the rule changes every stop, 3 wrong reveals end the shift" },
  stars = { 0, 0, 0 },
}
M.ENDLESS.rule_def = M.RULES[1]

return M

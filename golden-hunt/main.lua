-- Golden monster hunt.
--
-- Every `every_minutes` one monster of `mobs` appears at a random spot of `spots` for `minutes`. The world is told roughly where; two
-- more hints narrow it down as the time runs. The first player to kill it (the kill's player of most damage) gets `gold` and `item`,
-- and the world hears who. If nobody does, it escapes. Stored: per character `finds`; the extension's own `total`.
local o = game.options
math.randomseed(os.time())

-- The options, read once. A malformed entry is a load error that names it, so `reload` refuses it and keeps the old state.
local spots, mobs, map_names = {}, {}, {}
for _, s in ipairs(o.spots) do
  local map, x, z = s:match("^%s*(%d+)%s*,%s*(%-?[%d.]+)%s*,%s*(%-?[%d.]+)%s*$")
  if not map then error("golden-hunt: spots: '" .. s .. "' is not map,x,z") end
  spots[#spots + 1] = { map = tonumber(map), x = tonumber(x), z = tonumber(z) }
end
for _, s in ipairs(o.mobs) do
  local id, name = s:match("^%s*(%d+)%s*=%s*(.-)%s*$")
  if not id or name == "" then error("golden-hunt: mobs: '" .. s .. "' is not id=Name") end
  mobs[#mobs + 1] = { id = tonumber(id), name = name }
end
for _, s in ipairs(o.map_names) do
  local id, name = s:match("^%s*(%d+)%s*=%s*(.-)%s*$")
  if not id or name == "" then error("golden-hunt: map_names: '" .. s .. "' is not id=Name") end
  map_names[tonumber(id)] = name
end
local item_type, item_id
if o.item ~= "" then
  item_type, item_id = o.item:match("^(%d+)/(%d+)$")
  if not item_type then error("golden-hunt: item: '" .. o.item .. "' is not type/type_id") end
  item_type, item_id = tonumber(item_type), tonumber(item_id)
end

local function map_name(map) return map_names[map] or ("map " .. map) end

-- A coordinate rounded down to a multiple of `step`, as the range "a-b".
local function around(v, step)
  local a = math.floor(v / step) * step
  return a .. "-" .. (a + step)
end

-- The hunt running, or nil: its monster's uid, the pick, the spot, when it ends, the hint said last and its timers.
local hunt = nil

local function stop_timers()
  if not hunt then return end
  for _, t in ipairs(hunt.timers) do game.cancel(t) end
  hunt.timers = {}
end

local function hint(level)
  local h = hunt
  if level == 1 then
    return "A golden " .. h.mob.name .. " has been seen in " .. map_name(h.spot.map) .. "! Somewhere around x " .. around(h.spot.x, 400)
      .. ", z " .. around(h.spot.z, 400) .. ". First to defeat it wins."
  elseif level == 2 then
    return "The golden " .. h.mob.name .. " is near x " .. around(h.spot.x, 100) .. ", z " .. around(h.spot.z, 100) .. " in "
      .. map_name(h.spot.map) .. "."
  end
  return "The golden " .. h.mob.name .. " was spotted at x " .. math.floor(h.spot.x) .. ", z " .. math.floor(h.spot.z) .. " in "
    .. map_name(h.spot.map) .. ". It will not stay long!"
end

local function say(level)
  if not hunt then return end
  hunt.said = level
  game.notice_all(hint(level))
end

-- Starts a hunt; true, or false and the reason.
local function start()
  if hunt then return false, "A hunt is already running." end
  if #spots == 0 or #mobs == 0 then return false, "No spots or monsters are set." end
  local mob = mobs[math.random(#mobs)]
  local first = math.random(#spots)
  local seconds = o.minutes * 60
  -- A spot where nothing can be placed is skipped for the next one.
  for i = 0, #spots - 1 do
    local spot = spots[(first + i - 1) % #spots + 1]
    local ids = game.spawn(mob.id, 1, spot.map, spot.x, spot.z, { radius = 5, lifetime = seconds })
    if #ids > 0 then
      hunt = { uid = ids[1], mob = mob, spot = spot, ends = game.now() + seconds, said = 0, timers = {} }
      say(1)
      hunt.timers[1] = game.after(math.max(1, math.floor(seconds / 3)), function() say(2) end)
      hunt.timers[2] = game.after(math.max(2, math.floor(seconds * 2 / 3)), function() say(3) end)
      hunt.timers[3] = game.after(seconds + 1, function()
        if not hunt then return end
        game.notice_all("The golden " .. hunt.mob.name .. " escaped. Better luck next time!")
        stop_timers()
        hunt = nil
      end)
      game.log("golden hunt: " .. mob.id .. " at " .. spot.map .. " " .. spot.x .. " " .. spot.z)
      return true
    end
  end
  return false, "No spot could hold the monster."
end

local function stop()
  if not hunt then return false end
  game.despawn({ hunt.uid })
  stop_timers()
  hunt = nil
  return true
end

game.every(o.every_minutes * 60, function()
  if hunt or game.online_count() < o.min_players then return end
  start()
end)

game.on("kill", function(p, mob)
  if not hunt or mob.spawned ~= game.extension or mob.uid ~= hunt.uid then return end
  local name = hunt.mob.name
  stop_timers()
  hunt = nil
  local finds = (p:get("finds") or 0) + 1
  p:set("finds", finds)
  game.set("total", (game.get("total") or 0) + 1)
  local prize = {}
  if o.gold > 0 then
    p:give_gold(o.gold)
    prize[#prize + 1] = o.gold .. " gold"
  end
  if item_type then
    p:give_item(item_type, item_id, o.item_count, function(given)
      if given < o.item_count then p:message("Your bags were full: " .. given .. " of the prize item fit.") end
    end)
    prize[#prize + 1] = o.item_count .. " x " .. (game.item_name(item_type, item_id) or o.item)
  end
  game.notice_all(p.name .. " defeated the golden " .. name .. "! (golden finds: " .. finds .. ")")
  if #prize > 0 then p:message("Your prize: " .. table.concat(prize, ", ") .. ".") end
end)

game.command("golden", function(p, args)
  local staff = p:staff()
  local is_staff = staff >= 1 and staff <= 3
  if args == "start" and is_staff then
    local ok, why = start()
    if not ok then p:message(why) end
    return
  elseif args == "stop" and is_staff then
    if stop() then game.notice_all("The golden hunt was called off.") else p:message("No hunt is running.") end
    return
  end
  if hunt then
    local left = math.max(0, math.floor(hunt.ends - game.now()))
    p:message(hint(math.max(1, hunt.said)) .. " (" .. math.floor(left / 60) .. " min " .. (left % 60) .. " s left)")
  else
    p:message("No golden monster is out right now. One appears every " .. o.every_minutes .. " minutes or so.")
  end
  p:message("Your golden finds: " .. (p:get("finds") or 0) .. ".")
end, { staff = 0, help = "!golden: the golden monster hunt (staff: !golden start | stop)" })

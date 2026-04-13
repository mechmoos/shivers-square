local Room = require("rooms")
local opposite = { north = "south", south = "north", east = "west", west = "east" }

local function count_openings(template)
  local n = 0
  for _ in pairs(template.openings) do n = n + 1 end
  return n
end

local function build_pool()
  local pool = {}
  for _, t in ipairs(Room.templates) do
    table.insert(pool, { template = t, uses = 0 })
  end
  return pool
end

local function get_candidates(pool, direction, placed_count)
  local needed = opposite[direction]
  local candidates = {}
  for _, entry in ipairs(pool) do
    if entry.uses < 2 and entry.template.openings[needed] then
      if count_openings(entry.template) > 1 or placed_count >= 12 then
        table.insert(candidates, entry)
      end
    end
  end
  return candidates
end

local function generate_floor()
  local pool = build_pool()
  local placed = {} -- list of placed rooms
  local queue = {}  -- { room_id, direction } pairs to process

  -- Pick spawn room: must be a 3 or 4 opening template
  local spawn_candidates = {}
  for _, entry in ipairs(pool) do
    if count_openings(entry.template) >= 3 then
      table.insert(spawn_candidates, entry)
    end
  end
  local spawn_entry = spawn_candidates[math.random(#spawn_candidates)]
  spawn_entry.uses = spawn_entry.uses + 1

  local spawn_room = { id = 1, template = spawn_entry.template, connections = {} }
  table.insert(placed, spawn_room)

  -- Queue all exits from spawn room
  for dir in pairs(spawn_room.template.openings) do
    table.insert(queue, { room_id = 1, direction = dir })
  end

  -- Process queue
  while #placed < 15 and #queue > 0 do
    -- pop from front
    local job = table.remove(queue, 1)
    local parent = placed[job.room_id]

    -- skip if this exit was already filled
    if not parent.connections[job.direction] then
      local candidates = get_candidates(pool, job.direction, #placed)

      if #candidates > 0 then
        local chosen = candidates[math.random(#candidates)]
        chosen.uses = chosen.uses + 1

        local new_id = #placed + 1
        local new_room = {
          id = new_id,
          template = chosen.template,
          connections = {}
        }

        -- connect both ways
        parent.connections[job.direction] = new_id
        new_room.connections[opposite[job.direction]] = job.room_id

        table.insert(placed, new_room)

        -- queue new room's remaining exits
        for dir in pairs(new_room.template.openings) do
          if dir ~= opposite[job.direction] then
            table.insert(queue, { room_id = new_id, direction = dir })
          end
        end
      end
    end
  end

  return placed
end

return { generate_floor = generate_floor }

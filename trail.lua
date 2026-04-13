local Trail = {}

-- how many past positions to store per entity
local MAX_LENGTH = 15

-- records the player's current position at the front of the trail list
-- older positions get pushed back and eventually removed
function Trail.update_player(player)
  table.insert(player.TRAIL, 1, { x = player.POSITION.x, y = player.POSITION.y })
  if #player.TRAIL > MAX_LENGTH then
    table.remove(player.TRAIL)
  end
end

-- records the enemy's current position AND the angle it's facing
-- angle is needed so we can reconstruct the rotated triangle shape when drawing
function Trail.update_enemy(enemy, player)
  local px = player.POSITION.x + player.SIZE / 2
  local py = player.POSITION.y + player.SIZE / 2
  local angle = math.atan2(py - enemy.POSITION.y, px - enemy.POSITION.x)
  table.insert(enemy.trail, 1, { x = enemy.POSITION.x, y = enemy.POSITION.y, angle = angle })
  if #enemy.trail > MAX_LENGTH then
    table.remove(enemy.trail)
  end
end

-- draws the player trail as shrinking, fading blue squares
-- older positions are smaller and more transparent
function Trail.draw_player(player)
  for i, pos in ipairs(player.TRAIL) do
    local alpha = 1 - (i / #player.TRAIL)
    local size = player.SIZE * (1 - (i / #player.TRAIL))
    local offset = (player.SIZE - size) / 2 -- keep it centered on the original position
    love.graphics.setColor(0, 0, 1, alpha)
    love.graphics.rectangle("fill", pos.x + offset, pos.y + offset, size, size)
  end
end

-- draws the enemy trail as fading magenta triangles
-- each past position is re-rotated using the stored angle so the shape looks correct
function Trail.draw_enemy(enemy)
  for i, pos in ipairs(enemy.trail) do
    local alpha = 1 - (i / #enemy.trail)
    local a = pos.angle

    -- helper to rotate a point (ox, oy) around the stored position by angle a
    local function rp(ox, oy)
      return
          pos.x + ox * math.cos(a) - oy * math.sin(a),
          pos.y + ox * math.sin(a) + oy * math.cos(a)
    end

    local x1, y1 = rp(enemy.SIZE.c, 0)              -- tip (front)
    local x2, y2 = rp(-enemy.SIZE.a, -enemy.SIZE.b) -- back left
    local x3, y3 = rp(-enemy.SIZE.a, enemy.SIZE.b)  -- back right

    love.graphics.setColor(1, 0, 0, alpha)
    love.graphics.polygon("fill", x1, y1, x2, y2, x3, y3)
  end
end

return Trail

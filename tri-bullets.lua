local config = require("config")

local bullets = {}
bullets.list = {}

bullets.SPEED = 1000

function bullets.fire(x, y, dx, dy)
  table.insert(bullets.list, { x = x, y = y, px = x, py = y, dx = dx, dy = dy })
end

function bullets.update(dt)
  for index = #bullets.list, 1, -1 do
    local b = bullets.list[index]
    b.px = b.x
    b.py = b.y
    b.x = b.x + b.dx * dt
    b.y = b.y + b.dy * dt
    if b.x < 0 or b.x > config.WINDOW_WIDTH or b.y < 0 or b.y > config.WINDOW_HEIGHT then
      table.remove(bullets.list, index)
    end
  end
end

-- drawing the bullets
function bullets.draw()
  local trail_length = 20
  for _, b in ipairs(bullets.list) do
    local len = math.sqrt(b.dx * b.dx + b.dy * b.dy)
    local tx = b.x - (b.dx / len) * trail_length
    local ty = b.y - (b.dy / len) * trail_length
    love.graphics.setColor(1, 0, 0)
    love.graphics.setLineWidth(2)
    love.graphics.line(tx, ty, b.x, b.y)
  end
  love.graphics.setLineWidth(1)
end

function bullets.clear()
  bullets.list = {}
end

return bullets

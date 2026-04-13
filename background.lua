local config = require("config")

local blobs = {}
for i = 1, 20 do
  table.insert(blobs, {
    x = love.math.random(0, config.WINDOW_WIDTH),
    y = love.math.random(0, config.WINDOW_HEIGHT),
    r = love.math.random(3, 10),
    dx = love.math.random(-30, 30),
    dy = love.math.random(-30, 30),
  })
end

local function update(dt)
  for _, b in ipairs(blobs) do
    b.x = b.x + b.dx * dt
    b.y = b.y + b.dy * dt
    if b.x < -b.r then b.x = config.WINDOW_WIDTH + b.r end
    if b.x > config.WINDOW_WIDTH + b.r then b.x = -b.r end
    if b.y < -b.r then b.y = config.WINDOW_HEIGHT + b.r end
    if b.y > config.WINDOW_HEIGHT + b.r then b.y = -b.r end
  end
end

local function draw()
  for _, b in ipairs(blobs) do
    local layers = 6
    for i = layers, 1, -1 do
      local frac = i / layers
      local alpha = frac * 0.4
      love.graphics.setColor(0.03, 0.03, 0.03, alpha)
      love.graphics.circle("fill", b.x, b.y, b.r * (2 - frac))
    end
  end
end

-- regenerates blobs using the room id as a seed
-- same room id = same background every time you visit
local function reset(seed)
  love.math.setRandomSeed(seed)
  blobs = {}
  for i = 1, 20 do
    table.insert(blobs, {
      x = love.math.random(0, config.WINDOW_WIDTH),
      y = love.math.random(0, config.WINDOW_HEIGHT),
      r = love.math.random(3, 10),
      dx = love.math.random(-30, 30),
      dy = love.math.random(-30, 30),
    })
  end
end

return {
  update = update,
  draw = draw,
  reset = reset,
}

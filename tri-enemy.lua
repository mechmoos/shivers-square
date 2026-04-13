local config = require("config")
local bullets = require("tri-bullets")

local SHOOT_COOLDOWN = 0.2

-- creates and returns a new enemy instance
local function new()
  return {
    POSITION = {
      x = love.math.random(20, config.WINDOW_WIDTH - 20),
      y = love.math.random(20, config.WINDOW_HEIGHT - 20),
    },
    SIZE = { a = 10, b = 10, c = 10 },
    SPEED = 190,
    MIN_DIST = 150,
    trail = {},
    HEALTH = 100,
    ALIVE = true,
    dx = love.math.random(-100, 100) / 100,
    dy = love.math.random(-100, 100) / 100,
    wander_timer = 0,
    shoot_timer = love.math.random(0, 100) / 100,
  }
end

-- updates a single enemy instance
local function update(enemy, dt, player)
  -- wander: pick a new random direction every ~2 seconds
  enemy.wander_timer = enemy.wander_timer + dt
  if enemy.wander_timer > 0.5 then
    enemy.dx = love.math.random(-100, 100) / 100
    enemy.dy = love.math.random(-100, 100) / 100
    enemy.wander_timer = 0
  end

  -- normalize direction so speed stays consistent
  local len = math.sqrt(enemy.dx ^ 2 + enemy.dy ^ 2)
  if len > 0 then
    enemy.dx = enemy.dx / len
    enemy.dy = enemy.dy / len
  end

  enemy.POSITION.x = enemy.POSITION.x + enemy.dx * enemy.SPEED * dt
  enemy.POSITION.y = enemy.POSITION.y + enemy.dy * enemy.SPEED * dt

  -- keep within window bounds
  enemy.POSITION.x = math.max(10, math.min(enemy.POSITION.x, config.WINDOW_WIDTH - 10))
  enemy.POSITION.y = math.max(10, math.min(enemy.POSITION.y, config.WINDOW_HEIGHT - 10))

  -- implementing shooting
  enemy.shoot_timer = enemy.shoot_timer + dt
  if enemy.shoot_timer >= SHOOT_COOLDOWN then
    enemy.shoot_timer = 0
    local px = player.POSITION.x + player.SIZE / 2
    local py = player.POSITION.y + player.SIZE / 2
    local bx = enemy.POSITION.x
    local by = enemy.POSITION.y
    local adx = px - bx
    local ady = py - by
    local alen = math.sqrt(adx * adx + ady * ady)
    if alen > 0 then
      bullets.fire(bx, by, (adx / alen) * bullets.SPEED, (ady / alen) * bullets.SPEED)
    end
  end
end
return {
  new = new,
  update = update,
  TRAIL = TRAIL,
}

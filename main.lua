local love = require("love")
local Floor = require("floor")
local player = require("player")
local config = require("config")
local tri = require("tri-enemy")
local background = require("background")
local bullets = require("tri-bullets")
local Trail = require("trail")

math.randomseed(os.time())
local floor = Floor.generate_floor()
local current_room = { id = 1 }

-- spawning enemies
local ENEMY_ROOMS = { [5] = true, [8] = true, [12] = true }
local enemies = {}
for i = 1, 2 do
  table.insert(enemies, tri.new())
end


function love.load()
  love.window.setMode(config.WINDOW_WIDTH, config.WINDOW_HEIGHT, { resizable = false })
end

function love.update(dt)
  -- background animation
  background.update(dt)

  -- update enemies only when in their room
  if ENEMY_ROOMS[current_room.id] then
    for _, enemy in ipairs(enemies) do
      tri.update(enemy, dt, player)
      Trail.update_enemy(enemy, player)
    end
  end

  bullets.update(dt)

  -- adding player trail
  Trail.update_player(player)

  -- Movement
  if love.keyboard.isDown("down") then
    player.POSITION.y = player.POSITION.y + player.SPEED * dt
  end
  if love.keyboard.isDown("up") then
    player.POSITION.y = player.POSITION.y - player.SPEED * dt
  end
  if love.keyboard.isDown("left") then
    player.POSITION.x = player.POSITION.x - player.SPEED * dt
  end
  if love.keyboard.isDown("right") then
    player.POSITION.x = player.POSITION.x + player.SPEED * dt
  end

  -- Moving between rooms
  local neighbor = floor[current_room.id].connections
  if player.POSITION.y < 0 then
    if neighbor.north then
      current_room.id = neighbor.north
      bullets.clear()
      background.reset(current_room.id)
      player.POSITION.y = config.WINDOW_HEIGHT - player.SIZE
    else
      player.POSITION.y = 0
    end
  elseif player.POSITION.y > config.WINDOW_HEIGHT - player.SIZE then
    if neighbor.south then
      current_room.id = neighbor.south
      bullets.clear()
      background.reset(current_room.id)
      player.POSITION.y = 0
    else
      player.POSITION.y = config.WINDOW_HEIGHT - player.SIZE
    end
  elseif player.POSITION.x < 0 then
    if neighbor.west then
      current_room.id = neighbor.west
      bullets.clear()
      background.reset(current_room.id)
      player.POSITION.x = config.WINDOW_WIDTH - player.SIZE
    else
      player.POSITION.x = 0
    end
  elseif player.POSITION.x > config.WINDOW_WIDTH - player.SIZE then
    if neighbor.east then
      current_room.id = neighbor.east
      bullets.clear()
      background.reset(current_room.id)
      player.POSITION.x = 0
    else
      player.POSITION.x = config.WINDOW_WIDTH - player.SIZE
    end
  end
end

function love.draw()
  -- background animation
  background.draw()

  -- player trail
  Trail.draw_player(player)

  love.graphics.setBackgroundColor(0.005, 0.005, 0.005)

  if player.ALIVE == true then
    love.graphics.setColor(0, 0, 1)
    -- Making the player pulse
    local pulse = math.sin(love.timer.getTime() * 4) * 3
    love.graphics.rectangle("fill", player.POSITION.x - pulse / 2, player.POSITION.y - pulse / 2,
      player.SIZE + pulse,
      player.SIZE + pulse)
  end

  -- draw enemies only when in their room
  if ENEMY_ROOMS[current_room.id] then
    local px = player.POSITION.x + player.SIZE / 2
    local py = player.POSITION.y + player.SIZE / 2

    for _, enemy in ipairs(enemies) do
      local angle = math.atan2(py - enemy.POSITION.y, px - enemy.POSITION.x)

      -- enemy trail
      -- Trail.draw_enemy(enemy)

      -- rotate a local offset point around the enemy's center by the aim angle
      local function rp(ox, oy)
        return
            enemy.POSITION.x + ox * math.cos(angle) - oy * math.sin(angle),
            enemy.POSITION.y + ox * math.sin(angle) + oy * math.cos(angle)
      end

      local x1, y1 = rp(enemy.SIZE.c, 0)
      local x2, y2 = rp(-enemy.SIZE.a, -enemy.SIZE.b)
      local x3, y3 = rp(-enemy.SIZE.a, enemy.SIZE.b)

      love.graphics.setColor(0.6, 0, 0)
      love.graphics.polygon("fill", x1, y1, x2, y2, x3, y3)
    end
    bullets.draw()
  end
end

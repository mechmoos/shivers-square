local config = require("config")

local SIZE = 20
local SPEED = 200
local ALIVE = true
local TRAIL = {}
local POSITION = {
  x = config.WINDOW_WIDTH / 2 - SIZE / 2,
  y = config.WINDOW_HEIGHT / 2 - SIZE / 2,
}

return {
  ALIVE = ALIVE,
  POSITION = POSITION,
  SIZE = SIZE,
  SPEED = SPEED,
  TRAIL = TRAIL,
}

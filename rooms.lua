local templates = {
  -- 4 ones
  { id = 1,  openings = { north = true } },
  { id = 2,  openings = { south = true } },
  { id = 3,  openings = { east = true } },
  { id = 4,  openings = { west = true } },
  -- 2 twos
  { id = 5,  openings = { north = true, south = true } },
  { id = 6,  openings = { east = true, west = true } },
  -- 4 bent twos
  { id = 7,  openings = { north = true, east = true } },
  { id = 8,  openings = { north = true, west = true } },
  { id = 9,  openings = { south = true, east = true } },
  { id = 10, openings = { south = true, west = true } },
  -- 4 threes
  { id = 11, openings = { north = true, east = true, west = true } },
  { id = 12, openings = { south = true, east = true, west = true } },
  { id = 13, openings = { north = true, south = true, east = true } },
  { id = 14, openings = { north = true, south = true, west = true } },
  -- 1 fours
  { id = 15, openings = { north = true, south = true, east = true, west = true } },
}

return {
  templates = templates
}

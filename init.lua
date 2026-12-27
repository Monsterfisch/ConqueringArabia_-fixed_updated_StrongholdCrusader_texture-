-- Desert weather for Map Weather (format: the Map Weather README): hot clear days with heat haze
-- and drifting cloud shadows, morning mist over oases and rivers, drifting sand, sandstorms
-- that are thickest over large dune fields, dry thunderstorms with sand blowing low over the
-- ground, heat shimmer on hot days, rare rain showers and rarer thunderstorms with lightning, with sandstorm, rain and thunder sounds, and black smoke over fires. The weather
-- comes back to clear skies after every spell. Enemy lords attacking the player make the
-- stronger states a little likelier and longer.
-- Speeds and wind are pixels per 1/60 s; dwell, fade and linger times are seconds.
local DIR = "ucp/plugins/ConqueringArabia/weather/"

-- at night (Map Weather's experimental night): buildings lit in 3D, with their own few lights where
-- somebody is home or at work or on the walls, and the shapes of walls, goods, rocks and plants
local NIGHT = { models = DIR .. "night/buildings.depth", sprites = DIR .. "night/small.sprites" }

-- sand: thick over large dune fields, thin over water
local SANDY = { dunes = 3, wet = 0.4, near = 4 }

local WEATHER = {
  night = NIGHT,
  particles = {
    color = { 175, 188, 205 },
    per = 160,
    max = 12000,
    layers = {
      -- sand grains blown along by the wind, fine and coarse
      { name = "sand", optIn = true, share = 60, size = { 1, 1.6 }, speed = { 0.3, 0.8 }, alpha = 0.55,
        wind = 3.5, sway = 1, swayTime = 2, soft = 0.3, color = { 214, 186, 140 } },
      { name = "sand", optIn = true, share = 40, size = { 1.8, 2.6 }, speed = { 0.6, 1.2 }, alpha = 0.45,
        wind = 3, soft = 0.5, color = { 196, 166, 118 } },
      -- rain in two depths
      { name = "rain", optIn = true, share = 60, size = { 1.4, 1.8 }, stretch = 10, speed = { 5, 6.5 },
        alpha = 0.3, wind = 3.6, soft = 0.6, slant = 1, depth = 0.85, steady = true, color = { 150, 156, 165 } },
      { name = "rain", optIn = true, share = 40, size = { 1.8, 2.4 }, stretch = 11, speed = { 7, 9 },
        alpha = 0.4, wind = 4.2, soft = 0.6, slant = 1, depth = 0.85, steady = true, color = { 150, 156, 165 } },
    },
  },
  sheets = {
    -- cloud shadows: dark patches on the ground that drift with the wind
    { name = "shadows", image = DIR .. "clouds.tga", color = { 24, 18, 12 }, alpha = 0.22, cover = 1.5,
      texel = 9, depth = 1, wind = 1 },
    -- heat haze: warm sunlight that brightens the land (lights much, darks little), so it
    -- keeps its contrast
    { name = "haze", image = DIR .. "haze.tga", color = { 255, 236, 196 }, alpha = 0.28, blend = "brighten", texel = 16,
      depth = 0.5, wind = 0.2, drift = { 0.05, 0.02 } },
    -- morning mist over oases, rivers and marsh
    { name = "mist", image = DIR .. "fog.tga", color = { 228, 224, 214 }, alpha = 0.5, texel = 3,
      depth = 1, wind = 0.3, drift = { 0.15, 0.05 },
      terrain = { wet = 2.5, near = 5, high = { 40, 90 } } },
    -- blowing sand in four layers, each at its own speed and slant, so their shapes keep changing
    -- against each other: long streaks, rolling billows, wisps and fine fast threads
    { name = "dust", image = DIR .. "dust.tga", color = { 200, 166, 112 }, alpha = 0.4, cover = 1.5,
      texel = 6, depth = 1, wind = 3, drift = { 0.5, 0.05 }, terrain = SANDY },
    { name = "dustBillows", image = DIR .. "dust2.tga", color = { 186, 150, 100 }, alpha = 0.38, cover = 1.5,
      texel = 4, depth = 1, wind = 1.8, drift = { 0.15, -0.12 }, terrain = SANDY },
    { name = "dustWisps", image = DIR .. "fog2.tga", color = { 206, 174, 124 }, alpha = 0.35, cover = 1.3,
      texel = 5, depth = 1, wind = 2.4, drift = { 0.3, 0.15 }, terrain = SANDY },
    { name = "dustFine", image = DIR .. "dust3.tga", color = { 214, 184, 136 }, alpha = 0.3, cover = 1.3,
      texel = 2, depth = 1, wind = 4, drift = { 0.8, 0 }, terrain = SANDY },
    -- sandy fog driven low over the ground in a dry thunderstorm, lying in the low ground
    -- (a strong drift of its own: it never stands still, even in a lull)
    { name = "sandFog", image = DIR .. "fog2.tga", color = { 192, 158, 110 }, alpha = 0.5, texel = 4,
      depth = 1, wind = 3.5, drift = { 1.4, 0.15 },
      terrain = { dunes = 1.5, wet = 0.5, near = 4, high = { 60, 130 } } },
    -- the brown dark of a sandstorm or a thunderstorm over the whole battlefield
    { name = "gloom", image = DIR .. "gloom.tga", color = { 62, 48, 36 }, alpha = 0.3, texel = 32, depth = 0 },
    -- clouds: rare and thin on clear days, grey in storms; zooming in they swell and fade
    { name = "cloudsLow", image = DIR .. "clouds.tga", color = { 242, 238, 230 }, dark = { 112, 102, 90 },
      alpha = 0.5, cover = 2.5, texel = 6, wind = 1, zoom = { 0.5, 1 } },
    { name = "cloudsHigh", image = DIR .. "clouds.tga", color = { 250, 248, 244 }, dark = { 136, 128, 116 },
      alpha = 0.45, cover = 2.5, texel = 10, wind = 1.5, zoom = { 0.4, 0.9 } },
  },
  lightning = { color = { 240, 236, 255 }, alpha = 0.45,
    -- a clap after each flash, one of four at random, later ones farther and quieter
    thunder = { file = { DIR .. "sounds/thunder1.wav", DIR .. "sounds/thunder2.wav",
      DIR .. "sounds/thunder3.wav", DIR .. "sounds/thunder4.wav" }, volume = 1, delay = { 0.3, 3 } } },
  -- sandstorm wind and rain, louder zoomed in
  sounds = {
    { name = "sandstorm", file = { DIR .. "sounds/sandwind1.wav", DIR .. "sounds/sandwind2.wav",
      DIR .. "sounds/sandwind3.wav", DIR .. "sounds/sandwind4.wav" }, volume = 1, zoom = { 0.5, 1.5 },
      far = 1, near = 0.5 },
    { name = "rain", file = DIR .. "sounds/rain.wav", volume = 1, zoom = { 0.5, 1.5 }, far = 0.45 },
    -- at night: crickets and now and then an owl, frogs near marsh (made for these packs, see
    -- weather/sounds/CREDITS.md)
    { name = "crickets", file = DIR .. "sounds/crickets.wav", volume = 0.8, time = "night", zoom = { 0.6, 2 }, far = 0.05 },
    { name = "owl", file = { DIR .. "sounds/owl1.wav", DIR .. "sounds/owl2.wav" }, volume = 0.7, time = "night",
      zoom = { 0.6, 2 }, far = 0.15 },
    { name = "frogs", file = DIR .. "sounds/frogs.wav", volume = 0.8, time = "night", terrain = "marsh",
      zoom = { 0.6, 2 }, far = 0.05 },
  },
  -- heat shimmer: the map wobbles in patches on hot days
  heat = { amount = 2, size = 24, speed = 1, fire = 1 },
  -- dark smoke over fires: the more tiles burn, the thicker and taller the cloud
  smoke = { color = { 30, 28, 27 }, sprite = DIR .. "smoke.png", alpha = 0.35, rate = 0.8, height = 1 },
  -- rain drops on the camera lens, like on a window pane: big ones run down and leave wet trails
  lens = { size = { 6, 24 }, max = 768, rate = 2, fine = 110, slide = 0.45, speed = { 60, 170 }, life = { 1.5, 4 },
    alpha = 0.7 },
  -- drawn and timed as Map Weather 1.0.1 to 1.0.3 did
  draw = "screen", blend = "dither", timing = "game", pause = "wait", windTurn = "round", newGame = "fresh",
  states = {
    -- hot and clear: a little haze, a few high clouds and their shadows
    { name = "clear", density = 0, wind = 0.2, heat = 0.3,
      sounds = { crickets = 1, owl = 1, frogs = 1 }, dwell = { 180, 480 }, fade = { 20, 40 },
      sheets = { haze = 0.3, shadows = 0.7, cloudsHigh = 0.15 },
      next = { mist = 0.1, heat = 0.25, cloudy = 0.1, dusty = 0.4, sandstorm = 0.15 } },
    -- morning mist over the oases and rivers
    { name = "mist", density = 0, wind = 0.05,
      sounds = { crickets = 0.5, owl = 0.5, frogs = 0.5 }, dwell = { 60, 150 }, fade = { 20, 40 },
      sheets = { mist = 1, haze = 0.2, cloudsLow = 0.2 },
      next = { clear = 0.85, dusty = 0.15 } },
    -- a heatwave: still air under a scorching sun with no clouds, the land much brighter
    { name = "heat", density = 0, wind = 0.05, heat = 1,
      sounds = { crickets = 1, owl = 1, frogs = 1 }, dwell = { 120, 300 }, fade = { 20, 40 },
      sheets = { haze = 1 },
      next = { clear = 0.5, dusty = 0.4, dryStorm = 0.1 } },
    { name = "cloudy", density = 0, wind = 0.4, cover = 0.3, shade = 0.2,
      sounds = { crickets = 0.4, owl = 0.4, frogs = 0.4 }, dwell = { 90, 240 }, fade = { 15, 30 },
      sheets = { shadows = 1, haze = 0.15, cloudsLow = 0.7, cloudsHigh = 0.8 },
      next = { clear = 0.4, dusty = 0.15, rain = 0.15, sandstorm = 0.1, dryStorm = 0.2 } },
    -- a breeze with sand drifting over the ground
    { name = "dusty", density = 0.2, wind = 1.6, gust = 0.5, turbulence = 0.2, trees = 0.4, heat = 0.15,
      layers = { sand = 1 }, sounds = { sandstorm = 0.25, crickets = 0.4 }, dwell = { 90, 240 }, fade = { 10, 20 },
      sheets = { dust = 0.3, dustBillows = 0.3, dustWisps = 0.4, dustFine = 0.4, haze = 0.3, shadows = 0.4 },
      next = { clear = 0.35, heat = 0.1, sandstorm = 0.45, dryStorm = 0.1 } },
    -- a rare desert shower
    { name = "rain", density = 0.45, haze = 0.12, wind = 0.8, lens = 0.3, trees = 0.3, cover = 0.6, shade = 0.45,
      layers = { rain = 1 }, sounds = { rain = 0.7 }, dwell = { 45, 120 }, fade = { 10, 20 }, cooldown = 1200,
      sheets = { mist = 0.25, gloom = 0.15, cloudsLow = 1, cloudsHigh = 0.8 },
      next = { clear = 0.6, cloudy = 0.3, thunderstorm = 0.1 } },
    -- a sandstorm: a wall of sand, strongest over the dunes
    { name = "sandstorm", density = 0.9, wind = 3, gust = 1.5, turbulence = 0.5, lift = 0.3, trees = 1,
      cover = 1, shade = 0.6, layers = { sand = 1 }, sounds = { sandstorm = 1 },
      dwell = { 60, 180 }, fade = { 15, 25 }, cooldown = 300,
      sheets = { dust = 1, dustBillows = 1, dustWisps = 1, dustFine = 1, gloom = 0.7, cloudsLow = 0.4 },
      next = { dusty = 0.6, clear = 0.4 } },
    -- a dry thunderstorm: lightning and thunder without rain, dark clouds, and sand driven low
    -- over the ground by the wind
    { name = "dryStorm", density = 0.3, wind = 2.4, gust = 1.3, turbulence = 0.4, trees = 1,
      cover = 0.9, shade = 0.8, layers = { sand = 1 }, sounds = { sandstorm = 0.6 },
      dwell = { 60, 150 }, fade = { 12, 20 }, fadeOut = { 5, 9 }, cooldown = 900, lightning = { 6, 20 },
      sheets = { sandFog = 1, dustFine = 0.5, gloom = 0.8, cloudsLow = 1, cloudsHigh = 0.9 },
      next = { dusty = 0.4, clear = 0.45, sandstorm = 0.15 } },
    -- a very rare thunderstorm over the desert
    { name = "thunderstorm", density = 0.85, haze = 0.18, speed = 1.2, wind = 1.5, lens = 0.8, trees = 1,
      cover = 1, shade = 1, layers = { rain = 1 }, sounds = { rain = 1 }, gust = 1.2, turbulence = 0.3,
      dwell = { 40, 90 }, fade = { 8, 12 }, fadeOut = { 15, 25 }, cooldown = 1800, lightning = { 8, 25 },
      sheets = { gloom = 1, cloudsLow = 1, cloudsHigh = 1 },
      next = { rain = 0.5, clear = 0.5 } },
  },
  start = "clear",
  motionStart = 0.6,
  variation = 0.15,
  pressure = { attacks = { 1.2, 1.5, 2 }, linger = { 15, 30 } },
  windChange = { 20, 40 },
  windEase = 4,
}

-- Takes a sheet out of the weather and out of every state.
local function dropSheet(name)
  for i = #WEATHER.sheets, 1, -1 do
    if WEATHER.sheets[i].name == name then table.remove(WEATHER.sheets, i) end
  end
  for _, st in ipairs(WEATHER.states) do
    if st.sheets then st.sheets[name] = nil end
  end
end

-- Takes a state out of every state's next choices (it is then never reached).
local function dropState(name)
  for _, st in ipairs(WEATHER.states) do st.next[name] = nil end
end

local function configure(config)
  if config.sandstorms == false then
    dropState("sandstorm")
    dropState("dusty")
  end
  if config.dryStorms == false then
    dropState("dryStorm")
    dropSheet("sandFog")
  end
  if config.heat == false then
    dropState("heat")
    dropSheet("haze")
    WEATHER.heat = nil
    for _, st in ipairs(WEATHER.states) do st.heat = nil end
  end
  if config.mist == false then dropSheet("mist") end
  if config.clouds == false then
    dropSheet("shadows")
    dropSheet("cloudsLow")
    dropSheet("cloudsHigh")
  end
  if config.rain == false then
    dropState("rain")
    dropState("thunderstorm")
  end
  if config.lens == false then WEATHER.lens = nil end
  if config.smoke == false then WEATHER.smoke = nil end
  if config.sounds == false then
    WEATHER.sounds = nil
    WEATHER.lightning.thunder = nil
    for _, st in ipairs(WEATHER.states) do st.sounds = nil end
  end
end

return {
  enable = function(self, config)
    modules.files:registerFileSource('ucp/plugins/ConqueringArabia/resources/')
    if type(config) ~= "table" then config = {} end
    if config.weather ~= false then
      configure(config)
      -- the game's wind sounds, replaced while the weather is on
      if config.sounds ~= false then
        modules.files:registerFileSource('ucp/plugins/ConqueringArabia/weather-sounds/')
      end
      modules["map-weather"]:setWeather(WEATHER)
    end
  end,

  disable = function(self, config)

  end,
}

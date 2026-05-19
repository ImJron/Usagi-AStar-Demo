require("data.events")
require("data.enum")
Gamestate = require("lib.hump.gamestate")
Class = require("lib.hump.class")
--- @type HUMP_SIGNAL
Signal = require("lib.hump.signal")
--- @type HUMP_TIMER
Timer = require("lib.hump.timer")

function _config()
	---@type Usagi.Config
	return { name = "Pathfinding Demo", game_width = 320, game_height = 320 }
end

function _init()
	Gamestate.switch("state.main")
end

function _update(dt)
    Timer.update(dt)
	Gamestate.current():update(dt)
end

function _draw(dt)
	Gamestate.current():draw()
end

---@class Game: HUMP_CLASS
---@overload fun(...): Game
local Game = Class()
local Map = require("class.map")

function Game:init(...)
	self.Map = Map(20, 20)
	self.System = {
		Node = require("system.nodeSystem"),
		AStar = require("system.aStar"),
        Sound = require("system.sound")
	}
	self.System.AStar:init(self.Map)
	self.System.Node:init(self.Map.NodeIndex)
    self.System.Sound:init()
end

function Game:update(dt)
	self.System.Node:update(input.mouse())
end

function Game:draw()
	gfx.clear(gfx.COLOR_BLACK)
	self.System.Node:draw()
end

return Game

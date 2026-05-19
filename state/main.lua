local MouseButton = {
	input.MOUSE_LEFT,
	input.MOUSE_RIGHT,
}

local Key = {
	input.KEY_Q,
	input.KEY_W,
	input.KEY_R,
}

local State = {}

function State:init()
	self.Game = require("class.game")()
end

function State:update(dt)
	self:_updateInput()
	self.Game:update(dt)
end

function State:draw()
	self.Game:draw()
end

function State:_updateInput()
	for _, button in ipairs(Key) do
		if input.key_pressed(button) then
			self.Game.System.Node:onButtonPressed(button)
		end
	end
	if input.key_pressed(input.KEY_SPACE) then
		if input.key_held(input.KEY_LSHIFT) then
			self.Game.System.AStar:solvePath()
		else
			self.Game.System.AStar:solvePathInSteps()
		end
	end
	if input.key_pressed(input.KEY_S) then
		Timer.clear()
		self.Game.System.AStar:step()
	end
end

return State

local SoundSystem = {}

function SoundSystem:init()
	self.index = 1
	Signal.register(Events.onAStarStep, function(distance)
		self:onNodePing(distance)
	end)
end

function SoundSystem:onNodePing(distance)
	local rounded = 1 + distance * 0.05
	local realNumber = rounded % 3
	if realNumber <= 0 then
		realNumber = realNumber + 1
	end
	sfx.play_ex("ping", 1, realNumber, 0)
end

return SoundSystem

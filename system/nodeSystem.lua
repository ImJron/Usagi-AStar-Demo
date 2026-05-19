local NodeSystem = {
	NodeIndex = nil,
	--- @type Node
	currentlyHoveredNode = nil,
}

local color = {
	[Enum.NodeType.Base] = gfx.COLOR_LIGHT_GRAY,
	[Enum.NodeType.Blocked] = gfx.COLOR_BLACK,
	[Enum.NodeType.Reachable] = gfx.COLOR_DARK_GREEN,
	[Enum.NodeType.Explored] = gfx.COLOR_RED,
	[Enum.NodeType.Target] = gfx.COLOR_YELLOW,
	[Enum.NodeType.Confirmed] = gfx.COLOR_DARK_BLUE,
	[Enum.NodeType.Finalized] = gfx.COLOR_BLUE,
}

function NodeSystem:init(nodeIndex)
	self.NodeIndex = nodeIndex
end

function NodeSystem:update(mx, my)
	if self.currentlyHoveredNode then
		if input.key_held(input.KEY_B) then
			if self.currentlyHoveredNode.type == Enum.NodeType.Base then
				self.currentlyHoveredNode.type = Enum.NodeType.Blocked
			end
		elseif input.key_held(input.KEY_E) then
			if self.currentlyHoveredNode.type == Enum.NodeType.Blocked then
				self.currentlyHoveredNode.type = Enum.NodeType.Base
			end
		end
	end
	for _, node in ipairs(self.NodeIndex) do
		local realX = node.x * usagi.SPRITE_SIZE
		local realY = node.y * usagi.SPRITE_SIZE
		if mx > realX and mx < realX + usagi.SPRITE_SIZE and my > realY and my < realY + usagi.SPRITE_SIZE then
			self.currentlyHoveredNode = node
			return
		end
	end
	self.currentlyHoveredNode = nil
end

function NodeSystem:onButtonPressed(button)
	if not self.currentlyHoveredNode then
		return
	end
	Signal.emit(Events.onNodeInteract, self.currentlyHoveredNode, button)
end

function NodeSystem:draw()
	for _, node in pairs(self.NodeIndex) do
		local realX = node.x * usagi.SPRITE_SIZE
		local realY = node.y * usagi.SPRITE_SIZE
		gfx.rect_fill(realX, realY, usagi.SPRITE_SIZE, usagi.SPRITE_SIZE, color[node.type])
		if self.currentlyHoveredNode == node then
			gfx.rect(realX, realY, usagi.SPRITE_SIZE, usagi.SPRITE_SIZE, gfx.COLOR_BLACK)
		end
		gfx.rect(realX, realY, usagi.SPRITE_SIZE, usagi.SPRITE_SIZE, gfx.COLOR_WHITE)
	end
end
return NodeSystem

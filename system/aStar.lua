local AStar = {}

local function getManhattanDistance(a, b)
	return math.abs(a.x - b.x) + math.abs(a.y - b.y)
end

--- @param map Map
function AStar:init(map)
	self.Map = map
	self:reset()
	Signal.register(Events.onNodeInteract, function(node, button)
		if self.complete then
			self:reset()
		end
		if button == input.KEY_R then
			self:reset()
		end
		if button == input.KEY_Q and #self.reachable == 0 then
			node.fScore = 0
			self:setNodeReachable(node)
		end
		if button == input.KEY_W then
			self:setTarget(node)
		end
	end)
end

function AStar:setNodeReachable(node)
	node.type = Enum.NodeType.Reachable
	table.insert(self.reachable, node)
end

function AStar:setNodeExplored(node)
	node.type = Enum.NodeType.Explored
	table.insert(self.explored, node)
	for i, reachableNode in ipairs(self.reachable) do
		if node == reachableNode then
			table.remove(self.reachable, i)
			return
		end
	end
end

function AStar:confirmPath()
	-- Initialize the first node
	local previousNode = self.currentTarget.previousNode
	table.insert(self.confirmed, self.currentTarget)

	-- Loop through the path by chain starting from our target and build the confirmed path list
	while previousNode do
		table.insert(self.confirmed, previousNode)
		previousNode = previousNode.previousNode
	end
	for i, node in ipairs(self.confirmed) do
		self.confirmed[i].type = Enum.NodeType.Confirmed
	end
	self.complete = true
end

function AStar:getNextReachableNode()
	local thisNode = nil
	local potentialLowestFScore = math.huge

	for _, node in ipairs(self.reachable) do
		local gScore = node.fScore
		local hScore = getManhattanDistance(node, self.currentTarget)
		local fScore = gScore + hScore
		-- print("\nChecking reachable node:", node.id)
		-- print("Current Node Cost:", gScore)
		-- print("Distance to goal:", hScore)
		-- print("Total Cost", fScore)

		if fScore < potentialLowestFScore then
			thisNode = node
			potentialLowestFScore = fScore
		end
	end
	-- print("\nShortest node selected:", thisNode.id, potentialLowestFScore)
	return thisNode
end

function AStar:step()
	if #self.reachable < 1 or not self.currentTarget then
		self.complete = true
		return
	end
	if self.complete then
		return
	end

	--- @type Node
	local thisNode = self:getNextReachableNode()
	local x, y = thisNode.x, thisNode.y
	local adjacentNodes = {
		self.Map:getNode(x - 1, y),
		self.Map:getNode(x + 1, y),
		self.Map:getNode(x, y - 1),
		self.Map:getNode(x, y + 1),
	}
	for _, node in pairs(adjacentNodes) do
		if node.type == Enum.NodeType.Target then
			node.previousNode = thisNode
			node.fScore = thisNode.fScore + 1
			self:confirmPath()
			return
		end

		if node.type == Enum.NodeType.Base then
			self:setNodeReachable(node)
		end

		if node.fScore > thisNode.fScore + 1 then
			node.previousNode = thisNode
			node.fScore = thisNode.fScore + 1
		end
	end
	Signal.emit(Events.onAStarStep, thisNode.fScore)
	self:setNodeExplored(thisNode)
end

function AStar:reset()
	for i, node in ipairs(self.Map.NodeIndex) do
		self.Map.NodeIndex[i].type = Enum.NodeType.Base
		self.Map.NodeIndex[i].previousNode = nil
		self.Map.NodeIndex[i].fScore = math.huge
	end
	--- @type Node
	self.currentTarget = nil
	--- @type Node[]
	self.reachable = {}
	--- @type Node[]
	self.explored = {}
	--- @type Node[]
	self.confirmed = {}
	self.complete = false
	self.searching = false
	Timer.clear()
end

function AStar:setTarget(node)
	for i, node in ipairs(self.Map.NodeIndex) do
		if node.type == Enum.NodeType.Target then
			node.type = Enum.NodeType.Base
		end
	end
	self.currentTarget = node
	node.type = Enum.NodeType.Target
end

function AStar:solvePathInSteps()
	local t = 1
	if self.searching then
		return
	end
	self.searching = true
	if not self.currentTarget or #self.reachable < 1 then
		return
	end
	Timer.every(0.1, function()
		self:step()
		if self.complete then
			Timer.clear()
			Timer.every(0.05, function()
				local node = table.remove(self.confirmed)
				node.type = Enum.NodeType.Finalized
				Signal.emit(Events.onAStarStep, node.fScore)
			end, #self.confirmed)
		end
	end)
end

function AStar:solvePath()
	while not self.complete do
		self:step()
	end
end

return AStar

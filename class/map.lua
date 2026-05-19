local Node = require("class.node")
---@class Map: HUMP_CLASS
---@overload fun(w, h): Map
local Map = Class({})
local ID = 0

function Map:init(w, h)
	--- @type Node[][]
	self.Nodes = {}
	--- @type Node[]
	self.NodeIndex = {}
	for x = 0, w - 1 do
		self.Nodes[x] = {}
		for y = 0, h - 1 do
			local node = Node(x, y)
			node.id = ID
			self.Nodes[x][y] = node
			table.insert(self.NodeIndex, node)
			ID = ID + 1
		end
	end
end

function Map:getNode(x, y)
	if self.Nodes[x] then
		return self.Nodes[x][y]
	end
end

return Map

---@class Node: HUMP_CLASS
---@overload fun(x, y): Node
local Node = Class {}

function Node:init(x, y)
    self.id = nil
    self.x = x
    self.y = y
    self.type = Enum.NodeType.Base
    self.hovered = false
    self.previousNode = nil
    self.fScore = math.huge
end

return Node
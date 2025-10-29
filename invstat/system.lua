local sys = {}
local ui = require("invstat.ui")

local monitors = {}
local inventories = {}
function sys.discoverPeripherals()
	local array = {}
	local scan = peripheral.getNames()
	for i, device in ipairs(scan) do
		print("Detected device: " .. device .. " of type " .. peripheral.getType(device))
		array[i] = device
	end
	return array
end

return sys
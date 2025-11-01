local sys = {}
local ui = require("ui")
local invManager = require("inventory")
local peripherals = {}
local monitors = {}
function DiscoverPeripherals()
	local array = {}
	local scan = peripheral.getNames()
	for i, device in ipairs(scan) do
		array[i] = device
	end
	return array
end

local function clearTable(t)
	for i in pairs(t) do
		t[i] = nil
	end
end

local function isInTable(key, table)
	for i, v in ipairs(table) do
		if v == key then
			return true
		end
	end
	return false
end
local function copyTable(t1, t2)
	clearTable(t2)
	for i, v in pairs(t1) do
		t2[i] = v
	end
end
function MapMonitors()
	local periphs = DiscoverPeripherals()
	for i, p in ipairs(periphs) do
		local t = peripheral.getType(p)
		if t == "monitor" then
			table.insert(monitors, peripheral.wrap(p))
			print("[monitors] Added " .. p)
		end
	end
end

local function UpdatePeriphs()
	local p = DiscoverPeripherals()
	copyTable(p, peripherals)
	MapMonitors()
	invManager.refreshDevices(p)
end

local function Loop()
	while true do
		monitors[1].setCursorPos(1, 1)
		monitors[1].setBackgroundColor(colors.black)
		monitors[1].setTextColor(colors.white)
		local inventories = invManager.get()
		for i, v in ipairs(inventories) do
			ui.drawPercentRect(monitors[1], (5 * (i - 1)) + 2, 2, 0, v.name, v.percentFull, v.items)
		end
		sleep(0.2)
	end
end

local function ListenEvents()
	repeat
		local event, side = os.pullEvent()
		if event == "peripheral_detach" then
			print("Peripheral " .. side .. " was detached")
		end
		if event == "peripheral" then
			print("Peripheral " .. side .. " was attached")
		end
	until event == "peripheral_detach" or event == "peripheral"
end

function sys.init()
	local p = DiscoverPeripherals()
	UpdatePeriphs()
	invManager.init(p)
	sleep(3)
	monitors[1].clear()
	monitors[1].setBackgroundColor(colors.black)
	monitors[1].setTextColor(colors.white)
	while true do
		parallel.waitForAny(Loop, ListenEvents)
		UpdatePeriphs()
		monitors[1].clear()
	end
end

return sys

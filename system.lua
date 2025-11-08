local sys = {}
local ui = require("ui")
local invManager = require("inventory")
local httpM = require("httpManager")
local peripherals = {}
local monitors = {}

local storageMonitor
local statsMonitor
local graphMonitor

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

local function ResetMonitors()
	for i, mon in ipairs(monitors) do
		mon.clear()
		mon.setBackgroundColor(colors.black)
		mon.setTextColor(colors.white)
		mon.setTextScale(1)
	end
end
local function createDataTuple()
	local time = textutils.formatTime(os.time("local"))
	local temp = httpM.getTemperature()
	local weather = httpM.getWeather()

	return time, temp, weather
end

local function UpdatePeriphs()
	local p = DiscoverPeripherals()
	copyTable(p, peripherals)
	MapMonitors()
	invManager.refreshDevices(p)
end

local function Loop()
	while true do
		storageMonitor.setCursorPos(1, 1)
		storageMonitor.setBackgroundColor(colors.black)
		storageMonitor.setTextColor(colors.white)
		local inventories = invManager.get()
		for i, v in ipairs(inventories) do
			ui.drawPercentRect(storageMonitor, (5 * (i - 1)) + 2, 2, 0, v.name, v.percentFull, v.items)
		end

		local time, temp, weather = createDataTuple()
		statsMonitor.setTextScale(1)
		local w, h = statsMonitor.getSize()
		ui.write(
			statsMonitor,
			(w / 2) - (string.len(tostring(time)) / 2),
			2,
			tostring(time),
			colors.yellow,
			colors.black
		)
		ui.write(
			statsMonitor,
			(w / 2) - (string.len(tostring(temp)) / 2),
			3,
			tostring(temp) .. "*C",
			colors.yellow,
			colors.black
		)
		ui.write(
			statsMonitor,
			(w / 2) - (string.len(tostring(weather)) / 2),
			4,
			tostring(weather),
			colors.yellow,
			colors.black
		)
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
	httpM.refreshData()
	print(httpM.getWeather())
	local p = DiscoverPeripherals()
	UpdatePeriphs()
	invManager.init(p)
	storageMonitor = monitors[1]
	statsMonitor = monitors[2]
	sleep(3)
	ResetMonitors()
	while true do
		parallel.waitForAny(Loop, ListenEvents)
		UpdatePeriphs()
		storageMonitor.clear()
	end
end

return sys

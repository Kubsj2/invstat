local inv = {}

local inventories = {}

function inv.init(devices)
	inv.refreshDevices(devices)
end

function inv.get()
	local invTable = {}
	for i, p in ipairs(inventories) do
		local periph = peripheral.wrap(p)
		local inventory = {}
		inventory.size = periph.size() * 64
		inventory.name = p
		inventory.items = inv.getInventoryItemCount(periph)
		inventory.percentFull = inv.getInventoryFillPercent(periph)
		table.insert(invTable, inventory)
	end
	return invTable
end

function inv.getInventoryItemCount(storage)
	local count = 0
	for slot, items in ipairs(storage.list()) do
		count = count + items.count
	end
	return count
end
function inv.getInventoryFillPercent(storage)
	local items = inv.getInventoryItemCount(storage)
	local size = storage.size() * 64
	local percent = (items / size) * 100
	return percent
end

function inv.refreshDevices(devices)
	for i in pairs(inventories) do
		inventories[i] = nil
	end
	print("Resetting inventory list")
	for i, p in ipairs(devices) do
		local t = peripheral.getType(p)
		if t == "create:item_vault" or t == "minecraft:barrel" or t == "minecraft:chest" then
			table.insert(inventories, p)
			print("[inventories] Added " .. p)
		end
	end
end

return inv

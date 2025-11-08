local ui = {}
function ui.drawRect(mon, x, y, w, h, color)
	local oldBG, oldTxt = mon.getBackgroundColor(), mon.getTextColor()
	mon.setBackgroundColor(color)
	mon.setTextColor(color)
	for i = y, h + y - 1 do
		mon.setCursorPos(x, i)
		mon.write(string.rep(" ", w))
	end
	mon.setBackgroundColor(oldBG)
	mon.setTextColor(oldTxt)
end

function ui.write(mon, x, y, text, color, background)
	local oldX, oldY = mon.getCursorPos()
	local oldTextColor = mon.getTextColor()
	local oldBgColor = mon.getBackgroundColor()
	mon.setCursorPos(x, y)
	mon.setTextColor(color)
	mon.setBackgroundColor(background)
	mon.write(text)
	mon.setCursorPos(oldX, oldY)
	mon.setBackgroundColor(oldBgColor)
	mon.setTextColor(oldTextColor)
end

function ui.drawButton(mon, x, y, w, h, label)
	ui.drawRect(mon, x, y, w, h, colors.green)
	ui.write(mon, (x + x + w) / 2, (y + y + h) / 2, label, colors.purple, colors.green)
end
function ui.drawPercentRect(mon, y, h, padding, label, percent, amount)
	local monW, monH = mon.getSize()
	local x = 1 + padding
	local width = monW - tonumber(padding)
	local percentRectWidth = math.floor(width * percent / 100)
	local amountX = percentRectWidth - string.len(amount) - 1
	local amountBg = colors.orange
	local amountTxt = colors.white
	if percentRectWidth < 1 then
		amountX = 1
		amountBg = colors.white
		amountTxt = colors.black
	end
	ui.drawRect(mon, x, y, width, h, colors.white)
	ui.drawRect(mon, x, y, percentRectWidth, h, colors.orange)
	mon.setCursorPos(x, y - 1)
	mon.clearLine()

	ui.write(mon, amountX, y + 1, amount, amountTxt, amountBg)
	ui.write(mon, x + 2, y - 1, label .. " - " .. string.format("%.0f", percent) .. "%", colors.lightBlue, colors.black)
end
return ui

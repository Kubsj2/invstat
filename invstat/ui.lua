local ui = {}

function ui.drawRect(mon, x, y, w ,h)
    local oldBG, oldTxt = mon.getBackgroundColor(), mon.getTextColor()
	mon.setBackgroundColor(color)
	mon.setTextColor(color)
	for i = y, h + y do
		mon.setCursorPos(x, i)
		mon.write(string.rep(" ", w))
	end
	mon.setBackgroundColor(oldBG)
	mon.setTextColor(oldTxt)
end

return ui

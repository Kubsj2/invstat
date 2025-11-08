local this = {}
local data = {}
local wmo_codes = {}
local is_night = false
function this.refreshData()
	local weatherData = http.get(
		"https://api.open-meteo.com/v1/forecast?latitude=50.90081&longitude=18.93674&current=temperature_2m,weather_code&timezone=Europe/Warsaw"
	)
	local requestTable = textutils.unserializeJSON(weatherData.readAll())
	weatherData.close()
	local wmoCodes = http.get(
		"https://gist.githubusercontent.com/stellasphere/9490c195ed2b53c707087c8c2db4ec0c/raw/76b0cb0ef0bfd8a2ec988aa54e30ecd1b483495d/descriptions.json"
	)
	local codesTable = textutils.unserializeJSON(wmoCodes.readAll())
	wmoCodes.close()

	data = requestTable
	wmo_codes = codesTable

	local time = textutils.formatTime(os.time("local"), true)
	print(time)
	local hour = string.sub(time, 1, 2)
	print(hour)
	is_night = tonumber(hour) > 20 or tonumber(hour) < 6

	print(is_night)
end

function this.getTemperature()
	local temp_deg = data["current"]["temperature_2m"]
	return temp_deg
end

function this.getWeather()
	local weather_code = data["current"]["weather_code"]
	local day_night = "chuj"
	if is_night then
		day_night = "day"
	else
		day_night = "night"
	end

	local weather = wmo_codes[tostring(weather_code)][day_night]["description"]
	return weather
end
return this

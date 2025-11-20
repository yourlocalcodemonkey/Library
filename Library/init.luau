local Library = {}

local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local TextService = game:GetService("TextService")

-- Forked from @NinjoOnline, refactored by @YourLocalCodeMonkey

--[[
---------------------------------------------------------------------
TABLE OF CONTENTS
---------------------------------------------------------------------

Ctrl+F using the category abbrivation and number to quickly find a function.
Unless stated otherwise, all utils are a function of Library - Library:UtilName(Params)

NUMBER UTILS (N)
    N1. BreakNumber                     (10000 → "10,000")
    N2. SuffixNumber                    (123456789 → "123.45M")
    N3. ParseSuffixNumber               ("123.5M" → 123500000)
    N4. NumberToRomanNumeral            (56 → "LVI")
    N5. RomanNumeralToNumber            ("LVI" → 56)

STRING UTILS (S)
    S1. FindArticle                     ("apple" → "an apple")
    S2. TruncateText                    (crop text + "…")
    S3. FilterString                    (server text filtering)

MATH UTILS (M)
    M1.  Lerp                           (number interpolation)
    M2.  Vector3Lerp                    (Vector3 interpolation)
    M3.  GetAngleBetween                (angle between vectors)
    M4.  GetRandomFloat                 (float random range)
    M5.  GetRandomInt                   (int random range)
    M6.  RoundTo                        (floor to nearest multiple)
    M7.  FahrenheitToCelsius            (rounded F° > C°)
    M8.  CelsiusToFahrenheit            (rounded C° > F°)

DATA UTILS (D)
    D1. TableEmpty                      (true if no keys)
    D2. TableLength                     (count keys)
    D3. CFrameToTable                   (position or 12-number matrix)
    D4. TableToCFrame                   ({x,y,z} or full matrix)
    D5. GenerateShortId                 (hex-only GUID)

COLOR UTILS (C)
    C1. MakeDarker                      (reduce V)
    C2. MakeLighter                     (increase V)
    C3. GetRichTextColor                (Color3 → "R,G,B")
    C4. StringToColor3                  ("R,G,B" → Color3)
    C5. GetRandomColor                  (RGB variance)
    C6. CalculateLuminance              (perceived brightness)
    C7. IsColorDark                     (brightness check)

TIME UTILS (T)
    T1. ConvertTime                     (seconds → formatted)
    T2. GetTimeAgo                      ("X minutes ago")

RANDOM / MODEL UTILS (R)
    R1. Weld                            (recursive weld to base)
    R2. GetModelMass                    (sum mass of parts)

]]

--[[
-----------------------------------------------------------------------
NBR - NUMBER UTILS
-----------------------------------------------------------------------
]]

--N1. Add commas to break up number length (example 10000 to 10,000)
function Library:BreakNumber(number: number): string
	local Formatted = number

	while true do
		local i
		Formatted, i = string.gsub(Formatted, "^(-?%d+)(%d%d%d)", "%1,%2")

		if i == 0 then
			break
		end
	end

	return Formatted
end

-- N2. Return a number (example 123456789 to 123.5M)
function Library:SuffixNumber(number: number): string
	if number < 1000 then
		return tostring(number)
	end

	local Suffixes =
		{ "K", "M", "B", "T", "Qa", "Qi", "Sx", "Sp", "Oc", "No", "Dc", "Ud", "Dd", "Td", "Qad", "Qu", "Sd", "St" }

	local i = math.floor(math.log(number, 1e3))
	local v = 10 ^ (i * 3)

	local Divided = number / v
	local Shortened = tostring(math.floor(Divided * 100) / 100) -- keep up to 2 decimals, no extra 0s

	return Shortened .. Suffixes[i]
end

-- N3. Return a suffixed number (example 123.5M to 123500000)
function Library:ParseSuffixNumber(input)
	input = string.lower(input)
	input = string.gsub(input, ",", "")
	input = string.gsub(input, "%s+", "")

	local NumberPart, SuffixPart = string.match(input, "([%d%.]+)(%a*)")
	if not NumberPart then
		return
	end

	local Number = tonumber(NumberPart)
	if not Number then
		return
	end

	local Suffixes = {
		["k"] = 1e3,
		["m"] = 1e6,
		["b"] = 1e9,
		["t"] = 1e12,
		["qa"] = 1e15,
		["qi"] = 1e18,
		["sx"] = 1e21,
		["sp"] = 1e24,
		["oc"] = 1e27,
		["no"] = 1e30,
		["dc"] = 1e33,
		["ud"] = 1e36,
		["dd"] = 1e39,
		["td"] = 1e42,
		["qad"] = 1e45,
		["qu"] = 1e48,
		["sd"] = 1e51,
		["st"] = 1e54,
	}

	local Multiplier = Suffixes[SuffixPart] or 1

	return Number * Multiplier
end

-- N4. Convert number to roman numerals (example 56 to LVI)
function Library:NumberToRomanNumeral(number: number): string
	local Numerals = {
		{ 1000, "M" },
		{ 900, "CM" },
		{ 500, "D" },
		{ 400, "CD" },
		{ 100, "C" },
		{ 90, "XC" },
		{ 50, "L" },
		{ 40, "XL" },
		{ 10, "X" },
		{ 9, "IX" },
		{ 5, "V" },
		{ 4, "IV" },
		{ 1, "I" },
	}

	local Roman = ""

	while number > 0 do
		for _, v in Numerals do
			local RomanChar = v[2]
			local Int = v[1]

			while number >= Int do
				Roman ..= RomanChar
				number -= Int
			end
		end
	end

	return Roman
end

-- N5. Convert roman numerals to number (example LVI to 56)
function Library:RomanNumeralToNumber(romanNumeral: string): number
	local Values = {
		I = 1,
		V = 5,
		X = 10,
		L = 50,
		C = 100,
		D = 500,
		M = 1000,
	}

	local Total = 0
	local PreviousValue = 0

	-- Iterate through each character in the Roman numeral string
	for i = #romanNumeral, 1, -1 do
		local Character = string.sub(romanNumeral, i, i)
		local Value = Values[Character]

		-- If the value is smaller than the previous one, subtract it (like IV = 4)
		if Value < PreviousValue then
			Total -= Value
		else
			Total += Value
		end

		PreviousValue = Value -- Update the previous value to the current one
	end

	return Total
end

--[[
-----------------------------------------------------------------------
S - STRING UTILS
-----------------------------------------------------------------------
]]

--S1. Returns "a"/"an" article for words (not perfect, but good enough)
function Library:FindArticle(text: string): string
	local Subbed = string.sub(string.split(string.lower(text), " ")[1], 1, 1)
	local Vowels = { "a", "e", "i", "o", "u" }
	local Prefix = "a"

	if table.find(Vowels, Subbed) then
		Prefix = "an"
	end

	return Prefix
end

-- S2. Truncates text to max length; adds "…" if needed.
function Library:TruncateText(text: string, length: number): string
	if string.len(text) <= length then
		return text -- Not long enough to need truncating
	end

	local String = ""
	for i = 1, string.len(text) - 3 do
		if i == length - 3 then
			break
		end

		String ..= string.sub(text, i, i)
	end

	String ..= "..."

	return String
end

-- S3. Check and return a string against the TextService filter
--Returns (true, "filteredText")  OR (false, "errorMessage")
function Library:FilterString(player: Player, text: string): (boolean, string)
	if RunService:IsClient() then
		return false, "Unable to filter text on client"
	end

	local Success, TextObject = pcall(function()
		return TextService:FilterStringAsync(text, player.UserId)
	end)
	if not Success then
		return false, "Failed to get text object for filtering"
	end

	local SecondSuccess, FilteredMessage = pcall(function()
		return TextObject:GetNonChatStringForBroadcastAsync()
	end)
	if not SecondSuccess then
		return false, "Failed to filter string " .. FilteredMessage
	end

	return true, FilteredMessage
end

--[[
-----------------------------------------------------------------------
M - MATH UTILS
-----------------------------------------------------------------------
]]

-- M1. Linear interpolation between two numbers.
function Library:Lerp(a: number, b: number, t: number): number
	return a + (b - a) * t
end

-- M2. Linear interpolation between two Vector3 values.
function Library:Vector3Lerp(a: Vector3, b: Vector3, t: number): Vector3
	return a + (b - a) * t
end

-- M3. Returns angle (radians) between two Vector3 directions.
function Library:GetAngleBetween(vectorA: Vector3, vectorB: Vector3): number
	return math.atan2(vectorA:Cross(vectorB).Magnitude, vectorA:Dot(vectorB))
end

-- M4. Returns a random float between min and max.
function Library:GetRandomFloat(min: number, max: number): number
	return min + math.random() * (max - min)
end

-- M5. Returns random integer between min and max (inclusive).
function Library:GetRandomInt(min: number, max: number): number
	return math.random(min, max)
end

-- M6. Floors to nearest multiple of 'nearest'.
function Library:RoundTo(number: number, nearest: number): number
	return math.floor(number / nearest) * nearest
end

-- M7. Convert Farenheit to Celsius (floored to whole number)
function Library:FahrenheitToCelsius(fahrenheit: number): number
	return math.floor((fahrenheit - 32) * 5 / 9)
end

-- M8. Convert Celsius to Farenheit (floored to whole number)
function Library:CelsiusToFahrenheit(celsius: number): number
	return math.floor((celsius * 9 / 5) + 32)
end

--[[
-----------------------------------------------------------------------
D - DATA UTILS
-----------------------------------------------------------------------
]]

-- D1. Returns true if the table has no keys.
function Library:TableEmpty(tab): boolean
	return next(tab) == nil
end

-- D2. Returns number of keys in a dictionary table.
function Library:TableLength(tab: { any })
	local Length = 0

	for _, _ in tab do
		Length += 1
	end

	return Length
end

-- D3. Converts a CFrame into a {x,y,z} or 12-number table. Optional rounding.
function Library:CFrameToTable(cf: CFrame, decimals: number?)
	assert(typeof(cf) == "CFrame", "Expected CFrame")

	local comps = { cf:GetComponents() }

	local function round(v)
		if not decimals then
			return v
		end
		local nearest = 1 / (10 ^ decimals)
		return Library:RoundTo(v, nearest)
	end

	-- Detect identity rotation
	if
		comps[4] == 1
		and comps[8] == 1
		and comps[12] == 1
		and comps[5] == 0
		and comps[6] == 0
		and comps[7] == 0
		and comps[9] == 0
		and comps[10] == 0
		and comps[11] == 0
	then
		return { round(comps[1]), round(comps[2]), round(comps[3]) }
	end

	-- Full 12-number matrix
	for i = 1, 12 do
		comps[i] = round(comps[i])
	end

	return comps
end

-- D4. Converts table to CFrame. Supports {x,y,z} or full 12-number matrix.
function Library:TableToCFrame(tab)
	assert(type(tab) == "table", "Expected table")

	local n = #tab
	if n == 3 then
		return CFrame.new(tab[1], tab[2], tab[3])
	elseif n == 12 then
		for i = 1, 12 do
			assert(type(tab[i]) == "number", "CFrame data must be numeric")
		end
		return CFrame.new(table.unpack(tab))
	end

	error("TableToCFrame: unsupported format (expected 3 or 12 numbers)")
end

-- D5. Returns a compact hex-only GUID (32 chars).
function Library:GenerateShortId(): string
	local guid = HttpService:GenerateGUID(false)
	return guid:gsub("[^%da-fA-F]", "") -- strip hyphens
end

--[[
-----------------------------------------------------------------------
C - COLOR UTILS
-----------------------------------------------------------------------
]]

-- C1. Darkens a Color3 by reducing its V (brightness).
function Library:MakeDarker(color: Color3, amount: number?): Color3
	local darkness = amount or 0.25
	local h, s, v = color:ToHSV()
	return Color3.fromHSV(h, s, math.clamp(v - darkness, 0, 1))
end

-- C2. Lightens a Color3 by increasing its V (brightness).
function Library:MakeLighter(color: Color3, amount: number?): Color3
	local lightness = amount or 0.25
	local h, s, v = color:ToHSV()
	return Color3.fromHSV(h, s, math.clamp(v + lightness, 0, 1))
end

-- C3. Converts a Color3 to an "R,G,B" string for RichText.
function Library:GetRichTextColor(color: Color3): string
	local r = math.floor(color.R * 255)
	local g = math.floor(color.G * 255)
	local b = math.floor(color.B * 255)
	return r .. "," .. g .. "," .. b
end

-- C4. Converts an "R,G,B" string back into Color3.
function Library:StringToColor3(str: string): Color3
	local parts = string.split(str, ",")
	assert(#parts == 3, 'StringToColor3 expects "R,G,B"')

	local r = tonumber(parts[1])
	local g = tonumber(parts[2])
	local b = tonumber(parts[3])

	assert(r and g and b, "StringToColor3: R,G,B must be valid numbers")

	return Color3.fromRGB(r, g, b)
end

-- C5. Returns a color with random RGB variation around a base.
function Library:GetRandomColor(color: Color3, variation: number): Color3
	local r = color.R * 255
	local g = color.G * 255
	local b = color.B * 255

	local rv = math.random(-variation, variation)
	local gv = math.random(-variation, variation)
	local bv = math.random(-variation, variation)

	return Color3.fromRGB(math.clamp(r + rv, 0, 255), math.clamp(g + gv, 0, 255), math.clamp(b + bv, 0, 255))
end

-- C6. Calculates perceived brightness (luminance) of a Color3
function Library:CalculateLuminance(color: Color3): number
	return 0.299 * color.R + 0.587 * color.G + 0.114 * color.B
end

-- C7. Returns true if the color is percieved as dark.
function Library:IsColorDark(color: Color3, threshold: number?): boolean
	local lum = self:CalculateLuminance(color)
	return lum < (threshold or 0.5)
end

--[[
-----------------------------------------------------------------------
T - TIME UTILS
-----------------------------------------------------------------------
]]

type TimeOptions = {
	ShowMetrics: boolean?,
	HideZeroes: boolean?,
	ClampMetrics: number?,
	ClampDays: boolean?,
	VisibleMetrics: { string }?,
}

-- T1. Converts seconds into "mm:ss" or metric format depending on options.
function Library:ConvertTime(number: number, options: TimeOptions?): string
	if number < 0 then
		return ""
	end

	local opts = (options or {}) :: TimeOptions

	local ShowMetrics = opts.ShowMetrics or false
	local HideZeroes = if opts.HideZeroes ~= nil then opts.HideZeroes else true
	local ClampMetrics = opts.ClampMetrics
	local ClampDays = opts.ClampDays
	local VisibleMetrics = opts.VisibleMetrics

	local Units = {
		d = math.floor(number / 86400),
		h = math.floor(number / 3600) % 24,
		m = math.floor(number / 60) % 60,
		s = number % 60,
	}

	-- Auto-select units for colon notation
	if not ShowMetrics and not VisibleMetrics then
		if number >= 86400 then
			VisibleMetrics = { "d", "h", "m", "s" }
		elseif number >= 3600 then
			VisibleMetrics = { "h", "m", "s" }
		else
			VisibleMetrics = { "m", "s" }
		end
	end

	VisibleMetrics = VisibleMetrics or { "d", "h", "m", "s" }

	-- ClampDays mode: show only "X Day(s)"
	if ShowMetrics and ClampDays and Units.d > 0 then
		local Label = Units.d == 1 and "Day" or "Days"
		return string.format("%d %s", Units.d, Label)
	end

	local Parts = {}

	for _, unit in VisibleMetrics do
		local Value = Units[unit]

		if ShowMetrics then
			if not HideZeroes or Value > 0 then
				table.insert(Parts, string.format("%d%s", Value, unit))
			end
		else
			table.insert(Parts, string.format("%02d", Value))
		end
	end

	-- ClampMetrics (metric mode only)
	if ShowMetrics and ClampMetrics then
		local new = {}
		for i = 1, ClampMetrics do
			if Parts[i] then
				table.insert(new, Parts[i])
			end
		end
		Parts = new
	end

	-- Remove leading zero groups for colon format
	if not ShowMetrics and HideZeroes then
		while #Parts > 1 and Parts[1] == "00" do
			table.remove(Parts, 1)
		end
	end

	return ShowMetrics and table.concat(Parts, " ") or table.concat(Parts, ":")
end

-- T2. Returns a human "X time ago" string.
function Library:GetTimeAgo(givenTime: number): string
	local diff = os.time() - givenTime

	if diff < 60 then
		return diff .. " seconds ago"
	elseif diff < 3600 then
		local m = math.floor(diff / 60)
		return m .. (m == 1 and " minute ago" or " minutes ago")
	elseif diff < 86400 then
		local h = math.floor(diff / 3600)
		return h .. (h == 1 and " hour ago" or " hours ago")
	elseif diff < 604800 then
		local d = math.floor(diff / 86400)
		return d .. (d == 1 and " day ago" or " days ago")
	else
		local w = math.floor(diff / 604800)
		return w .. (w == 1 and " week ago" or " weeks ago")
	end
end

--[[
-----------------------------------------------------------------------
R - RANDOM UTILS
-----------------------------------------------------------------------
]]

-- R1. Welds all BaseParts in a model to a root BasePart recursively.
function Library:Weld(part: BasePart | Model, base: BasePart)
	if part:IsA("BasePart") then
		local weld = Instance.new("WeldConstraint")
		weld.Part0 = base
		weld.Part1 = part
		weld.Parent = base
	else
		for _, child in part:GetChildren() do
			self:Weld(child, base)
		end
	end
end

-- R2. Returns total mass of a Model (BasePart + UnionOperation).
function Library:GetModelMass(model: Model): number
	local mass = 0

	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") or part:IsA("UnionOperation") then
			mass += part:GetMass()
		end
	end

	return mass
end

return Library

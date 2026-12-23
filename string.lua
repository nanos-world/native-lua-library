--[[ Custom String methods --]]

function string.StartsWith(str, text)
	return str:sub(1, #text) == text
end

function string.EndsWith(str, text)
	return text == "" or str:sub(-#text) == text
end

function string.Trim(str)
	return (str:match("^%s*(.-)%s*$"))
end

function string.FormatArgs(str, ...)
	str = str or ""

	for i, arg in ipairs { ... } do
		str = str:gsub("{" .. i .. "}", (tostring(arg):gsub("%%", "%%%%")))
	end

	return str
end

function string.ToTable(str)
	if (not str) then return {} end

	local tbl = {}

	for i = 1, #str do
		tbl[i] = str:sub(i, i)
	end

	return tbl
end

function string.Split(str, delimiter)
	if (not delimiter or delimiter == "") then return string.ToTable(str) end

	local result = {}
	local position = 1

	while true do
		local first, last = string.find(str, delimiter, position, true)
		if (not first) then break end

		result[#result + 1] = string.sub(str, position, first - 1)
		position = last + 1
	end

	result[#result + 1] = string.sub(str, position)

	return result
end

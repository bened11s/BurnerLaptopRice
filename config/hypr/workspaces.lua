-- ===========================================================================
--  Workspaces pro Monitor
--
--  Jeder Monitor besitzt seine eigene 10er-Gruppe (1-10, 11-20, 21-30, ...).
--  Die Zuordnung kommt aus ~/.config/hypr/monitors.lua (`workspaces = 0/10/20`),
--  sonst automatisch von links nach rechts. Damit sind Workspaces echte
--  Arbeitsflaechen des jeweiligen Monitors, statt dass Monitore als Workspaces
--  zaehlen.
--
--  Wird von hyprland.lua (bind_workspaces) und keybinds.lua (offset) geladen.
--  Schreibt zusaetzlich den Zustand fuer die Waybar nach
--  ~/.local/state/burner-rice/workspaces (Ausgang<TAB>Versatz).
-- ===========================================================================

local M = {
	list = {},
	explicit = {},
	configured = false,
}

local home = os.getenv("HOME") or ""
local state_dir = home .. "/.local/state/burner-rice"
local state_file = state_dir .. "/workspaces"

local monitors_file = home .. "/.config/hypr/monitors.lua"
local fh = io.open(monitors_file)
if fh then
	fh:close()
	local ok, list = pcall(dofile, monitors_file)
	if ok and type(list) == "table" then
		M.list, M.configured = list, true
	end
end

for _, m in ipairs(M.list) do
	if type(m) == "table" and type(m.output) == "string" and type(m.workspaces) == "number" then
		M.explicit[m.output] = m.workspaces
	end
end

local function active_monitors()
	local mons = {}
	local ok, list = pcall(hl.get_monitors)
	if ok and type(list) == "table" then
		for _, m in ipairs(list) do
			local disabled = m.disabled == true or m.enabled == false
			if m.name and not m.is_mirror and not disabled then
				mons[#mons + 1] = m
			end
		end
	end
	table.sort(mons, function(a, b)
		local pa = type(a.position) == "table" and a.position or {}
		local pb = type(b.position) == "table" and b.position or {}
		local ax = pa.x or a.x or 0
		local ay = pa.y or a.y or 0
		local bx = pb.x or b.x or 0
		local by = pb.y or b.y or 0
		if ax ~= bx then return ax < bx end
		if ay ~= by then return ay < by end
		return tostring(a.name) < tostring(b.name)
	end)
	return mons
end

local function lookup_explicit(name, desc)
	if name and M.explicit[name] then return M.explicit[name] end
	if desc then
		local key = "desc:" .. desc
		if M.explicit[key] then return M.explicit[key] end
		local want = desc:lower():gsub("^%s+", ""):gsub("%s+$", "")
		for output, offset in pairs(M.explicit) do
			local have = output:lower()
			if have:sub(1, 5) == "desc:" then have = have:sub(6) end
			have = have:gsub("^%s+", ""):gsub("%s+$", "")
			if have == want then return offset end
		end
	end
	return nil
end

-- Versatz (erster Workspace - 1) eines Monitors (Name, Monitor-Tabelle oder
-- nil fuer den fokussierten Monitor). Immer Vielfache von 10.
function M.offset(name)
	local desc
	if name ~= nil and type(name) ~= "string" then
		-- hl.get_monitors() liefert Userdata, kein Lua-Table.
		desc, name = name.description, name.name
	elseif not name then
		local mon = hl.get_active_monitor()
		if mon then
			name, desc = mon.name, mon.description
		end
	end

	local offset = lookup_explicit(name, desc)
	if offset then return offset end

	-- Mit monitors.lua gilt nur, was dort steht; ein nicht eingetragener
	-- Monitor nimmt 1-10. Nennt aber keine Regel eine Gruppe, wird wie ohne
	-- Datei nach Position von links nach rechts verteilt.
	if M.configured and next(M.explicit) ~= nil then return 0 end

	for i, m in ipairs(active_monitors()) do
		if m.name == name then return (i - 1) * 10 end
	end
	return 0
end

-- Alle aktiven Monitore mit ihrer Gruppe, sortiert nach Versatz.
function M.groups()
	local groups = {}
	for _, m in ipairs(active_monitors()) do
		groups[#groups + 1] = { output = m.name, offset = M.offset(m) }
	end
	table.sort(groups, function(a, b)
		if a.offset ~= b.offset then return a.offset < b.offset end
		return a.output < b.output
	end)
	return groups
end

local function write_state()
	os.execute("mkdir -p " .. string.format("%q", state_dir))
	local out = io.open(state_file, "w")
	if not out then return end
	for _, g in ipairs(M.groups()) do
		out:write(g.output, "\t", tostring(g.offset), "\n")
	end
	out:close()
end

-- Workspace-Regeln: jede 10er-Gruppe gehoert fest zu ihrem Monitor, der
-- erste Workspace der Gruppe ist der Standard (startet dort leer).
function M.bind_workspaces()
	for _, g in ipairs(M.groups()) do
		for i = 1, 10 do
			hl.workspace_rule({
				workspace = tostring(g.offset + i),
				monitor = g.output,
				default = (i == 1),
			})
		end
	end
	write_state()
end

return M

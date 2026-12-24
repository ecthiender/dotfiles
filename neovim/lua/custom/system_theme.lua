-- Follow the OS light/dark appearance setting, mirroring the Alacritty theme
-- switcher:
-- - macOS: `defaults read -g AppleInterfaceStyle` ("Dark" means dark mode)
-- - Linux/GNOME: org.gnome.desktop.interface color-scheme ("prefer-dark" means dark)

local M = {}

local function is_macos()
	return vim.uv.os_uname().sysname == "Darwin"
end

local function detect_command()
	if is_macos() then
		return { "defaults", "read", "-g", "AppleInterfaceStyle" }
	end
	if vim.fn.executable("gsettings") == 1 then
		return { "gsettings", "get", "org.gnome.desktop.interface", "color-scheme" }
	end
	return nil
end

local function parse_mode(result)
	if result and result.code == 0 then
		local out = vim.trim(result.stdout or "")
		if is_macos() then
			if out == "Dark" then
				return "dark"
			end
		elseif out:find("prefer-dark", 1, true) then
			return "dark"
		end
	end
	return "light"
end

local function detect_with(cmd)
	if not cmd then
		return "light"
	end
	local result = vim.system(cmd, { text = true }):wait(2000)
	return parse_mode(result)
end

local function detect()
	return detect_with(detect_command())
end

--- Start watching the OS appearance and call `on_change(mode)` initially and
--- whenever the mode changes. `mode` is either "dark" or "light".
---@param on_change fun(mode: "dark"|"light")
---@param opts? { interval?: integer }
function M.start(on_change, opts)
	opts = opts or {}
	local interval = opts.interval or 5000

	local active = true
	local cmd = detect_command()
	local current = detect_with(cmd)
	on_change(current)

	local checking = false
	local function poll()
		if checking or not cmd then
			return
		end

		checking = true
		vim.system(cmd, { text = true, timeout = 2000 }, function(result)
			vim.schedule(function()
				checking = false
				if not active then
					return
				end
				local mode = parse_mode(result)
				if mode ~= current then
					current = mode
					on_change(mode)
				end
			end)
		end)
	end

	local timer = vim.uv.new_timer()
	timer:start(interval, interval, poll)

	-- Recheck when the terminal regains focus instead of waiting for the next poll.
	local group = vim.api.nvim_create_augroup("SystemTheme", { clear = true })
	vim.api.nvim_create_autocmd("FocusGained", {
		group = group,
		callback = poll,
	})
	vim.api.nvim_create_autocmd("VimLeavePre", {
		group = group,
		callback = function()
			active = false
			timer:stop()
			timer:close()
		end,
	})
end

--- Return the current OS appearance mode ("dark" or "light").
---@return "dark"|"light"
function M.detect()
	return detect()
end

return M

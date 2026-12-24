local modes = {
	n = "NORMAL",
	i = "INSERT",
	v = "VISUAL",
	V = "V-LINE",
	["\22"] = "V-BLOCK",
	c = "COMMAND",
	R = "REPLACE",
	s = "SELECT",
	t = "TERMINAL",
}

local branch_cache = {}

local function git_branch(dir)
	local cached = branch_cache[dir]
	if cached ~= nil then
		return cached
	end
	local res = vim.system({ "git", "-C", dir, "symbolic-ref", "--short", "-q", "HEAD" }, { text = true }):wait()
	local branch = res.code == 0 and vim.trim(res.stdout) or ""
	branch_cache[dir] = branch
	return branch
end

vim.api.nvim_create_autocmd({ "BufEnter", "DirChanged", "FocusGained" }, {
	callback = function()
		branch_cache = {}
	end,
})

function _G.Statusline()
	local mode = modes[vim.fn.mode()] or vim.fn.mode()

	local dir = vim.fn.expand("%:p:h")
	if dir == "" then
		dir = vim.fn.getcwd()
	end

	local name = vim.fn.expand("%:~:.")
	if name == "" then
		name = "[No Name]"
	end
	name = name:gsub("%%", "%%%%")

	local branch = git_branch(dir)
	local left = " " .. mode .. (branch ~= "" and ("  " .. branch) or "")

	return left .. "%=" .. name .. " "
end

vim.o.statusline = "%#StatusLine#%{%v:lua.Statusline()%}"

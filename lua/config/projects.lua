-- Project-specific settings live in <config>/projects/ (~/.config/nvim/projects), which is git-ignored here and is
-- its own private repo: one Lua file per project, NAMED AFTER THE PROJECT. Override the location with
-- $NVIM_PROJECTS_DIR.
--
--   projects/tt-zkml.lua   is loaded when nvim is started inside a repository called `tt-zkml`: the name of the git
--                          root's directory, or the repository name of its `origin` remote (without .git).
--
-- A project file returns its setup function, or a table:
--   return function(ctx) ... end
--   return { setup = function(ctx) ... end,   -- ctx = { root = <git root>, name = <project name> }
--            match = { "^tt%-zkml%-.*$" } }    -- optional: more names (Lua patterns), e.g. forks and worktrees
--
-- Settings are read from the directory nvim was started in. A file whose name is the project's wins over a `match`.
local M = {}

local function repo_names(root)
  local names = { vim.fs.basename(root) }
  local out = vim.system({ "git", "-C", root, "remote", "get-url", "origin" }, { text = true }):wait()
  if out.code == 0 then
    local tail = vim.trim(out.stdout):gsub("%.git$", ""):match("[^/:]+$")
    if tail then table.insert(names, tail) end
  end
  return names
end

function M.load()
  local dir = vim.env.NVIM_PROJECTS_DIR or (vim.fn.stdpath("config") .. "/projects")
  if vim.fn.isdirectory(dir) == 0 then return end
  local cwd = vim.fn.getcwd()
  local root = vim.fs.root(cwd, ".git") or cwd
  local names = repo_names(root)

  local function run(file, name)
    local ok, spec = pcall(dofile, file)
    if not ok then return vim.notify("Project file " .. file .. ": " .. tostring(spec), vim.log.levels.ERROR) end
    local setup = type(spec) == "function" and spec or (type(spec) == "table" and spec.setup)
    if not setup then return vim.notify("Project file " .. file .. " returns no setup function", vim.log.levels.WARN) end
    vim.g.project_name = name
    local sok, err = pcall(setup, { root = root, name = name })
    if not sok then vim.notify("Project setup " .. file .. ": " .. tostring(err), vim.log.levels.ERROR) end
  end

  -- 1. the file named after the project
  for _, name in ipairs(names) do
    local file = dir .. "/" .. name .. ".lua"
    if name ~= "init" and vim.uv.fs_stat(file) then return run(file, name) end
  end

  -- 2. a file that claims the project by a `match` pattern (init.lua is never a project file)
  for _, file in ipairs(vim.fn.sort(vim.fn.glob(dir .. "/*.lua", false, true))) do
    if vim.fs.basename(file) ~= "init.lua" then
      local ok, spec = pcall(dofile, file)
      if ok and type(spec) == "table" and spec.match then
        for _, name in ipairs(names) do
          for _, pat in ipairs(spec.match) do
            if name:match(pat) then return run(file, name) end
          end
        end
      end
    end
  end
end

return M

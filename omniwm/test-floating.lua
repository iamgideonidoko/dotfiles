-- Run from the repository root: lua omniwm/test-floating.lua
local handler, options, calls, toggle
local fullscreen = {}
local wm = {
    cmd = { toggleFullscreen = function() return fullscreen end },
    keymap = { set = function(chord, callback)
        assert(chord == "Option+F")
        toggle = callback
    end },
    on = function(event, callback, opts)
        if event ~= "window.open" then return end
        handler, options = callback, opts
    end,
    dispatch = function(kind, action, id, frame)
        if kind == fullscreen then
            calls[#calls + 1] = kind
            return
        end
        assert(kind == "window" and action == "set-floating-frame" and id == "new")
        calls[#calls + 1] = frame
    end,
}
assert(loadfile("omniwm/floating.luau"))()(wm)
assert(#options.filter.bundleId == 2)
assert(options.filter.bundleId[1] == "com.apple.finder")
assert(options.filter.bundleId[2] == "org.freedownloadmanager.fdm6")

local function run(overrides, area)
    local window = { id = "new", floating = true, monitor = "external" }
    for key, value in pairs(overrides or {}) do window[key] = value end
    calls = {}
    handler({ id = "new", windows = { window }, monitors = {
        { id = "main", workingFrame = { x = 0, y = 0, width = 1440, height = 850 } },
        { id = "external", workingFrame = area or { x = -1600, y = -900, width = 1600, height = 900 } },
    } })
    return calls
end

local frame = run()[1]
assert(frame.width == 875 and frame.height == 600)
assert(frame.x == -1237.5 and frame.y == -750)
frame = run(nil, { x = 10, y = 20, width = 700, height = 500 })[1]
assert(frame.x == 10 and frame.y == 20 and frame.width == 700 and frame.height == 500)
for _, overrides in ipairs({
    { id = "other" }, { floating = false }, { fullscreen = "native" },
    { fullscreen = "omniwm" }, { minimized = true }, { scratchpad = true },
    { appHidden = true }, { monitor = "missing" },
}) do
    assert(#run(overrides) == 0)
end
assert(#run(nil, { x = 0, y = 0, width = 0, height = 500 }) == 0)
calls = {}
handler({ id = "new" })
assert(#calls == 0)
print("floating placement checks passed")

local original = { x = -800, y = 100, width = 875, height = 600 }
local working = { x = -1400, y = 30, width = 1400, height = 850 }
local window = { id = "new", floating = true, monitor = "external", frame = original }
local ctx = { windowId = "new", windows = { window }, monitors = {
    { id = "external", workingFrame = working },
} }
calls = {}
toggle(ctx)
toggle(ctx)
assert(calls[1] == working and calls[2] == original)
window.floating = false
toggle(ctx)
assert(calls[3] == fullscreen)
ctx.windowId = "unknown"
toggle(ctx)
assert(#calls == 3)
print("fullscreen routing and restore checks passed")

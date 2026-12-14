-- Omarchy's standard utility size, applied once when a selected float opens.
return function(wm)
    local restoreFrames = {}

    wm.keymap.set("Option+F", function(ctx)
        for _, window in ipairs(ctx.windows or {}) do
            if window.id == ctx.windowId then
                if window.fullscreen == "native" or window.minimized or window.appHidden then return end
                if not window.floating then
                    restoreFrames[window.id] = nil
                    wm.dispatch(wm.cmd.toggleFullscreen())
                    return
                end

                local frame = window.frame
                if not frame then return end
                for _, monitor in ipairs(ctx.monitors or {}) do
                    local area = monitor.workingFrame
                    if monitor.id == window.monitor and area and area.width > 0 and area.height > 0 then
                        local previous = restoreFrames[window.id]
                        if previous then
                            wm.dispatch("window", "set-floating-frame", window.id, previous)
                            restoreFrames[window.id] = nil
                        else
                            wm.dispatch("window", "set-floating-frame", window.id, area)
                            restoreFrames[window.id] = frame
                        end
                        return
                    end
                end
                return
            end
        end
    end, { label = "Fullscreen or Maximize Focused Window", reads = { "windows", "monitors", "frames", "details" } })

    wm.on("window.close", function(e)
        restoreFrames[e.id] = nil
    end)
    wm.on("window.update_state", function(e)
        if not e.floating then restoreFrames[e.id] = nil end
    end)

    wm.on("window.open", function(e)
        for _, window in ipairs(e.windows or {}) do
            if window.id == e.id and window.floating and not window.fullscreen
                and not window.minimized and not window.scratchpad and not window.appHidden then
                for _, monitor in ipairs(e.monitors or {}) do
                    local area = monitor.workingFrame
                    if monitor.id == window.monitor and area and area.width > 0 and area.height > 0 then
                        local width = math.min(875, area.width)
                        local height = math.min(600, area.height)
                        wm.dispatch("window", "set-floating-frame", window.id, {
                            x = area.x + (area.width - width) / 2,
                            y = area.y + (area.height - height) / 2,
                            width = width,
                            height = height,
                        })
                        return
                    end
                end
            end
        end
    end, {
        filter = { bundleId = { "com.apple.finder", "org.freedownloadmanager.fdm6" } },
        reads = { "windows", "monitors", "frames", "details" },
    })
end

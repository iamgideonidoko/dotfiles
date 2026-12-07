-- SPDX-License-Identifier: GPL-2.0-only
-- Copyright (C) 2026 OmniNull — https://github.com/OmniNull/OmniWM

local wifi = require("../lib/wifi")
local native = require("../lib/native-menu")

function render(ctx)
    local button = wifi.bar(ctx)
    button.onClick = function(current) native.open(current, "wifi") end
    button.onRightClick = ui.popout
    return button
end

function popout(ctx)
    return wifi.networksPopout(ctx)
end

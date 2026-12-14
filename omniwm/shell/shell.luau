return {
    profiles = {
        default = {
            hiddenBar = {
                enabled = true,
            },
            theme = "rose-pine",
            priority = {
                "bluetooth",
                "wifi",
                "workspaces",
                "app-menu",
                "apple-menu",
                "clock",
                "control-center",
                "omniwm",
                "hidden-bar",
                "battery-details",
                "volume",
                "notifications",
                "scratchpads",
                "system-stats",
                "media",
                "active-window",
            },
            trailing = {
                "notifications",
                "volume",
                "system-stats",
                "media",
                "bluetooth",
                "battery-details",
                "wifi",
                "control-center",
                "clock",
            },
            workspaceBar = {
                height = 28,
                position = require("./bar-position"),
                windowLevel = "floating",
            },
        },
    },
}

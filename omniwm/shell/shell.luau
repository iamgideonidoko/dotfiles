return {
    profiles = {
        default = {
            hiddenBar = {
                enabled = true,
            },
            theme = "rose-pine",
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
            },
        },
    },
}

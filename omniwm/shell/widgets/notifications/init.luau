local look = require("../lib/look")
local native = require("../lib/native-menu")

function render(ctx)
    return look.bar(ctx, {
        onClick = function(current) native.open(current, "notifications") end,
        help = "Notification Center",
        look.glyph{ name = "bell", size = look.px(ctx, "barSymbol") },
    })
end

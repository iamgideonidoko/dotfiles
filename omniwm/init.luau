-- Native controls are exported to OmniShell; programs run without app activation.
for _, control in { "wifi", "bluetooth", "notifications" } do
    local name = if control == "wifi" then "Native Wi-Fi"
        elseif control == "bluetooth" then "Native Bluetooth" else "Native Notification Center"
    local command = 'exec "$HOME/.local/bin/dotfiles-native-menu" --toggle ' .. control
    omniwm.command(name, function()
        omniwm.launch({ "/bin/sh", "-c", command }, function(result)
            if result.status ~= "exited" or result.code ~= 0 then
                local detail = string.sub(result.stderr or "", 1, 256)
                omniwm.notify(name .. " could not open. " .. detail)
            end
        end)
    end, { fromWidgets = true })
end

require("./floating")(omniwm)

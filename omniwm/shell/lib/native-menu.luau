local native = {}

function native.open(_ctx, control)
    if control == "wifi" then
        omniwm.invokeFlexCommand("Native Wi-Fi")
    elseif control == "bluetooth" then
        omniwm.invokeFlexCommand("Native Bluetooth")
    elseif control == "notifications" then
        omniwm.invokeFlexCommand("Native Notification Center")
    else
        error("Unsupported native menu control")
    end
end

return native

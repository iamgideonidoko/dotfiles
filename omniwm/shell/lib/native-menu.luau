local native = {}

function native.open(ctx, control)
    local handle, err = omniwm.open("dotfiles-native-menu://" .. control, function(result)
        ctx.state.nativeMenuError = if result.ok then nil else "Native menu helper could not be opened."
        if not result.ok then omniwm.log("Native menu: " .. tostring(result.error)) end
    end)
    if not handle then
        ctx.state.nativeMenuError = "Native menu helper could not be opened."
        omniwm.log("Native menu: " .. tostring(err))
    end
end

return native

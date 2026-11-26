hl.config({
  general = {
    gaps_in = 5,
    gaps_out = 5,
    border_size = 2,
  },
  decoration = {
    rounding = 8,
  },
})

-- Opt another application in to Omarchy's standard transparency.
-- Find its class with: hyprctl clients
-- o.transparent_window("my-app")
-- o.transparent_window("my-app", "0.9 0.85") -- Custom active/inactive opacity.

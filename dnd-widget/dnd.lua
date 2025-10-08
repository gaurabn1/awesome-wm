local naughty = require("naughty")
local gears = require("gears")
local awful = require("awful")
local wibox = require("wibox")

local dnd = {
	enabled = false,
	queued_notifications = {},
	-- Store the original notify function
	original_notify = naughty.notify,
}

-- Override naughty.notify only after everything is initialized
function dnd.init()
	-- Only override if not already done
	if naughty.notify ~= dnd.original_notify then
		return
	end

	function naughty.notify(args)
		if not args then
			return
		end

		-- Critical notifications should always show
		if args.preset and args.preset.critical then
			return dnd.original_notify(args)
		end

		if dnd.enabled then
			table.insert(dnd.queued_notifications, args)
			return nil
		end
		return dnd.original_notify(args)
	end
end

function dnd.toggle()
	dnd.enabled = not dnd.enabled

	-- Show status notification
	dnd.original_notify({
		title = "Do Not Disturb",
		text = dnd.enabled and "Enabled" or "Disabled",
		timeout = 2,
	})

	-- Show queued notifications when disabling
	if not dnd.enabled and #dnd.queued_notifications > 0 then
		for _, args in ipairs(dnd.queued_notifications) do
			dnd.original_notify(args)
		end
		dnd.queued_notifications = {}
	end

	awesome.emit_signal("dnd::updated", dnd.enabled)
end

function dnd.create_widget()
	local widget = wibox.widget.textbox()
	awesome.connect_signal("dnd::updated", function(enabled)
		widget:set_text(enabled and " 󰂛 " or " 󰂚 ")
	end)
	return widget
end

function dnd.bind_keys(modkey)
	return awful.key({ modkey, "Shift" }, "d", function()
		dnd.toggle()
	end, { description = "Toggle Do Not Disturb", group = "notifications" })
end

-- Initialize immediately
dnd.init()

return dnd

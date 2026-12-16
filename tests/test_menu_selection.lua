-- mpv --no-config --idle --load-scripts=no --script=src/uosc --script=tests/test_menu_selection.lua
local utils = require('mp.utils')

mp.register_script_message('result', function(json)
	local event = utils.parse_json(json)
	if event.type ~= 'activate' then return end
	print('Activated:', event.value)
	mp.commandv('quit', event.value == 'target' and '0' or '1')
end)

mp.observe_property('idle-active', 'bool', function(_, active)
	if not active then return end
	local menu = {
		search_style = 'palette', search_suggestion = 'ndl', selected_index = 1,
		callback = {mp.get_script_name(), 'result'},
		items = {
			{hint = 'Other', value = 'other'},
			{title = 'Needle', value = 'target'},
		},
	}
	mp.commandv('script-message-to', 'uosc', 'open-menu', (utils.format_json(menu)))
	mp.commandv('script-binding', 'uosc/menu-enter')
end)

mp.add_timeout(3, function()
	print('Missing activation callback')
	mp.commandv('quit', '1')
end)

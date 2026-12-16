-- mpv --no-config --idle --load-scripts=no --script=src/uosc --script=tests/test_menu_action.lua
local utils = require('mp.utils')

mp.register_script_message('result', function(json)
	local event = utils.parse_json(json)
	if event.type ~= 'search' then return end
	print('Search callback:', event.menu_id, event.query)
	mp.commandv('quit', event.menu_id == 'test' and event.query == 'needle' and '0' or '1')
end)

mp.observe_property('idle-active', 'bool', function(_, active)
	if not active then return end
	local menu = {
		id = 'test', search_style = 'palette', search_suggestion = 'old',
		on_search = 'callback', callback = {mp.get_script_name(), 'result'},
		items = {{title = 'Example', value = 'ignore'}},
	}
	mp.commandv('script-message-to', 'uosc', 'open-menu', (utils.format_json(menu)))
	mp.commandv('script-message-to', 'uosc', 'menu-action', 'search-query-update', 'needle', 'test')
end)

mp.add_timeout(3, function()
	print('Missing search callback')
	mp.commandv('quit', '1')
end)

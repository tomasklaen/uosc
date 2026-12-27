-- Tests menu search. Run from the repository root with: luajit tests/test_search.lua

package.path = 'src/uosc/?.lua;' .. package.path

-- Only what the tested files need from mpv and `main.lua`
mp = setmetatable({}, {__index = function() return function() return {} end end})
options = {font_bold = false}
config = {color = {match = 'MATCH'}}
fgt, bgt = 'FGT', 'BGT'
function ass_escape(str) return str end
function need_romanization() return false end
require('lib/std')
require('lib/text')
fzy = require('lib/fzy')
local Menu = require('elements/Menu')

local pass = true
local function check(name, actual, expected)
	if actual ~= expected then
		print(string.format('%s: expected "%s", got "%s"', name, tostring(expected), tostring(actual)))
		pass = false
	end
end

---Search like the menu does and return titles of the results in order.
local function search(query, items)
	local titles = {}
	for i, item in ipairs(search_items(items, lower_non_ascii(query):lower())) do titles[i] = item.title end
	return table.concat(titles, ', ')
end

for upper, lower in pairs({
	['ÀÖØÞĀĮĲĶĹŇŊŶŸŹŽ'] = 'àöøþāįĳķĺňŋŷÿźž',
	['ƏƠƯǍȘȚẠỸ'] = 'əơưǎșțạỹ',
	['ΆΈΊΌΎΏΑΡΣΫ'] = 'άέίόύώαρσϋ',
	['ЀЁЏАЯҐӀӁӘ'] = 'ѐёџаяґӏӂә',
	['ԱՖ'] = 'աֆ',
}) do
	check('lowercase', lower_non_ascii(upper), lower)
	check('already lowercase', lower_non_ascii(lower), lower)
	check('byte length', #lower_non_ascii(upper), #upper)
end
-- ASCII, letters without a same sized lowercase, symbols, other scripts, and broken utf-8
for _, str in ipairs({'Az 09', 'İẞ', '×÷', '日本語 한국어 ไทย 🙂', '\208', 'a\225\184'}) do
	check('unchanged', lower_non_ascii(str), str)
end

for query, title in pairs({
	['привет'] = 'ПРИВЕТ, МИР',
	['ПРИВЕТ'] = 'привет, мир',
	['élève'] = 'L\'ÉLÈVE',
	['λογος'] = 'ΛΟΓΟΣ ΚΑΙ ΛΟΓΟΣ'
}) do
	check('title', search(query, {{title = 'Other'}, {title = title}}), title)
end
check('hint', search('аниме', {{title = 'Other', hint = 'АНИМЕ'}, {title = 'Another'}}), 'Other')
check('no match', search('привет', {{title = 'ПОКА'}}), '')
check('ascii', search('opening', {{title = 'The OPENING'}, {title = 'Ending'}}), 'The OPENING')
check('capital letter bonus', search('b', {{title = 'fooba'}, {title = 'fooBa'}}), 'fooBa, fooba')

-- Highlights the original title at the right place
local highlighted = search_items({{title = 'Мир'}}, 'м')[1].ass_safe_title
check('highlight', highlighted, '{\\c&HMATCH&\\b0}М{\\c&HBGT&}ир')

-- Deletes whole characters after the cursor
for query, expected in pairs({['aéb'] = 'ab', ['aяb'] = 'ab', ['a日b'] = 'ab', ['a🙂b'] = 'ab', ['abc'] = 'ac', ['a'] = 'a'}) do
	local menu = setmetatable({current = {search = {query = query, cursor = 1}}, search_trigger = function() end}, {__index = Menu})
	menu:search_query_delete()
	check('delete', menu.current.search.query, expected)
end

if pass then
	print('All pass')
else
	os.exit(1)
end

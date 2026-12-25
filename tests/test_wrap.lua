-- Tests wrapping of chapter titles. Run from the repository root with: luajit tests/test_wrap.lua

package.path = 'src/uosc/?.lua;' .. package.path

-- Only what the tested files need from mpv and `main.lua`.
-- Measures every character as 0.5 of the font size, so the wrap target below is 10 characters.
local measured
mp = {
	observe_property = function() end,
	get_osd_size = function() return 1000, 1000 end,
	create_osd_overlay = function()
		return {update = function() return {x0 = 0, y0 = 0, x1 = utf8_length(measured.text) * measured.size / 2, y1 = 0} end}
	end,
}
assdraw = {ass_new = function()
	return {txt = function(_, _, _, _, text, opts) measured = {text = text, size = opts.size} end}
end}
options = {font_bold = false}
require('lib/std')
require('lib/text')

local pass = true
local function check(text, expected)
	local wrapped, line_count = wrap_text(text, {size = 1}, 10)
	local actual = wrapped:gsub('\n', '|')
	local _, breaks = expected:gsub('|', '')
	if actual ~= expected or line_count ~= breaks + 1 then
		print(string.format('"%s": expected "%s", got "%s" (%s lines)', text, expected, actual, line_count))
		pass = false
	end
end

check('', '')
check('Short', 'Short')
check('One two three four five', 'One two three|four five')
check('One\nTwo', 'One|Two')
check('One two-three', 'One two-|three')
check('Fourteen chars', 'Fourteen|chars')

-- Nowhere to wrap, and longer than twice the target
check('abcdefghijklmnopqrstuvwxyz', 'abcdefghijklmnopqrstuvwxyz')
check(
	'彼女の名前はまだ誰も知らないけれど明日になれば分かる',
	'彼女の名前はまだ誰も知らないけれど明日になれば分かる'
)
check('Url: abcdefghijklmnopqrstuvwxyz', 'Url:|abcdefghijklmnopqrstuvwxyz')
check('abcdefghijklmnopqrstuvwxyz end', 'abcdefghijklmnopqrstuvwxyz|end')
check(
	'One two abcdefghijklmnopqrstuvwxyz abcdefghijklmnopqrstuvwxyz',
	'One two|abcdefghijklmnopqrstuvwxyz|abcdefghijklmnopqrstuvwxyz'
)

-- Every line is wrapped at the opportunity closest to the target
check('One abcdefghijklmnopq two three', 'One|abcdefghijklmnopq|two three')
check('One two abcdefghi abcdefghi', 'One two|abcdefghi|abcdefghi')

if pass then
	print('All pass')
else
	os.exit(1)
end

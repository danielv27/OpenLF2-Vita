-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 OpenLF2 contributors

-- Drawing helpers for the PS Vita front end (OpenLF2 extension): screens drawn at the handheld's own 960x544,
-- TrueType text, the system's button glyphs and the hint bar along the bottom edge.
local i18n = require("base/i18n/i18n")
local ui = {}

ui.width, ui.height = 960, 544
ui.colors = {
    background = 0x0a0e1a, text = 0xf2f5fc, dim = 0x8e9ab8, faint = 0x5c6784, accent = 0x5b8cff,
    accent_soft = 0x2a3f78, warm = 0xffc857, panel = 0x121829,
}
local function rgb(color) return math.floor(color / 65536) % 256, math.floor(color / 256) % 256, color % 256 end

function ui.begin(context, color)
    local r, g, b = rgb(color or ui.colors.background)
    context.viewport(ui.width, ui.height, r, g, b)
end
function ui.fill(context, x, y, w, h, color, alpha)
    local r, g, b = rgb(color)
    context.fill(x, y, w, h, r, g, b, alpha or 255)
end
-- `y` is the top of the line; `align`: "left" (default), "center" or "right" of x.
function ui.text(context, value, x, y, size, color, align)
    context.text(value, x, y, align or "left", size, color or ui.colors.text, nil, nil, true)
end
function ui.text_width(value, size) return math.floor(i18n.width(value, size) + 0.5) end

-- Button glyphs: cross circle square triangle dpad stick (round, size 26 or 40); l r (shoulder pills); start select.
local pills = {l = {"shoulder", "L"}, r = {"shoulder", "R"}, start = {"wide", "START"}, select = {"wide", "SELECT"}}
local pill_widths = {shoulder = {[26] = 34, [40] = 52}, wide = {[26] = 62, [40] = 92}}
function ui.glyph_width(name, size)
    local pill = pills[name]
    return pill and pill_widths[pill[1]][size] or size
end
-- Draws the glyph with its top-left corner at (x, y); returns its width.
function ui.glyph(context, name, x, y, size)
    size = size or 26
    local pill = pills[name]
    context.image("mods/base/vita/" .. (pill and pill[1] or name) .. "_" .. size .. ".png", x, y, false)
    local width = ui.glyph_width(name, size)
    if pill then
        local text_size = size == 26 and (#pill[2] > 1 and 11 or 14) or (#pill[2] > 1 and 15 or 21)
        ui.text(context, pill[2], x + math.floor(width / 2), y + math.floor((size - text_size * 1.17) / 2), text_size,
            ui.colors.text, "center")
    end
    return width
end

-- The bottom bar: hints = {{glyph, label}, ...}, laid out from the right edge; `left` is an optional caption.
ui.hint_bar_top = 504
function ui.hint_bar(context, hints, left)
    local top = ui.hint_bar_top
    ui.fill(context, 0, top, ui.width, ui.height - top, 0x05070e, 230)
    ui.fill(context, 0, top, ui.width, 1, 0x2a3350)
    local x = ui.width - 28
    for index = #hints, 1, -1 do
        local glyph, label = hints[index][1], i18n.tr(hints[index][2])
        local size = 17
        x = x - ui.text_width(label, size)
        ui.text(context, label, x, top + 10, size, ui.colors.text)
        x = x - 8 - ui.glyph_width(glyph, 26)
        ui.glyph(context, glyph, x, top + 7, 26)
        x = x - 26
    end
    if left then ui.text(context, left, 28, top + 11, 15, ui.colors.faint) end
end

-- A selectable row: the highlight band and its accent edge.
function ui.row(context, x, y, w, h, selected)
    if not selected then return end
    ui.fill(context, x, y, w, h, ui.colors.accent, 46)
    ui.fill(context, x, y, 4, h, ui.colors.accent)
end

-- A left-to-right fade of `color` from `alpha` to nothing over [x0, x1], in vertical strips.
function ui.fade(context, x0, x1, y, h, color, alpha)
    local steps = 16
    local step = (x1 - x0) / steps
    for index = 0, steps - 1 do
        local a = math.floor(alpha * (1 - (index + 0.5) / steps))
        ui.fill(context, math.floor(x0 + index * step), y, math.ceil(step), h, color, a)
    end
end

-- Menu input from the Vita's buttons, the keyboard (desktop preview) and the first player's keys: fresh presses of
-- up/down/left/right (held directions repeat), confirm (cross), back (circle), alt (square), extra (triangle).
local virtual_keys = require("base/game/constants").virtual_keys
local repeat_delay, repeat_every = 12, 4
function ui.input_state() return {held = {}, frames = {}} end
function ui.read_input(state, input)
    local pad = input.gamepad or {}
    local player = input[0] or ""
    local keys = input.keys or {}
    local now = {
        up = pad.u or keys[virtual_keys.up] or player:find("u", 1, true) ~= nil,
        down = pad.d or keys[virtual_keys.down] or player:find("d", 1, true) ~= nil,
        left = pad.l or keys[virtual_keys.left] or player:find("l", 1, true) ~= nil,
        right = pad.r or keys[virtual_keys.right] or player:find("r", 1, true) ~= nil,
        confirm = pad.a or keys[virtual_keys.enter] or keys[virtual_keys.space] or player:find("c", 1, true) ~= nil,
        back = pad.b or keys[virtual_keys.backspace] or player:find("b", 1, true) ~= nil,
        alt = pad.x or player:find("f", 1, true) ~= nil,
        extra = pad.y or false,
        start = pad.s or false,
    }
    local pressed = {}
    for name, held in pairs(now) do
        held = held and true or false
        if held and not state.held[name] then
            pressed[name], state.frames[name] = true, 0
        elseif held then
            state.frames[name] = (state.frames[name] or 0) + 1
            local frames = state.frames[name]
            local direction = name == "up" or name == "down" or name == "left" or name == "right"
            if direction and frames >= repeat_delay and (frames - repeat_delay) % repeat_every == 0 then pressed[name] = true end
        end
        state.held[name] = held
    end
    return pressed, now
end
-- Ignore whatever is held now until it is released (a screen opened by a press must not see that press).
function ui.latch(state, input)
    local _, now = ui.read_input(state, input)
    for name, held in pairs(now) do if held then state.frames[name] = -1000 end end
end
return ui

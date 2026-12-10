-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 OpenLF2 contributors

-- The PS Vita front end (OpenLF2 extension): one home menu in place of the launch screen and the title, with native
-- Options and Controls pages, all drawn at 960x544 for the handheld's buttons. The flow uses it as the "launch" screen
-- when the host says `vita`.
local ui = require("base/ui/vita_ui")
local sounds = require("base/game/sounds")
local controls = require("base/ui/controls")
local options = require("base/game/options")
local constants = require("base/game/constants")
local i18n = require("base/i18n/i18n")
local home = {}
local colors = ui.colors

local entries = {
    {action = "versus", title = "VS Mode", text = "Fight the computer or your friends:\nevery fighter for themselves, or in teams."},
    {action = "stage", title = "Stage Mode", text = "Team up and clear wave after wave\nof enemies, stage by stage."},
    {action = "championship", title = "1 on 1 Championship", text = "A knockout tournament of\none-on-one fights."},
    {action = "team_championship", title = "2 on 2 Championship", text = "The knockout tournament,\nfought in pairs."},
    {action = "battle", title = "Battle Mode", text = "Two armies of soldiers clash,\neach led by its fighters."},
    {action = "demo", title = "Demo", text = "Sit back and watch\nthe computer fight."},
    {page = "controls", title = "Controls", text = "See what every button does,\nand change Attack, Jump and Defend."},
    {page = "options", title = "Options", text = "Language, picture and\ngameplay settings."},
}
local background_count = 13

-- The game's texts that name keyboard keys, with the Vita's buttons instead (the texts baked into the original's
-- pictures are repainted when the language draws TrueType text, see i18n.paint_baked).
function home.install()
    i18n.override("Press Attack", {text = "Press {cross}"})
    i18n.override("Press 'Attack' or 'Jump' to continue （按'攻擊'或'跳躍'繼續）", {text = "Press {cross} or {circle} to continue"})
    i18n.override("OK/Attack", {text = "OK {cross}"})
    i18n.override("Cancel/Jump", {text = "Back {circle}"})
    i18n.override("Defend", {text = "{square}"})
    i18n.override("and press its attack button.", {text = "and press its {cross} button."})
    i18n.swap("Press F4 or 'Attack' to exit", "Press ✕ to exit")
end

function home.create(settings)
    settings = settings or {}
    return {page = "menu", selection = 1, input = ui.input_state(), background = (settings.menu_seed or 0) % background_count + 1,
        frame = 0}
end

-- Back from a game: the menu shows again, with a new picture behind it.
function home.reenter(state)
    state.page = "menu"
    state.background = state.background % background_count + 1
    state.entered = true
end

-- Moving the cursor ticks with the shortest menu sound, a little under the others: the original's m_pass is the
-- 8.6 second stage-clear jingle, not a cursor sound.
local function play(state, name)
    if name ~= "pass" then return sounds.direct(state, name) end
    local master = require("base/game/music").master
    if master <= 0 then return end
    state.direct_sounds = state.direct_sounds or {}
    state.direct_sounds[#state.direct_sounds + 1] = {resource = sounds.menu.cancel, pan = 0,
        volume = math.max(-10000, math.floor((master - 100) * 38) - 900)}
end

-- ---------------------------------------------------------------------------------------------------------------
-- Options

local filter_names = {nearest = "Sharp pixels", linear = "Smooth", xbrz = "xBRZ"}
local option_rows = {
    {key = "language", label = "Language", choices = function(features) return options.available_languages(features) end,
        display = function(value) return value == "default" and "Original" or value:sub(1, 1):upper() .. value:sub(2) end,
        available = function(features) return features.text end},
    {key = "unlock_characters", label = "Unlock hidden characters"},
    {key = "widescreen", label = "Widescreen battles"},
    {key = "battlefield_layout", label = "Battlefield layout", choices = function() return options.battlefield_layouts end,
        display = function(value) return value == "expand" and "Expand" or "Classic" end,
        available = function(_, values) return not values.widescreen end},
    {key = "upscaling_filter", label = "Picture", choices = function(features) return options.available_filters(features) end,
        display = function(value) return filter_names[value] or value end},
    {key = "show_fps", label = "Show frame rate"},
}
local function visible_rows(features, values)
    local rows = {}
    for _, row in ipairs(option_rows) do
        if not row.available or row.available(features or {}, values) then rows[#rows + 1] = row end
    end
    return rows
end
local function change_option(state, row, step)
    local values = state.values
    if row.choices then
        local list = row.choices(state.features)
        local index = 1
        for position, value in ipairs(list) do if value == values[row.key] then index = position end end
        values[row.key] = list[(index - 1 + step) % #list + 1]
    else
        values[row.key] = not values[row.key]
    end
    play(state, "ok")
end
local function options_update(state, pressed)
    local rows = visible_rows(state.features, state.values)
    state.option = math.max(1, math.min(state.option, #rows))
    if pressed.up then state.option = (state.option - 2) % #rows + 1; play(state, "pass") end
    if pressed.down then state.option = state.option % #rows + 1; play(state, "pass") end
    local row = rows[state.option]
    if pressed.left then change_option(state, row, -1)
    elseif pressed.right or pressed.confirm then change_option(state, row, 1) end
    if pressed.back then
        -- Like the system settings, changes apply at once; leaving saves them.
        local saved, problem = options.save(state.values)
        state.message = not saved and i18n.tr("Options not saved: %s", tostring(problem)) or nil
        state.page = "menu"
        play(state, "cancel")
    end
end
local function toggle(context, x, y, on)
    ui.fill(context, x, y, 48, 24, on and colors.accent or 0x2a3046)
    ui.fill(context, on and x + 27 or x + 3, y + 3, 18, 18, on and 0xffffff or 0x8e9ab8)
end
local function options_draw(state, context)
    ui.text(context, i18n.tr("Options"), 60, 36, 34, colors.text)
    local rows = visible_rows(state.features, state.values)
    local top, height = 112, 50
    for index, row in ipairs(rows) do
        local y = top + (index - 1) * height
        local selected = index == state.option
        ui.row(context, 48, y, 864, height - 6, selected)
        ui.text(context, i18n.tr(row.label), 76, y + 11, 21, selected and colors.text or colors.dim)
        local value = state.values[row.key]
        if row.choices then
            local label = (row.display or tostring)(value)
            ui.text(context, label, 852, y + 11, 21, selected and colors.text or colors.dim, "right")
            local width = ui.text_width(label, 21)
            if selected then
                ui.text(context, "<", 852 - width - 22, y + 10, 21, colors.accent)
                ui.text(context, ">", 870, y + 10, 21, colors.accent)
            end
        else
            toggle(context, 836, y + 10, value)
        end
    end
    ui.hint_bar(context, {{"dpad", "Choose"}, {"cross", "Change"}, {"circle", "Back"}})
end

-- ---------------------------------------------------------------------------------------------------------------
-- Controls

-- Controller button numbers (the host's order) and their glyphs.
local button_glyphs = {[0] = "cross", "circle", "square", "triangle", "l", "r", "select", "start"}
local assignable = {0, 1, 2, 3, 4, 5}
local actions = {{name = "Attack", index = 1}, {name = "Jump", index = 2}, {name = "Defend", index = 3}}
local defaults = {0, 1, 2}

local function controls_enter(state)
    state.controls = controls.copy(controls.current())
    local set = state.controls.sets[1]
    if set.device == constants.input_devices.keyboard then
        set.device = constants.input_devices.controller_one
        set.buttons = {defaults[1], defaults[2], defaults[3]}
    end
    state.control_row, state.waiting = 1, nil
end
local function save_controls(state)
    local saved, problem = controls.save(state.controls)
    state.message = not saved and i18n.tr("Controls not saved: %s", tostring(problem)) or nil
end
local function assign(state, action, button)
    local buttons = state.controls.sets[1].buttons
    -- A button already used by another action swaps with it, so every action keeps a button.
    for index = 1, 3 do
        if buttons[index] == button then buttons[index] = buttons[action] end
    end
    buttons[action] = button
    save_controls(state)
end
local function controls_update(state, pressed, input)
    local rows = #actions + 1 -- the actions, then "Default buttons"
    if state.waiting then
        local pad = input.pads and input.pads[state.controls.sets[1].device] or nil
        local held = {}
        if pad then for _, button in ipairs(assignable) do if pad.buttons[button] then held[button] = true end end end
        for _, button in ipairs(assignable) do
            if held[button] and not state.waiting.held[button] then
                assign(state, state.waiting.action, button)
                state.waiting = nil
                play(state, "ok")
                ui.latch(state.input, input)
                return
            end
        end
        state.waiting.held = held
        state.waiting.frames = state.waiting.frames + 1
        -- Five seconds without a press: give up.
        if state.waiting.frames > 150 then state.waiting = nil; play(state, "cancel") end
        return
    end
    if pressed.up then state.control_row = (state.control_row - 2) % rows + 1; play(state, "pass") end
    if pressed.down then state.control_row = state.control_row % rows + 1; play(state, "pass") end
    if pressed.confirm then
        if state.control_row <= #actions then
            local held = {}
            local pad = input.pads and input.pads[state.controls.sets[1].device] or nil
            if pad then for _, button in ipairs(assignable) do if pad.buttons[button] then held[button] = true end end end
            state.waiting = {action = actions[state.control_row].index, held = held, frames = 0}
        else
            local buttons = state.controls.sets[1].buttons
            buttons[1], buttons[2], buttons[3] = defaults[1], defaults[2], defaults[3]
            save_controls(state)
        end
        play(state, "ok")
    elseif pressed.back then
        state.page = "menu"
        play(state, "cancel")
    end
end

-- One move of the special-move list: glyph names, with "+" between keys pressed together.
local move_examples = {
    {keys = {"square", "right", "cross"}, label = "Defend, forward, Attack"},
    {keys = {"square", "down", "circle"}, label = "Defend, down, Jump"},
    {keys = {"square", "up", "cross"}, label = "Defend, up, Attack"},
}
local function key_glyph(context, key, x, y, buttons)
    if key == "right" or key == "left" or key == "up" or key == "down" then
        context.image("mods/base/vita/dpad_" .. key .. "_40.png", x, y, false)
        return 40
    end
    -- An action's glyph follows the player's buttons.
    local action = key == "cross" and 1 or key == "circle" and 2 or key == "square" and 3
    local name = action and button_glyphs[buttons[action]] or key
    return ui.glyph(context, name, x, y + (ui.glyph_width(name, 40) == 40 and 0 or 0), 40)
end
local function controls_draw(state, context)
    ui.text(context, i18n.tr("Controls"), 60, 36, 34, colors.text)
    local buttons = state.controls.sets[1].buttons
    -- Left: what each button does.
    local top, height = 112, 54
    for index, action in ipairs(actions) do
        local y = top + (index - 1) * height
        local selected = index == state.control_row
        ui.row(context, 48, y, 420, height - 6, selected)
        ui.text(context, i18n.tr(action.name), 76, y + 13, 21, selected and colors.text or colors.dim)
        if state.waiting and state.waiting.action == action.index then
            ui.text(context, i18n.tr("Press a button"), 444, y + 14, 18, colors.warm, "right")
        else
            local name = button_glyphs[buttons[action.index]]
            ui.glyph(context, name, 440 - ui.glyph_width(name, 40), y + 4, 40)
        end
    end
    local reset_y = top + #actions * height
    ui.row(context, 48, reset_y, 420, height - 6, state.control_row == #actions + 1)
    ui.text(context, i18n.tr("Default buttons"), 76, reset_y + 13, 21,
        state.control_row == #actions + 1 and colors.text or colors.dim)
    -- Fixed buttons.
    local fixed = {{"dpad", "Move  (tap twice to run)"}, {"start", "Pause"}, {"select", "Fast-forward (hold)"}}
    local y = reset_y + height + 14
    for _, entry in ipairs(fixed) do
        local width = ui.glyph(context, entry[1], 76, y, 26)
        ui.text(context, i18n.tr(entry[2]), 76 + width + 14, y + 3, 17, colors.dim)
        y = y + 36
    end
    -- Right: how special moves are entered.
    ui.fill(context, 512, 112, 400, 362, colors.panel, 220)
    ui.fill(context, 512, 112, 400, 2, colors.accent)
    ui.text(context, i18n.tr("Special moves"), 536, 128, 22, colors.text)
    ui.text(context, i18n.tr("Press the buttons one after another,\nquickly. Every fighter has their own."), 536, 162, 16,
        colors.dim)
    y = 226
    for _, move in ipairs(move_examples) do
        local x = 536
        for position, key in ipairs(move.keys) do
            x = x + key_glyph(context, key, x, y, buttons)
            if position < #move.keys then ui.text(context, ">", x + 6, y + 9, 18, colors.faint); x = x + 24 end
        end
        ui.text(context, i18n.tr(move.label), 536, y + 46, 15, colors.faint)
        y = y + 80
    end
    local hints = state.waiting and {} or {{"dpad", "Choose"}, {"cross", "Change"}, {"circle", "Back"}}
    ui.hint_bar(context, hints, state.waiting and i18n.tr("Press the button to use, or wait to cancel") or nil)
end

-- ---------------------------------------------------------------------------------------------------------------
-- Menu

local function menu_update(state, pressed, context)
    if pressed.up then state.selection = (state.selection - 2) % #entries + 1; play(state, "pass") end
    if pressed.down then state.selection = state.selection % #entries + 1; play(state, "pass") end
    if pressed.confirm then
        local entry = entries[state.selection]
        play(state, "ok")
        if entry.page == "options" then
            state.page, state.option, state.values = "options", 1, options.current()
        elseif entry.page == "controls" then
            state.page = "controls"
            controls_enter(state)
        else
            context.action(entry.action)
        end
    end
end
-- A BMP resource's width and height, from its header.
local sizes = {}
local function bitmap_size(resource)
    if sizes[resource] == nil then
        local ok, bytes = pcall(engine.read_resource, resource)
        local size = false
        if ok and type(bytes) == "string" and #bytes >= 26 and bytes:sub(1, 2) == "BM" then
            local function int32(offset)
                local a, b, c, d = bytes:byte(offset + 1, offset + 4)
                local value = a + b * 256 + c * 65536 + d * 16777216
                return value >= 2147483648 and value - 4294967296 or value
            end
            size = {int32(18), math.abs(int32(22))}
        end
        sizes[resource] = size
    end
    return sizes[resource] or nil
end
local function backdrop(state, context, dim)
    ui.fill(context, 0, 0, ui.width, ui.height, 0x0d1430)
    -- The original's menu art at its own size, mirrored so its fighter looks in from the right edge.
    local resource = "pe/menu_back" .. state.background
    local size = bitmap_size(resource) or {794, 550}
    context.sprite(resource, {0, 0, size[1], math.min(size[2], ui.height)}, ui.width - size[1], 0, true, true, false,
        dim and 0x606a88 or 0xd0d8f0)
    ui.fill(context, 0, 0, 230, ui.height, colors.background, dim and 240 or 215)
    ui.fade(context, 230, 620, 0, ui.height, colors.background, dim and 240 or 215)
    if dim then ui.fill(context, 0, 0, ui.width, ui.height, colors.background, 140) end
end
local function menu_draw(state, context)
    -- The logo, without the version in its corner.
    context.sprite("pe/menu_clip", {0, 41, 434, 80}, 44, 30, true)
    context.sprite("pe/menu_clip", {434, 41, 62, 68}, 44 + 434, 30, true)
    local top, height = 140, 42
    for index, entry in ipairs(entries) do
        local y = top + (index - 1) * height
        local selected = index == state.selection
        ui.row(context, 48, y, 380, height - 4, selected)
        ui.text(context, i18n.tr(entry.title), 74, y + 8, 22, selected and colors.text or colors.dim)
        -- A gap after the game modes.
        if index == 6 then top = top + 10 end
    end
    local entry = entries[state.selection]
    local card_x, card_y, card_w, card_h = 548, 392, 380, 96
    ui.fill(context, card_x, card_y, card_w, card_h, colors.panel, 225)
    ui.fill(context, card_x, card_y, card_w, 2, colors.accent)
    ui.text(context, i18n.tr(entry.title), card_x + 20, card_y + 14, 20, colors.text)
    ui.text(context, i18n.tr(entry.text), card_x + 20, card_y + 44, 15, colors.dim)
    ui.hint_bar(context, {{"cross", "Select"}}, state.message or "Little Fighter 2  ·  OpenLF2")
end

-- ---------------------------------------------------------------------------------------------------------------

function home.update(state, input, context)
    state.frame = state.frame + 1
    state.features = input.filters or state.features or {}
    if state.entered then
        -- The press that left the last screen must not act here.
        ui.latch(state.input, input)
        state.entered = nil
    end
    local pressed = ui.read_input(state.input, input)
    if state.page == "options" then options_update(state, pressed)
    elseif state.page == "controls" then controls_update(state, pressed, input)
    else menu_update(state, pressed, context) end
    for _, sound in ipairs(sounds.flush(state)) do context.sound(sound.resource, sound.volume, sound.pan) end
end

function home.draw(state, context)
    ui.begin(context)
    backdrop(state, context, state.page ~= "menu")
    if state.page == "options" then options_draw(state, context)
    elseif state.page == "controls" then controls_draw(state, context)
    else menu_draw(state, context) end
end

function home.describe(state)
    return "vita page=" .. state.page .. " selection=" .. state.selection
end
return home

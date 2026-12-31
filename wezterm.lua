local wezterm = require('wezterm')
local config = wezterm.config_builder()

config.front_end = "OpenGL"

package.path = wezterm.config_dir .. '/?.lua;' .. package.path

-- https://wezterm.org/colorschemes/index.html
config.color_scheme = 'OneDark (base16)'

config.font = wezterm.font('Fantasque Sans Mono')
config.font_size = 11.0
-- config.window_background_opacity = 0.95

config.check_for_updates = false
config.hide_tab_bar_if_only_one_tab = true

config.animation_fps = 240
config.max_fps = 240
config.use_ime = false
config.enable_wayland = false

config.leader = { key = '\\', mods = 'ALT', timeout_milliseconds = 1000 }
config.keys = {
    {
        key = 'v',
        mods = 'LEADER',
        action = wezterm.action.SplitHorizontal { domain = 'CurrentPaneDomain' },
    },
    {
        key = 's',
        mods = 'LEADER',
        action = wezterm.action.SplitVertical { domain = 'CurrentPaneDomain' },
    },
}

local plugin_path = '@smart_splits_plugin@'
package.path = package.path .. ';' .. plugin_path .. '/plugin/?.lua;' .. plugin_path .. '/plugin/?/init.lua'
local smart_splits = dofile(plugin_path .. '/plugin/init.lua')

smart_splits.apply_to_config(config, {
    direction_keys = { 'h', 'j', 'k', 'l' },
    modifiers = {
        resize = 'CTRL|ALT',
        move = 'ALT',
    },
})

return config

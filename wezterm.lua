local Config = require('config')
local colors = require('colors.custom')

require('utils.backdrops')
   -- :set_images_dir(require('wezterm').home_dir .. '/Pictures/Wallpapers/')
   :scan_images_dir()
   :random()

-- require('events.left-status').setup()
-- require('events.right-status').setup({ date_format = '%a %H:%M:%S' })
-- require('events.tab-title').setup({
--    hide_active_tab_unseen = true,
--    unseen_icon = 'numbered_box',
--    show_progress = true,
-- })
-- require('events.new-tab-button').setup()
require('events.gui-startup').setup()

local config = Config:init()
   :append(require('config.appearance'))
   :append(require('config.bindings'))
   :append(require('config.domains'))
   :append(require('config.fonts'))
   :append(require('config.general'))
   :append(require('config.launch')).options

-- Important: Set a named color scheme so the plugin can resolve colors
config.color_scheme = 'Catppuccin Mocha'

local bar = require('wezterm').plugin.require('https://github.com/adriankarlen/bar.wezterm')
bar.apply_to_config(config, {
   position = 'bottom',
   modules = {
      workspace = {
         enabled = true,
         color = 6, -- mauve (Magenta)
      },
      leader = {
         enabled = false,
      },
      pane = {
         enabled = false,
      },
      tabs = {
         active_tab_fg = '#fab387', -- peach (string works for tabs)
         inactive_tab_fg = '#b4befe', -- lavender
      },
      username = {
         enabled = true,
         color = 5, -- lavender (Blue)
      },
      hostname = {
         enabled = false,
      },
      clock = {
         enabled = true,
         color = 7, -- sky (Cyan)
      },
      cwd = {
         enabled = true,
         color = 3, -- teal (Green)
      },
   },
})

return config

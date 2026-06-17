local Config = require('config')
local colors = require('colors.custom')

require('utils.backdrops')
   -- :set_images_dir(require('wezterm').home_dir .. '/Pictures/Wallpapers/')
   :scan_images_dir()
   :random()

-- require('events.left-status').setup()
-- require('events.right-status').setup()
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

-- Use the local version of the plugin for 100% portability and custom Git branch support
local bar = require('plugin.bar_wezterm.init')
bar.apply_to_config(config, {
   position = 'bottom',
   modules = {
      workspace = {
         enabled = true,
         color = 6, -- mauve
      },
      leader = {
         enabled = false,
      },
      pane = {
         enabled = false,
      },
      tabs = {
         active_tab_fg = 4, -- peach (ANSI index in local plugin)
         inactive_tab_fg = 6, -- lavender/mauve
      },
      username = {
         enabled = true,
         color = 5, -- lavender
      },
      git = {
         enabled = true,
         color = 4, -- peach
      },
      hostname = {
         enabled = false,
      },
      clock = {
         enabled = true,
         color = 7, -- sky
      },
      cwd = {
         enabled = true,
         color = 3, -- teal
      },
   },
})

return config

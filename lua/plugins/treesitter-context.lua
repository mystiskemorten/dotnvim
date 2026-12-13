-- Pins the enclosing function/class at the top of the window, so you know
-- where you are after jumping into the middle of a long method.
local context = require("treesitter-context")

context.setup({ max_lines = 3 })

Snacks.toggle
  .new({
    name = "Treesitter Context",
    get = context.enabled,
    set = function(enabled)
      if enabled then
        context.enable()
      else
        context.disable()
      end
    end,
  })
  :map("<leader>ut")

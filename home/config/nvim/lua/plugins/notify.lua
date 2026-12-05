return {
  "rcarriga/nvim-notify",
  opts = {
    top_down = false,
    background_colour = "#121212",
    render = "wrapped-default",
    stages = "static",
    timeout = 4000,
    max_width = 50,
    icons = {
      ERROR = "!",
      WARN = "?",
      INFO = "i",
      DEBUG = "D",
      TRACE = "T",
    },
  },
}

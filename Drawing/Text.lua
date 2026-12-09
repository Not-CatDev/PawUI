local Text = {}

function Text.Draw(terminal, options)
    assert(type(options) == "table", "options must be a table")
    assert(type(options.Pos) == "table", "Pos must be a table")
    assert(type(options.Pos[1]) == "number" and type(options.Pos[2]) == "number", "Pos must contain numeric coordinates")
    assert(options.Text ~= nil, "Text is required")

    local previousBackground = terminal.getBackgroundColor()

    terminal.setTextColor(options.TextColor or colors.white)
    terminal.setBackgroundColor(options.BackgroundColor or terminal.getBackgroundColor())

    local y = options.Pos[2]

    for line in (tostring(options.Text) .. "\n"):gmatch("(.-)\n") do
        terminal.setCursorPos(options.Pos[1], y)
        terminal.write(line)
        y = y + 1
    end

    terminal.setBackgroundColor(previousBackground)
end

return Text

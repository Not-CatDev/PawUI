local Text = {}

function Text.Draw(terminal, options)
    assert(type(options) == "table", "options must be a table")
    assert(type(options.Pos) == "table", "Pos must be a table")
    assert(
        type(options.Pos[1]) == "number" and
        type(options.Pos[2]) == "number",
        "Pos must contain numeric coordinates"
    )
    assert(options.Text ~= nil, "Text is required")

    if options.TextColor then
        terminal.setTextColor(options.TextColor)
    end

    if options.BackgroundColor then
        terminal.setBackgroundColor(options.BackgroundColor)
    end

    local y = options.Pos[2]

    for line in (tostring(options.Text) .. "\n"):gmatch("(.-)\n") do
        terminal.setCursorPos(options.Pos[1], y)
        terminal.write(line)
        y = y + 1
    end
end

return Text
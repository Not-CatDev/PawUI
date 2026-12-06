local Shape = {}

function Shape.Fill(terminal, options)
    assert(type(options) == "table", "options must be a table")
    assert(type(options.Pos) == "table", "Pos must be a table")
    assert(type(options.Size) == "table", "Size must be a table")

    local x, y = options.Pos[1], options.Pos[2]
    local width, height = options.Size[1], options.Size[2]

    assert(type(x) == "number" and type(y) == "number", "Pos must contain numeric coordinates")
    assert(type(width) == "number" and type(height) == "number", "Size must contain numeric dimensions")
    assert(width > 0 and height > 0, "Size must be greater than zero")

    local character = options.Character or " "

    assert(
        type(character) == "string" and #character == 1,
        "Character must be exactly one character"
    )

    if options.TextColor then
        terminal.setTextColor(options.TextColor)
    end

    if options.BackgroundColor then
        terminal.setBackgroundColor(options.BackgroundColor)
    end

    local row = string.rep(character, math.floor(width))

    for offset = 0, math.floor(height) - 1 do
        terminal.setCursorPos(x, y + offset)
        terminal.write(row)
    end
end

return Shape
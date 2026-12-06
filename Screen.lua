local Screen = {}

local function validateTerminal(terminal)
    assert(type(terminal) == "table", "terminal must be a table")
    assert(type(terminal.getSize) == "function", "terminal must provide getSize()")
    assert(type(terminal.setCursorPos) == "function", "terminal must provide setCursorPos()")
    assert(type(terminal.write) == "function", "terminal must provide write()")
    assert(type(terminal.clear) == "function", "terminal must provide clear()")
end

function Screen.Add(screens, name, terminal, peripheralName)
    assert(type(name) == "string" and name ~= "", "screen name must be a non-empty string")
    validateTerminal(terminal)

    local width, height = terminal.getSize()

    screens[name] = {
        Name = name,
        Terminal = terminal,
        PeripheralName = peripheralName,
        Size = { width, height }
    }
end

function Screen.Remove(screens, name)
    screens[name] = nil
end

function Screen.Get(screens, name)
    local screen = screens[name]

    assert(screen, "unknown screen: " .. tostring(name))

    return screen
end

function Screen.GetSize(screens, name)
    local screen = Screen.Get(screens, name)
    local width, height = screen.Terminal.getSize()

    screen.Size = { width, height }

    return screen.Size
end

function Screen.FindByPeripheral(screens, peripheralName)
    for name, screen in pairs(screens) do
        if screen.PeripheralName == peripheralName then
            return name
        end
    end

    return nil
end

function Screen.FindCurrent(screens)
    local current = term.current()

    for name, screen in pairs(screens) do
        if screen.Terminal == current then
            return name
        end
    end

    return nil
end

return Screen
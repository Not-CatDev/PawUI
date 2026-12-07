local Screen = require("PawUI.Screen")
local Input = require("PawUI.Input")
local Drawing = require("PawUI.Drawing")

local Runtime = {}
Runtime.__index = Runtime

function Runtime.new()
    local self = setmetatable({
        _screens = {},
        _buttons = {},
        _running = false,

        ButtonPress = nil
    }, Runtime)

    return self
end

function Runtime:AddScreen(name, terminal, peripheralName)
    Screen.Add(self._screens, name, terminal, peripheralName)
    self._buttons[name] = {}
end

function Runtime:RemoveScreen(name)
    Screen.Remove(self._screens, name)
    self._buttons[name] = nil
end

function Runtime:GetScreenSize(name)
    return Screen.GetSize(self._screens, name)
end

function Runtime:SetButtons(screenName, buttons)
    Screen.Get(self._screens, screenName)
    self._buttons[screenName] = Input.SetButtons(buttons)
end

function Runtime:Clear(screenName, backgroundColor)
    local screen = Screen.Get(self._screens, screenName)
    local terminal = screen.Terminal

    if backgroundColor then
        terminal.setBackgroundColor(backgroundColor)
    end

    terminal.clear()
end

function Runtime:DrawText(screenName, options)
    local screen = Screen.Get(self._screens, screenName)
    Drawing.Text.Draw(screen.Terminal, options)
end

function Runtime:DrawButton(screenName, options)
    local text = options.Text or "Button"
    local padding = options.Padding or 1

    text = "[ " .. text .. " ]"

    local size = { #text + padding * 2, 1 }

    local screen = Screen.Get(self._screens, screenName)
    local terminal = screen.Terminal

    local previousBackground = terminal.getBackgroundColor()

    Drawing.Shape.Fill(terminal, {
        Pos = options.Pos,
        Size = size,
        BackgroundColor = options.BackgroundColor or colors.gray
    })

    terminal.setBackgroundColor(previousBackground)

    Drawing.Text.Draw(terminal, {
        Pos = {
            options.Pos[1] + padding,
            options.Pos[2]
        },
        Text = text,
        TextColor = options.TextColor or colors.white
    })

    terminal.setBackgroundColor(previousBackground)

    return {
        Pos = options.Pos,
        Size = size
    }
end

function Runtime:Fill(screenName, options)
    local screen = Screen.Get(self._screens, screenName)
    Drawing.Shape.Fill(screen.Terminal, options)
end

local function dispatchButton(self, screenName, x, y)
    local buttons = self._buttons[screenName]

    if not buttons then
        return
    end

    local buttonName = Input.FindButton(buttons, x, y)

    if buttonName and type(self.ButtonPress) == "function" then
        self.ButtonPress(buttonName, screenName)
    end
end

local function handleEvent(self, event, p1, p2, p3)
    if event == "monitor_touch" then
        local screenName = Screen.FindByPeripheral(self._screens, p1)

        if screenName then
            dispatchButton(self, screenName, p2, p3)
        end

    elseif event == "mouse_click" then
        local screenName = Screen.FindCurrent(self._screens)

        if screenName then
            dispatchButton(self, screenName, p2, p3)
        end

    elseif event == "monitor_resize" then
        local screenName = Screen.FindByPeripheral(self._screens, p1)

        if screenName then
            Screen.GetSize(self._screens, screenName)
        end
    end
end

function Runtime:Start(onEvent)
    assert(not self._running, "runtime is already running")
    assert(
        onEvent == nil or type(onEvent) == "function",
        "onEvent must be a function or nil"
    )

    self._running = true

    while self._running do
        local event, p1, p2, p3, p4 = os.pullEventRaw()

        handleEvent(self, event, p1, p2, p3)

        if onEvent then
            onEvent(event, p1, p2, p3, p4)
        end

        if event == "terminate" then
            self._running = false
        end
    end
end

function Runtime:Stop()
    self._running = false
end

return Runtime

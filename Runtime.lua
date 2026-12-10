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
        _scheduledFunctions = {},
        _scheduledLoops = {},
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
    padding = string.rep(" ", options.Padding or 1)

    text = padding .. "[ " .. text .. " ]" .. padding

    local size = {#text, 1}

    local screen = Screen.Get(self._screens, screenName)
    local terminal = screen.Terminal

    Drawing.Text.Draw(terminal, {
        Pos = options.Pos,
        Text = text,
        TextColor = options.TextColor or colors.white,
        BackgroundColor = options.BackgroundColor
    })

    return {
        Pos = options.Pos,
        Size = size
    }
end

function Runtime:Fill(screenName, options)
    local screen = Screen.Get(self._screens, screenName)
    Drawing.Shape.Fill(screen.Terminal, options)
end

function Runtime:Schedule(fn, delay)
    assert(type(fn) == "function", "fn must be a function")
    assert(type(delay) == "number" and delay >= 0, "delay must be a non-negative number")

    local timerId = os.startTimer(delay)

    self._scheduledFunctions[timerId] = {
        fn = fn,
        dueAt = os.clock() + delay,
    }

    return timerId
end

function Runtime:CancelSchedule(timerId)
    if not self._scheduledFunctions[timerId] then
        return false
    end

    self._scheduledFunctions[timerId] = nil
    os.cancelTimer(timerId)

    return true
end

function Runtime:ScheduleLoop(fn, interval)
    assert(type(fn) == "function", "fn must be a function")
    assert(type(interval) == "number" and interval > 0, "interval must be positive")

    local loopId = {}
    local timerId

    local function execute()
        if not self._scheduledLoops[loopId] then
            return
        end

        local success, err = pcall(fn)

        if not success then
            printError(tostring(err))
        end

        if self._scheduledLoops[loopId] then
            timerId = self:Schedule(execute, interval)
            self._scheduledLoops[loopId] = timerId
        end
    end

    self._scheduledLoops[loopId] = true
    timerId = self:Schedule(execute, interval)
    self._scheduledLoops[loopId] = timerId

    return loopId
end

function Runtime:CancelLoop(loopId)
    local timerId = self._scheduledLoops[loopId]

    if not timerId then
        return false
    end

    self._scheduledLoops[loopId] = nil
    self:CancelSchedule(timerId)

    return true
end

local function rearmTimers(self)
    local pending = self._scheduledFunctions
    self._scheduledFunctions = {}

    local now = os.clock()

    for oldId, entry in pairs(pending) do
        os.cancelTimer(oldId)

        local newId = os.startTimer(math.max(0, entry.dueAt - now))
        self._scheduledFunctions[newId] = entry

        for loopId, timerId in pairs(self._scheduledLoops) do
            if timerId == oldId then
                self._scheduledLoops[loopId] = newId
            end
        end
    end
end

function Runtime:SafeCall(fn, ...)
    assert(type(fn) == "function", "fn must be a function")

    local results = table.pack(pcall(fn, ...))

    rearmTimers(self)

    return table.unpack(results, 1, results.n)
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
    elseif event == "timer" then
        local entry = self._scheduledFunctions[p1]

        if entry then
            self._scheduledFunctions[p1] = nil
            entry.fn()
        end
    end
end

function Runtime:Start(onEvent)
    assert(not self._running, "runtime is already running")
    assert(onEvent == nil or type(onEvent) == "function", "onEvent must be a function or nil")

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

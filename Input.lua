local Input = {}

local function validatePoint(point, name)
    assert(type(point) == "table", name .. " must be a table")
    assert(
        type(point[1]) == "number" and type(point[2]) == "number",
        name .. " must contain numeric coordinates"
    )
end

function Input.SetButtons(buttons)
    assert(type(buttons) == "table", "buttons must be a table")

    local validated = {}

    for name, button in pairs(buttons) do
        assert(type(name) == "string", "button names must be strings")
        assert(type(button) == "table", "button definition must be a table")

        validatePoint(button.Pos, "button Pos")
        validatePoint(button.Size, "button Size")

        assert(
            button.Size[1] > 0 and button.Size[2] > 0,
            "button dimensions must be greater than zero"
        )

        validated[name] = {
            Pos = { button.Pos[1], button.Pos[2] },
            Size = { button.Size[1], button.Size[2] }
        }
    end

    return validated
end

function Input.FindButton(buttons, x, y)
    for name, button in pairs(buttons) do
        local left = button.Pos[1]
        local top = button.Pos[2]
        local right = left + button.Size[1] - 1
        local bottom = top + button.Size[2] - 1

        if x >= left and x <= right and y >= top and y <= bottom then
            return name
        end
    end

    return nil
end

return Input
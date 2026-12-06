local Runtime = require("PawUI.Runtime")

local PawUI = {}

function PawUI.runtime()
    return Runtime.new()
end

return PawUI
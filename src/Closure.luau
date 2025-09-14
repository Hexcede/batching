--!strict
--!optimize 2
--!native

local Types = require(script.Parent.Types)

type ClosureBatch = Types.ClosureBatch

--- Creates a function which will defer the given closure if it is not already scheduled.
--- @return A `ClosureBatch`
local function Closure(closure: () -> ()): ClosureBatch
    local deferredThread

    local function IsScheduled()
        return deferredThread and coroutine.status(deferredThread) ~= "dead"
    end

    local function Cancel()
        if not IsScheduled() then
            return
        end

        task.cancel(deferredThread)
    end

    local function Schedule()
        if IsScheduled() then
            return
        end

        deferredThread = task.defer(closure)
    end

    local function Process()
        Cancel()

        closure()
    end

    local self = {
        Cancel = Cancel,
        Schedule = Schedule,
        Process = Process,

        IsScheduled = IsScheduled,
    }

    return self
end

return Closure
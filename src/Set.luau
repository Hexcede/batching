--!strict
--!optimize 2
--!native

local Types = require(script.Parent.Types)

local Closure = require(script.Parent.Closure)

type SetBatch<T> = Types.SetBatch<T>

--- Creates a function from a callback that will process all entries in the given set.
--- @return A `SetBatch<T>`
local function Set<T>(callback: (set: {[T]: true}) -> ()): SetBatch<T>
    local set = {}
    local setSize = 0

    local function clearSet()
        table.clear(set)
        setSize = 0
    end

    local closureBatch = Closure(function()
        callback(set)
        clearSet()
    end)

    local function Has(entry: T)
        return set[entry] ~= nil
    end

    local function Add(entry: T)
        if Has(entry) then
            return
        end

        setSize += 1
        set[entry] = true

        closureBatch.Schedule()
    end

    local function Remove(entry: T)
        if not Has(entry) then
            return
        end

        setSize -= 1
        set[entry] = nil

        if setSize <= 0 then
            closureBatch.Cancel()
        end
    end

    local function Clear()
        clearSet()
        closureBatch.Cancel()
    end

    local function GetSize()
        return setSize
    end

    local self = {
        Cancel = closureBatch.Cancel,
        Process = closureBatch.Process,
        Schedule = closureBatch.Schedule,
        IsScheduled = closureBatch.IsScheduled,

        Add = Add,
        Remove = Remove,
        Has = Has,

        Clear = Clear,

        GetSize = GetSize,
    }

    return self
end

return Set
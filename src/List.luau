--!strict
--!optimize 2
--!native

local Types = require(script.Parent.Types)

local Closure = require(script.Parent.Closure)

type ListBatch<T> = Types.ListBatch<T>

--- Creates a function from a callback that will process all entries in the given list.
--- The order of entries is NOT guaranteed to be the order that they were added in.
--- @return A `ListBatch<T>`
local function List<T>(callback: (list: {T}) -> ()): ListBatch<T>
    local indices = {}

    local list = {}
    local listSize = 0

    local function clearList()
        table.clear(list)
        table.clear(indices)
        listSize = 0
    end

    local closureBatch = Closure(function()
        callback(list)
        clearList()
    end)

    local function Add(entry: T)
        listSize += 1
        list[listSize] = entry

        indices[entry] = listSize

        closureBatch.Schedule()
    end

    local function RemoveIndex(index: number)
        local entry = list[index]

        if entry == nil then
            return
        end

        local lastEntry = list[listSize]

        -- Swap-pop for fast O(1) removal
        list[index] = lastEntry
        list[listSize] = nil

        indices[entry] = nil
        indices[lastEntry] = index

        listSize -= 1

        -- If the list is empty, cancel the scheduled batch
        if listSize <= 0 then
            closureBatch.Cancel()
        end

        return entry
    end

    local function Remove(entry: T)
        local index = indices[entry]

        if not index then
            return
        end

        RemoveIndex(index)
    end

    local function Clear()
        clearList()
        closureBatch.Cancel()
    end

    local function GetSize()
        return listSize
    end

    local self = {
        Cancel = closureBatch.Cancel,
        Process = closureBatch.Process,
        Schedule = closureBatch.Schedule,
        IsScheduled = closureBatch.IsScheduled,

        Add = Add,
        Remove = Remove,

        RemoveIndex = RemoveIndex,

        Clear = Clear,

        GetSize = GetSize,
    }

    return self
end

return List
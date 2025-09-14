--!strict
--!optimize 2
--!native

local Types = require(script.Parent.Types)

local Closure = require(script.Parent.Closure)

type QueueBatch<T> = Types.QueueBatch<T>

--- Creates a function from a callback that will process all entries in the passed queue.
--- The order of entries is guaranteed to be the order that they were added in.
--- @return A `QueueBatch<T>`
local function Queue<T>(callback: (queue: {T}) -> ()): QueueBatch<T>
    local queue = {}
    local queueSize = 0

    local function clearQueue()
        table.clear(queue)
        queueSize = 0
    end

    local closureBatch = Closure(function()
        callback(queue)
        clearQueue()
    end)

    local function Add(entry: T)
        -- Ensure that the entry is not nil
        if entry == nil then
            return
        end

        -- Increment the queue size & add the entry
        queueSize += 1
        queue[queueSize] = entry

        -- Schedule the batch to run
        closureBatch.Schedule()
    end

    local function RemoveIndex(index: number): T?
        local entry = queue[index]

        -- Ensure that the entry being removed is not nil
        if entry == nil then
            return
        end

        -- Remove the entry & decrement the queue size
        table.remove(queue, index)
        queueSize -= 1

        -- If the queue is empty, cancel the scheduled batch
        if queueSize <= 0 then
            closureBatch.Cancel()
        end

        return entry
    end

    local function Remove(entry: T)
        local index = table.find(queue, entry)

        if index == nil then
            return
        end

        RemoveIndex(index)
    end

    local function Clear()
        -- Clear the queue & cancel the batch
        clearQueue()

        closureBatch.Cancel()
    end

    local function GetSize()
        return queueSize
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

return Queue
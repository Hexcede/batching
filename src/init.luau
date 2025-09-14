--!strict
--!optimize 2
--!native

local Types = require(script.Types)

local Closure = require(script.Closure)

local Queue = require(script.Queue)
local List = require(script.List)
local Set = require(script.Set)

--- A batch that schedules a closure to run.
export type ClosureBatch = Types.ClosureBatch

--- A batch that schedules a queue of items to process.
export type QueueBatch<T> = Types.QueueBatch<T>

--- A batch that schedules a list of items to process (in an arbitrary order).
--- Item removals are more performant than a queue especially for large sizes.
export type ListBatch<T> = Types.ListBatch<T>

--- A batch that schedules a set of items to process.
--- Excellent performance & memory cost for insertions & deletions, but unordered.
export type SetBatch<T> = Types.SetBatch<T>

--- Various batched datatypes for doing deferred update steps.
local Batching = {
    Closure = Closure,

    Queue = Queue,
    List = List,
    Set = Set,
}

return Batching
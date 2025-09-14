--!strict

export type ClosureBatch = {
    --- Immediately cancels the batch if it is scheduled.
    Cancel: () -> (),

    --- Immediately processes the batch.
    Process: () -> (),

    --- Schedules the closure to run soon.
    Schedule: () -> (),

    --- Returns whether or not the batch is currently scheduled.
    IsScheduled: () -> boolean,
}

export type ListBatch<T> = ClosureBatch & {
    --- Adds the item to the list and schedules it to be processed.
    Add: (item: T) -> (),

    --- Removes the item from the list.
    Remove: (item: T) -> (),

    --- Removes the given item from the list by its index.
    --- @return The item that was removed, if any.
    RemoveIndex: (index: number) -> T?,

    --- Clears the scheduled list.
    Clear: () -> (),

    --- @return The size of the scheduled list.
    GetSize: () -> number,
}

export type QueueBatch<T> = ClosureBatch & {
    --- Adds the entry to the queue and schedules it to be processed.
    Add: (entry: T) -> (),

    --- Removes the given entry from the queue.
    Remove: (entry: T) -> (),

    --- Removes the given entry from the queue by its index.
    --- @return The entry that was removed, if any.
    RemoveIndex: (index: number) -> T?,

    --- Clears the scheduled queue.
    Clear: () -> (),

    --- @return The size of the scheduled queue.
    GetSize: () -> number,
}

export type SetBatch<T> = ClosureBatch & {
    --- Adds the item to the set and schedules it to be processed.
    Add: (item: T) -> (),

    --- Removes the item from the set.
    Remove: (item: T) -> (),

    --- @return Whether or not the set has the given item.
    Has: (item: T) -> boolean,

    --- Clears the scheduled set.
    Clear: () -> (),

    --- @return The size of the scheduled set.
    GetSize: () -> number,
}

return nil
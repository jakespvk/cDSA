const std = @import("std");
const ArrayList = @import("array_list.zig").ArrayList;

pub const PriorityQueue = struct {
    list: ArrayList,
    limit: usize,

    pub fn init(allocator: std.mem.Allocator, limit: usize) !PriorityQueue {
        return .{
            .list = try ArrayList.init(allocator, limit),
            .limit = limit,
        };
    }

    pub fn deinit(self: *PriorityQueue, allocator: std.mem.Allocator) void {
        self.list.deinit(allocator);
    }

    pub fn push(self: *PriorityQueue, allocator: std.mem.Allocator, item: u8) !void {
        const len = self.list.items.len;
        var index = len;
        while (index > 0 and self.list.items[index - 1] < item) {
            index -= 1;
        }

        if (len == self.limit) {
            if (index == len) return;

            // Drop the lowest-priority item first so a full queue never has to grow.
            _ = self.list.pop();
            self.list.insertAssumeCapacity(index, item);
        } else {
            try self.list.insert(allocator, index, item);
        }
    }

    pub fn peek(self: *const PriorityQueue) ?u8 {
        if (self.list.items.len == 0) return null;
        return self.list.items[0];
    }

    pub fn pop(self: *PriorityQueue) ?u8 {
        if (self.list.items.len == 0) return null;
        return try self.list.removeAtAndReturn(0);
    }
};

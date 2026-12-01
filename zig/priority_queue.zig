const std = @import("std");

const buffer_size = 4096;
const initial_capacity = 10;

pub const ArrayList = struct {
    items: []u8,
    len: usize,
    cap: usize,

    pub fn init(allocator: std.mem.Allocator, capacity: usize) !ArrayList {
        return .{
            .items = try allocator.alloc(u8, capacity),
            .len = 0,
            .cap = capacity,
        };
    }

    pub fn deinit(self: *ArrayList, allocator: std.mem.Allocator) void {
        allocator.free(self.items);
    }

    fn resize(self: *ArrayList, allocator: std.mem.Allocator) !void {
        var temp = try allocator.alloc(u8, self.cap * 2);

        for (self.items[0..self.len], 0..) |curr_item, i| {
            temp[i] = curr_item;
        }

        self.items = temp;
    }

    pub fn append(self: *ArrayList, allocator: std.mem.Allocator, item: u8) !void {
        if (self.len + 1 >= self.cap) {
            try self.resize(allocator);
        }

        self.items[self.len] = item;
        self.len += 1;
    }

    pub fn insertAssumeCapacity(self: *ArrayList, index: usize, item: u8) void {
        var i: usize = self.len;
        while (i > index) : (i -= 1) {
            self.items[i] = self.items[i - 1];
        }

        self.items[index] = item;
        self.len += 1;
    }

    pub fn insert(self: *ArrayList, allocator: std.mem.Allocator, index: usize, item: u8) !void {
        if (self.len + 1 >= self.cap) {
            try self.resize(allocator);
        }

        if (index > self.len) {
            return error.IndexGreaterThanLengthYouIdiotYouToldMeYouKnewWhatYouWereDoing;
        }

        var i: usize = self.len;
        while (i > index) : (i -= 1) {
            self.items[i] = self.items[i - 1];
        }

        self.items[index] = item;
        self.len += 1;
    }

    pub fn removeAt(self: *ArrayList, index: usize) !void {
        if (index < self.len) {
            for (self.items[index .. self.items.len - 1], index..) |_, i| {
                self.items[i] = self.items[i + 1];
            }

            self.len -= 1;
        }
    }

    pub fn removeAtAndReturn(self: *ArrayList, index: usize) !u8 {
        var ret_item: u8 = undefined;
        if (index < self.len) {
            ret_item = self.items[index];

            for (self.items[index .. self.items.len - 1], index..) |_, i| {
                self.items[i] = self.items[i + 1];
            }

            self.len -= 1;
        }

        return ret_item;
    }

    pub fn pop(self: *ArrayList) ?u8 {
        if (self.items.len == 0) {
            return null;
        }

        const ret_item = self.items[self.items.len - 1];
        self.items.len -= 1;
        return ret_item;
    }

    pub fn getByIndex(self: *ArrayList, index: usize) !u8 {
        if (index >= self.len or index < 0) {
            return error.IndexOutOfBounds;
        }

        return self.items[index];
    }

    pub fn findFirstInstanceOfItem(self: *ArrayList, item: u8) ?usize {
        for (self.items[0..self.len], 0..) |curr_item, idx| {
            if (curr_item == item) {
                return idx;
            }
        }

        return null;
    }

    pub fn findAllInstancesOfItem(self: *ArrayList, allocator: std.mem.Allocator, item: u8) ?[]usize {
        var indices: std.ArrayList(usize) = .initCapacity(allocator, 0);
        for (self.items[0..self.len], 0..) |curr_item, idx| {
            if (curr_item == item) {
                indices.append(allocator, idx);
            }
        }

        if (indices.items.len > 0) {
            return indices;
        }

        return null;
    }

    pub fn contains(self: *ArrayList, item: u8) bool {
        for (self.items[0..self.len]) |curr_item| {
            if (curr_item == item) {
                return true;
            }
        }

        return false;
    }
};

pub const PriorityQueue = struct {
    items: ArrayList,
    limit: usize,

    pub fn init(allocator: std.mem.Allocator, limit: usize) !PriorityQueue {
        return .{
            .items = try ArrayList.init(allocator, initial_capacity),
            .limit = limit,
        };
    }

    pub fn deinit(self: *PriorityQueue, allocator: std.mem.Allocator) void {
        self.items.deinit(allocator);
    }

    pub fn push(self: *PriorityQueue, allocator: std.mem.Allocator, item: u8) !void {
        const len = self.items.items.len;
        var index = len;
        while (index > 0 and self.items.items[index - 1] < item) {
            index -= 1;
        }

        if (len == self.limit) {
            if (index == len) return;

            // Drop the lowest-priority item first so a full queue never has to grow.
            _ = self.items.pop();
            self.items.insertAssumeCapacity(index, item);
        } else {
            try self.items.insert(allocator, index, item);
        }
    }

    pub fn peek(self: *const PriorityQueue) ?u8 {
        if (self.items.items.len == 0) return null;
        return self.items.items[0];
    }

    pub fn pop(self: *PriorityQueue) ?u8 {
        if (self.items.items.len == 0) return null;
        return try self.items.removeAtAndReturn(0);
    }
};

pub fn main(init: std.process.Init) !void {
    var buffer: [buffer_size]u8 = undefined;
    var fixed_buffer = std.heap.FixedBufferAllocator.init(&buffer);
    const allocator = fixed_buffer.allocator();

    var list = try std.ArrayList(u8).initCapacity(allocator, initial_capacity);
    defer list.deinit(allocator);
    try list.append(allocator, 3);

    var queue = try PriorityQueue.init(allocator, 4);
    defer queue.deinit(allocator);
    for ([_]u8{ 3, 5, 8, 1 }) |item| {
        try queue.push(allocator, item);
    }

    var stdout_buffer: [1024]u8 = undefined;
    var stdout_writer: std.Io.File.Writer = .init(.stdout(), init.io, &stdout_buffer);
    const stdout = &stdout_writer.interface;

    try stdout.writeAll("Hello, world!\n");
    try stdout.print("List item: {d}\n", .{list.items[0]});
    try stdout.print("List len: {d}\n", .{list.items.len});
    try stdout.print("Queue peek: {d}\n", .{queue.peek().?});

    try queue.push(allocator, 10);
    try stdout.writeAll("Added 10 to pq\n");
    try stdout.print("Queue peek: {d}\n", .{queue.peek().?});
    try stdout.print("PQ Pop: {d}\n", .{queue.pop().?});
    try stdout.print("PQ Pop: {d}\n", .{queue.pop().?});
    try stdout.print("PQ len: {d}, PQ cap: {d}, PQ limit: {d}\n", .{
        queue.items.items.len,
        queue.items.capacity,
        queue.limit,
    });

    try stdout.print("Array item removed: {d}\n", .{list.orderedRemove(0)});
    try stdout.print("Array list len after removal: {d}\n", .{list.items.len});
    try stdout.flush();
}

test "removing the second-to-last item shifts the last item left" {
    const allocator = std.testing.allocator;
    var list = try ArrayList.init(allocator, initial_capacity);
    defer list.deinit(allocator);

    for ([_]u8{ 3, 5, 8 }) |item| {
        try list.append(allocator, item);
    }

    try list.removeAt(1);

    try std.testing.expectEqual(@as(u8, 8), list.items[1]);
    try std.testing.expectEqual(@as(usize, 2), list.len);
}

test "a full queue keeps the highest-priority items in descending order" {
    const allocator = std.testing.allocator;
    var queue = try PriorityQueue.init(allocator, 4);
    defer queue.deinit(allocator);

    for ([_]u8{ 3, 5, 8, 1, 10, 5, 0 }) |item| {
        try queue.push(allocator, item);
    }

    try std.testing.expectEqual(@as(?u8, 10), queue.peek());
    for ([_]u8{ 10, 8, 5, 5 }) |expected| {
        try std.testing.expectEqual(@as(?u8, expected), queue.pop());
    }
    try std.testing.expectEqual(@as(?u8, null), queue.peek());
    try std.testing.expectEqual(@as(?u8, null), queue.pop());
}

test "a zero-limit queue stays empty" {
    const allocator = std.testing.allocator;
    var queue = try PriorityQueue.init(allocator, 0);
    defer queue.deinit(allocator);

    try queue.push(allocator, 255);
    try std.testing.expectEqual(@as(?u8, null), queue.pop());
}

test "allocation failure leaves the queue intact" {
    var buffer: [initial_capacity]u8 = undefined;
    var fixed_buffer = std.heap.FixedBufferAllocator.init(&buffer);
    const allocator = fixed_buffer.allocator();
    var queue = try PriorityQueue.init(allocator, initial_capacity + 1);
    defer queue.deinit(allocator);

    for (0..initial_capacity) |item| {
        try queue.push(allocator, @intCast(item));
    }
    try std.testing.expectError(error.OutOfMemory, queue.push(allocator, 255));
    for (0..initial_capacity) |index| {
        const expected: u8 = @intCast(initial_capacity - 1 - index);
        try std.testing.expectEqual(@as(?u8, expected), queue.pop());
    }
    try std.testing.expectEqual(@as(?u8, null), queue.pop());
}

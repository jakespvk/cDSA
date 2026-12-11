const std = @import("std");
const Io = std.Io;
const ArrayList = @import("array_list.zig").ArrayList;
const PriorityQueue = @import("priority_queue.zig").PriorityQueue;

const zig = @import("zig");

const buffer_size = 4096;
const initial_capacity = 10;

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
        queue.list.items.len,
        queue.list.capacity,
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

const std = @import("std");

pub const ArrayList = struct {
    items: []u8,
    len: usize,
    capacity: usize,

    pub fn init(allocator: std.mem.Allocator, capacity: usize) !ArrayList {
        return .{
            .items = try allocator.alloc(u8, capacity),
            .len = 0,
            .capacity = capacity,
        };
    }

    pub fn deinit(self: *ArrayList, allocator: std.mem.Allocator) void {
        allocator.free(self.items);
    }

    fn resize(self: *ArrayList, allocator: std.mem.Allocator) !void {
        var temp = try allocator.alloc(u8, self.capacity * 2);

        for (self.items[0..self.len], 0..) |curr_item, i| {
            temp[i] = curr_item;
        }

        self.items = temp;
    }

    pub fn append(self: *ArrayList, allocator: std.mem.Allocator, item: u8) !void {
        if (self.len + 1 >= self.capacity) {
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
        if (self.len + 1 >= self.capacity) {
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

const std = @import("std");

test "example" {
    const file = try std.fs.cwd().openFile("2025/inputs/day02.example.txt", .{});
    defer file.close();
    try std.testing.expectEqual(1227775554, try part1(file));
    try std.testing.expectEqual(4174379265, try part2(file));
}

fn part1(file: std.fs.File) !usize {
    var password: usize = 0;

    var buffer: [512]u8 = undefined;
    var reader_wrapper = file.reader(&buffer);
    const reader: *std.Io.Reader = &reader_wrapper.interface;
    while (true) {
        const first = try reader.takeDelimiter('-');
        if (first == null) break;
        const second = try reader.takeDelimiter(',');
        if (second == null) return error.ReadFailed;
        const start = try std.fmt.parseInt(usize, first.?, 10);
        const end = try std.fmt.parseInt(usize, second.?, 10);
        for (start..end + 1) |n| {
            const slice = try std.fmt.bufPrint(&buffer, "{d}", .{n});
            if (@rem(slice.len, 2) != 0) continue;
            const middle = @divExact(slice.len, 2);
            if (std.mem.eql(u8, slice[0..middle], slice[middle..])) {
                password += n;
            }
        }
    }
    return password;
}

fn cmpStart(_: void, v1: @Vector(2, usize), v2: @Vector(2, usize)) bool {
    return v1[0] < v2[0];
}

fn findRange(context: usize, item: @Vector(2, usize)) std.math.Order {
    if (context < item[0]) {
        return .lt;
    } else if (context > item[1]) {
        return .gt;
    } else {
        return .eq;
    }
}

fn isRepeatedAtLeastTwice(slice: []const u8) bool {
    const len = slice.len;
    if (len < 2) return false;

    // Try all possible block lengths up to half the total length.
    // A valid block length must divide the total length and repeat at least twice.
    var block_len: usize = 1;
    while (block_len * 2 <= len) : (block_len += 1) {
        if (@rem(len, block_len) != 0) continue;

        const reps = len / block_len;
        if (reps < 2) continue;

        const block = slice[0..block_len];
        var ok = true;
        var i: usize = block_len;
        while (i < len) : (i += block_len) {
            if (!std.mem.eql(u8, block, slice[i .. i + block_len])) {
                ok = false;
                break;
            }
        }

        if (ok) return true;
    }

    return false;
}

fn part2(file: std.fs.File) !usize {
    var password: usize = 0;

    var buffer: [512]u8 = undefined;
    var reader_wrapper = file.reader(&buffer);
    const reader: *std.Io.Reader = &reader_wrapper.interface;

    while (true) {
        const first = try reader.takeDelimiter('-');
        if (first == null) break;
        const second = try reader.takeDelimiter(',');
        if (second == null) return error.ReadFailed;

        const start = try std.fmt.parseInt(usize, first.?, 10);
        const end = try std.fmt.parseInt(usize, second.?, 10);

        for (start..end + 1) |n| {
            const slice = try std.fmt.bufPrint(&buffer, "{d}", .{n});
            if (isRepeatedAtLeastTwice(slice)) {
                password += n;
            }
        }
    }

    return password;
}

pub fn main() !void {
    var result: usize = undefined;
    var args = std.process.args();
    _ = args.skip();
    if (args.next()) |arg| {
        if (std.mem.eql(u8, arg, "1")) {
            result = try part1(std.fs.File.stdin());
        } else if (std.mem.eql(u8, arg, "2")) {
            result = try part2(std.fs.File.stdin());
        }
    } else {
        result = try part1(std.fs.File.stdin());
    }
    std.debug.print("{}\n", .{result});
}

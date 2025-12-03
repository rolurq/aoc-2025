const std = @import("std");

test "example" {
    const file = try std.fs.cwd().openFile("2025/inputs/day03.example.txt", .{});
    defer file.close();
    try std.testing.expectEqual(357, try part1(file));
    try std.testing.expectEqual(3121910778619, try part2(file));
}

fn part1(file: std.fs.File) !usize {
    var joltage: usize = 0;

    var buffer: [512]u8 = undefined;
    var reader_wrapper = file.reader(&buffer);
    const reader: *std.Io.Reader = &reader_wrapper.interface;
    while (reader.takeDelimiter('\n')) |maybe_line| {
        if (maybe_line == null) break; // EOF with no more data
        const line = maybe_line.?;
        var first: u8 = 0;
        var index: usize = undefined;
        for (0..line.len - 1) |i| {
            const d = line[i];
            if (d > first) {
                first = d;
                index = i;
            }
        }
        var second: u8 = 0;
        for (line[index + 1 ..]) |c| {
            second = @max(second, c);
        }
        joltage += try std.fmt.parseInt(usize, &[_]u8{ first, second }, 10);
    } else |err| return err;
    return joltage;
}

fn part2(file: std.fs.File) !usize {
    var joltage: usize = 0;

    var buffer: [512]u8 = undefined;
    var reader_wrapper = file.reader(&buffer);
    const reader: *std.Io.Reader = &reader_wrapper.interface;
    while (reader.takeDelimiter('\n')) |maybe_line| {
        if (maybe_line == null) break; // EOF with no more data
        const line = maybe_line.?;
        var digits: [12]u8 = [_]u8{0} ** 12;
        var i: usize = 0;
        for (0..12) |x| {
            for (i..i + (line.len - (12 - x) - i) + 1) |j| {
                const d = line[j];
                if (d > digits[x]) {
                    digits[x] = d;
                    i = j + 1;
                }
            }
        }
        joltage += try std.fmt.parseInt(usize, &digits, 10);
    } else |err| return err;
    return joltage;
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
        result = try part2(std.fs.File.stdin());
    }
    std.debug.print("{}\n", .{result});
}

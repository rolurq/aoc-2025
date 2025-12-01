const std = @import("std");

test "example" {
    const file = try std.fs.cwd().openFile("2025/inputs/day01.example.txt", .{});
    defer file.close();
    try std.testing.expectEqual(3, try part1(file));
    try std.testing.expectEqual(6, try part2(file));
}

fn part1(file: std.fs.File) error{ ReadFailed, StreamTooLong }!u32 {
    var password: u32 = 0;
    var dial: i32 = 50;

    var buffer: [512]u8 = undefined;
    var reader_wrapper = file.reader(&buffer);
    const reader: *std.Io.Reader = &reader_wrapper.interface;
    while (reader.takeDelimiter('\n')) |maybe_line| {
        if (maybe_line == null) break; // EOF with no more data
        const line = maybe_line.?;
        const rotation = std.fmt.parseInt(i32, line[1..], 10) catch return error.ReadFailed;
        switch (line[0]) {
            'L' => dial -= rotation,
            'R' => dial += rotation,
            else => return error.ReadFailed,
        }
        dial = @rem(dial, 100);
        if (dial == 0) password += 1;
    } else |err| return err;
    return password;
}

fn part2(file: std.fs.File) error{ ReadFailed, StreamTooLong }!u32 {
    var password: u32 = 0;
    var dial: i32 = 50;

    var buffer: [512]u8 = undefined;
    var reader_wrapper = file.reader(&buffer);
    const reader: *std.Io.Reader = &reader_wrapper.interface;
    while (reader.takeDelimiter('\n')) |maybe_line| {
        if (maybe_line == null) break; // EOF with no more data
        const line = maybe_line.?;
        const rotation = std.fmt.parseInt(i32, line[1..], 10) catch return error.ReadFailed;
        switch (line[0]) {
            'L' => {
                password += @divTrunc(@abs(dial - rotation), 100) + @intFromBool(dial != 0 and dial <= rotation);
                dial = @mod(dial - rotation, 100);
            },
            'R' => {
                password += @intCast(@divTrunc(dial + rotation, 100));
                dial = @mod(dial + rotation, 100);
            },
            else => return error.ReadFailed,
        }
    } else |err| return err;
    return password;
}

pub fn main() !void {
    var result: u32 = undefined;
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

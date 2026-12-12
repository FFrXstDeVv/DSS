const std = @import("std");

pub const Paths = struct {
    allocator: std.mem.Allocator,
    state_dir: []const u8,
    logs_dir: []const u8,
    current_log: []const u8,
    previous_log: []const u8,

    pub fn init(
        allocator: std.mem.Allocator,
        environ: *std.process.Environ.Map,
    ) !Paths {
        const state_base = environ.get("XDG_STATE_HOME") orelse blk: {
            const home = environ.get("HOME") orelse
                return error.HomeNotFound;

            break :blk try std.fs.path.join(
                allocator,
                &.{ home, ".local", "state" },
            );
        };

        const state_dir = try std.fs.path.join(
            allocator,
            &.{ state_base, "dss" },
        );

        const logs_dir = try std.fs.path.join(
            allocator,
            &.{ state_dir, "logs" },
        );

        const current_log = try std.fs.path.join(
            allocator,
            &.{ logs_dir, "current.log" },
        );

        const previous_log = try std.fs.path.join(
            allocator,
            &.{ logs_dir, "previous.log" },
        );

        return .{
            .allocator = allocator,
            .state_dir = state_dir,
            .logs_dir = logs_dir,
            .current_log = current_log,
            .previous_log = previous_log,
        };
    }
};

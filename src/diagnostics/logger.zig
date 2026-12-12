const std = @import("std");
const diagnostic = @import("diagnostic.zig");
const code = @import("code.zig");
const paths_mod = @import("paths.zig");

pub const Logger = struct {
    io: std.Io,
    paths: paths_mod.Paths,
    file: ?std.Io.File = null,
    next_event_id: u64 = 1,

    pub fn init(io: std.Io, paths: paths_mod.Paths) Logger {
        var logger = Logger{
            .io = io,
            .paths = paths,
        };

        logger.open() catch |err| {
            std.debug.print(
                "DSS LOGGER: initialization failed: {s}\n",
                .{@errorName(err)},
            );
        };

        return logger;
    }

    fn open(self: *Logger) anyerror!void {
        _ = try std.Io.Dir.createDirPathStatus(
            .cwd(),
            self.io,
            self.paths.logs_dir,
            .default_dir,
        );

        // Rotate the previous session.
        std.Io.Dir.renameAbsolute(
            self.paths.current_log,
            self.paths.previous_log,
            self.io,
        ) catch |err| {
            if (err != error.FileNotFound) return err;
        };

        self.file = try std.Io.Dir.createFileAbsolute(
            self.io,
            self.paths.current_log,
            .{},
        );
    }

    pub fn deinit(self: *Logger) void {
        if (self.file) |file| {
            file.close(self.io);
            self.file = null;
        }
    }

    pub fn report(
        self: *Logger,
        item: diagnostic.Diagnostic,
    ) void {
        const event_id = self.next_event_id;
        self.next_event_id +%= 1;

        const timestamp = std.Io.Clock.real.now(
            self.io,
        ).toSeconds();

        if (self.file) |file| {
            var buffer: [1024]u8 = undefined;
            var writer = file.writer(self.io, &buffer);

            const write_result = writeEvent(
                &writer.interface,
                event_id,
                timestamp,
                item,
            );

            if (write_result) {
                return;
            } else |err| {
                std.debug.print(
                    "DSS LOGGER: write failed: {s}\n",
                    .{@errorName(err)},
                );

                file.close(self.io);
                self.file = null;
            }
        }

        // Fallback: never recursively call the logger.
        std.debug.print(
            "[EVENT #{d}] [{c}{d}:{s}] [{s}] {s} | timestamp={d}\n",
            .{
                event_id,
                code.prefix(item.code.subsystem),
                item.code.number,
                item.code.identifier,
                item.component,
                item.message,
                timestamp,
            },
        );
    }

    fn writeEvent(
        writer: *std.Io.Writer,
        event_id: u64,
        timestamp: i64,
        item: diagnostic.Diagnostic,
    ) std.Io.Writer.Error!void {
        try writer.print(
            "[EVENT #{d}] [{c}{d}:{s}] [{s}] {s} | timestamp={d}\n",
            .{
                event_id,
                code.prefix(item.code.subsystem),
                item.code.number,
                item.code.identifier,
                item.component,
                item.message,
                timestamp,
            },
        );

        if (item.native_code) |native_code| {
            try writer.print(
                "  NATIVE CODE: {s}\n",
                .{native_code},
            );
        }

        try writer.flush();
    }
};

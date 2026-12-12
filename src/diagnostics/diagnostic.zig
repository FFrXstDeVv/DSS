const code = @import("code.zig");

pub const Code = struct {
    subsystem: code.Subsystem,
    number: u16,
    identifier: []const u8,

    pub fn init(
        subsystem: code.Subsystem,
        number: u16,
        identifier: []const u8,
    ) error{InvalidCode}!Code {
        if (!code.isValid(number)) {
            return error.InvalidCode;
        }

        return .{
            .subsystem = subsystem,
            .number = number,
            .identifier = identifier,
        };
    }

    pub fn severity(self: Code) code.Severity {
        return code.severity(self.number) orelse unreachable;
    }
};

pub const Diagnostic = struct {
    code: Code,

    component: []const u8,
    message: []const u8,

    native_code: ?[]const u8 = null,
};

pub fn fromError(
    subsystem: code.Subsystem,
    number: u16,
    component: []const u8,
    err: anyerror,
    message: []const u8,
) error{InvalidCode}!Diagnostic {
    return .{
        .code = try Code.init(
            subsystem,
            number,
            @errorName(err),
        ),

        .component = component,
        .message = message,
    };
}

test "numeric diagnostic code" {
    const item = try fromError(
        .backend,
        201,
        "expression.evaluator",
        error.UnboundVariable,
        "Variable has no numerical binding",
    );

    try @import("std").testing.expectEqual(
        @as(u16, 201),
        item.code.number,
    );

    try @import("std").testing.expectEqualStrings(
        "UnboundVariable",
        item.code.identifier,
    );

    try @import("std").testing.expectEqual(
        code.Severity.warning,
        item.code.severity(),
    );
}

test "invalid diagnostic code" {
    try @import("std").testing.expectError(
        error.InvalidCode,
        Code.init(.backend, 999, "Invalid"),
    );
}

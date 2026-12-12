pub const Subsystem = enum {
    backend,
    visual,
    fetch,
    memory,
    system,
};

pub const Severity = enum {
    warning,
    err,
    fatal,
};

pub fn prefix(subsystem: Subsystem) u8 {
    return switch (subsystem) {
        .backend => 'B',
        .visual => 'V',
        .fetch => 'F',
        .memory => 'M',
        .system => 'S',
    };
}

pub fn band(severity: Severity) u8 {
    return switch (severity) {
        .warning => 2,
        .err => 4,
        .fatal => 5,
    };
}

pub fn isValid(number: u16) bool {
    return number >= 100 and number <= 599;
}

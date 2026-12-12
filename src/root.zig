pub const core = @import("core.zig");
pub const Matrix = @import("linear/matrix.zig").Matrix;
pub const cli_args = @import("cli/args.zig");
pub const expression = struct {
    pub const token = @import("expression/token.zig");
    pub const lexer = @import("expression/lexer.zig");
    pub const ast = @import("expression/ast.zig");
    pub const parser = @import("expression/parser.zig");
    pub const evaluator = @import("expression/evaluator.zig");
};
pub const diagnostics = struct {
    pub const code = @import("diagnostics/code.zig");
    pub const diagnostic = @import("diagnostics/diagnostic.zig");
    pub const logger = @import("diagnostics/logger.zig");
    pub const paths = @import("diagnostics/paths.zig");
};

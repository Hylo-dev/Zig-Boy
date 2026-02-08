const ray = @import("../utils/raylib_import.zig").c;

pub const Palette = struct {
    primary   : ray.Color,
    secondary : ray.Color,
    tertiary  : ray.Color,
    background: ray.Color,

    pub fn init(
        primary   : ray.Color,
        secondary : ray.Color,
        tertiary  : ray.Color,
        background: ray.Color
    
    ) Palette {
        return .{
            .primary    = primary,
            .secondary  = secondary,
            .tertiary   = tertiary,
            .background = background
        };
    }
};

pub const ColorsButton = struct {
    body  : ray.Color,
    border: ray.Color,
    render: ray.Color,

    pub fn init(
        body  : ray.Color,
        border: ray.Color
    ) ColorsButton {
        return .{
            .body   = body,
            .border = border,
            .render = body
        };
    }
};
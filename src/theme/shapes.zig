const ray = @import("../utils/raylib_import.zig").c;

pub const Shape = union(enum) {
    rectangle: ray.Rectangle,
    circle   : struct {
        center: ray.Vector2,
        radius: f32
    },
};

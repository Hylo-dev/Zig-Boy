const ray  = @import("../../utils/raylib_import.zig").c;
const Size = @import("../../theme/metrics.zig").Size;

pub const Text = struct {
    value: [:0]const u8,
    font : ray.Font,
    size : c_int,
    color: ray.Color,

    pub fn init(
        value: [:0]const u8,
        font : ray.Font,
        size : c_int,
        color: ray.Color
    ) Text {
        return .{
            .value = value,
            .font  = font,
            .size  = size,
            .color = color
        };
    }

    pub fn draw(
        self: Text,
        x   : f32,
        y   : f32
    ) Size {

        ray.DrawTextEx(
            self.font,
            self.value,
            ray.Vector2{ .x = x, .y = y },
            @floatFromInt(self.size),
            1.0,
            self.color
        );

        const textSize = ray.MeasureTextEx(
            self.font,
            self.value,
            @floatFromInt(self.size),
            1.0
        );
            
        return Size {
            .width  = textSize.x,
            .height = textSize.y
        };
    }

    pub fn measure(self: Text) Size {
        const textSize = ray.MeasureTextEx(
            self.font,
            self.value,
            @floatFromInt(self.size),
            1.0
        );

        return Size {
            .width  = textSize.x,
            .height = textSize.y
        };
    }
};

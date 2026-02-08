const ray  = @import("../../utils/raylib_import.zig").c;
const Size = @import("../../theme/metrics.zig").Size;

pub const Divider = struct {
    stroke: i16,
    color : ray.Color,

    pub fn init(
        stroke: i16,
        color : ray.Color
    ) Divider {
        return .{
            .stroke = stroke,
            .color  = color
        };
    }

    pub fn draw(
        self  : Divider,
        startX: c_int,
        endX  : c_int,
        startY: c_int,
        endY  : c_int
    ) Size {
        var width  = endX - startX;
        var height = endY - startY;

        if (width  == 0) width  = self.stroke;
        if (height == 0) height = self.stroke;

        //ray.DrawLineEx(startPos: struct_Vector2, endPos: struct_Vector2, thick: f32, color: struct_Color)

        ray.DrawLine(
            startX,
            startY,
            endX,
            endY,
            self.color
        );

        return .{
            .height = @floatFromInt(height),
            .width  = @floatFromInt(width),
        };
    }

    pub fn measure(self: Divider) Size {
        const thickness = @as(f32, @floatFromInt(self.stroke));

        return .{
            .width  = thickness,
            .height = thickness
        };
    }

};
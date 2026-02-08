
const std   = @import("std");
const ray   = @import("../utils/raylib_import.zig").c;
const Size  = @import("../theme/metrics.zig").Size;
const Text  = @import("../ui/widgets/text.zig").Text;
const Shape = @import("../theme/shapes.zig").Shape;

pub const ColorsToggle = struct {
    body  : ray.Color,
    border: ray.Color,
    render: ray.Color,

    pub fn init(
        body  : ray.Color,
        border: ray.Color
    ) ColorsToggle {
        return .{
            .body   = body,
            .border = border,
            .render = body
        };
    }
};

pub const Toggle = struct {
    shape  : Shape,
    colors : ColorsToggle,
    text   : Text,
    cursor : *u32,
    id     : u32,

    pub fn init(
        shape  : Shape,
        colors : ColorsToggle,
        text   : Text,
        cursor : *u32,
        id     : u32

    ) Toggle {
        return .{
            .shape   = shape,
            .colors  = colors,
            .text    = text,
            .cursor  = cursor,
            .id      = id
        };
    }

    pub fn draw(
        self: *Toggle,
        x   : f32,
        y   : f32
    ) Size {
        var textX: f32 = 0;
        var textY: f32 = 0;

        const textSizeVector = ray.MeasureTextEx(
            self.text.font,
            self.text.value,
            @floatFromInt(self.text.size),
            1.0
        );
        const textWidth  = textSizeVector.x;
        const textHeight = textSizeVector.y;

        switch (self.shape) {
            .rectangle => |*rect| {
                rect.x = x;
                rect.y = y;

                ray.DrawRectangleRec(rect.*, self.colors.render);
                if (self.cursor.* == self.id)
                    ray.DrawRectangleLinesEx(rect.*, 2, self.colors.border);

                textX = rect.x + (rect.width  / 2) - (textWidth  / 2);
                textY = rect.y + (rect.height / 2) - (textHeight / 2);
            },

            .circle => |*circ| {
                circ.center.x = x + (textWidth  / 2);
                circ.center.y = y + (textHeight / 2);

                ray.DrawCircleV(circ.center, circ.radius, self.colors.render);
                textX = circ.center.x - (textWidth  / 2);
                textY = circ.center.y - (textHeight / 2);
            }
        }

        _ = self.text.draw(textX, textY);

        return Size {
            .width  = if (self.shape == .rectangle) self.shape.rectangle.width
            else self.shape.circle.radius * 2,

            .height = if (self.shape == .rectangle) self.shape.rectangle.height
            else self.shape.circle.radius * 2
        };
    }

    pub fn measure(self: Toggle) Size {
        return Size {
            .width  = if (self.shape == .rectangle) self.shape.rectangle.width
            else self.shape.circle.radius * 2,

            .height = if (self.shape == .rectangle) self.shape.rectangle.height
            else self.shape.circle.radius * 2
        };
    }
};

pub const SectionBar = struct {
    items  : []const [:0]const u8,
    width  : f32,
    height : f32,
    font   : ray.Font,
    color  : ray.Color,
    cursor : *u32,

    pub fn init(
        width  : f32,
        height : f32,
        items  : []const [:0]const u8,
        font   : ray.Font,
        color  : ray.Color,
        cursor : *u32

    ) SectionBar {
        return .{
            .width   = width,
            .height  = height,
            .items   = items,
            .font    = font,
            .color   = color,
            .cursor  = cursor
        };
    }

    pub fn draw(
        self: SectionBar,
        x   : f32,
        y   : f32
    ) Size {
        var cursorX  : f32 = x;
        const centeredY: f32 = y;

        for (self.items, 0..) |item, i| {

            var toggle = Toggle.init(
                .{ .rectangle = .{ .x = x, .y = centeredY, .height = 20, .width = 80 } },
                ColorsToggle.init(ray.BLACK, ray.GREEN),
                Text.init(item, self.font, 15, ray.GREEN),
                self.cursor,
                @as(u32, @intCast(i))
            );

            _ = toggle.draw(cursorX, y);

            cursorX += toggle.measure().width + 20;
        }

        return Size{ .width = self.width, .height = self.height };
    }

    pub fn measure(self: SectionBar) Size {
        return Size{ .width = self.width, .height = self.height };
    }
};
const std  = @import("std");
const ray  = @import("../utils/raylib_import.zig").c;
const Size = @import("../theme/metrics.zig").Size;
const Text = @import("../ui/widgets/text.zig").Text;

pub const StatItem = struct {
    label: [:0]const u8,
    weight: f32,
    val: f32 = 0,
    max: f32 = 0,
};

pub const StatsBar = struct {
    items : []const StatItem,
    width : f32,
    height: f32,
    font  : ray.Font,
    color : ray.Color,

    pub fn init(
        width : f32,
        height: f32,
        items : []const StatItem,
        font  : ray.Font,
        color : ray.Color
    ) StatsBar {
        return .{
            .width  = width,
            .height = height,
            .items  = items,
            .font   = font,
            .color  = color,
        };
    }

    pub fn draw(
        self: StatsBar,
        x   : f32,
        y   : f32
    ) Size {
        var cursorX  : f32 = x;
        var centeredY: f32 = 0;

        for (self.items, 0..) |item, i| {
            const sectionWidth = self.width * item.weight;
            const endSection   = cursorX    + sectionWidth;
            var textSize: Size = .{};

            if (i == 0) {
                const titleText = Text.init(item.label, self.font, 30, self.color);

                textSize  = titleText.measure();
                centeredY = y + (textSize.height / 2);

                ray.DrawLineEx(
                    .{ .x = x, .y = centeredY},
                    .{ .x = x, .y = centeredY + 27},
                    1.5,
                    self.color
                );

                cursorX += sectionWidth - textSize.width;
                ray.DrawLineEx(
                    .{ .x = x, .y = centeredY},
                    .{ .x = cursorX, .y = centeredY},
                    1.5,
                    self.color
                );

                cursorX += 15;
                _ = titleText.draw(cursorX, y);

                cursorX += textSize.width + 15;
                continue;
            }

            ray.DrawLineEx(
                .{ .x = cursorX,    .y = centeredY },
                .{ .x = endSection, .y = centeredY },
                1.5,
                self.color
            );

            ray.DrawLineEx(
                .{ .x = endSection, .y = centeredY      },
                .{ .x = endSection, .y = centeredY + 27 },
                1.5,
                self.color
            );

            var statText = Text.init(item.label, self.font, 20, self.color);
            textSize = statText.measure();
            _ = statText.draw(cursorX, centeredY + 5);

            var buffer: [32]u8 = undefined;
            const newString = if (item.max > 0)
                std.fmt.bufPrintZ(&buffer, "{d:.0}/{d:.0}", .{item.val, item.max}) catch unreachable
            else
                std.fmt.bufPrintZ(&buffer, "{d:.0}", .{item.val}) catch unreachable;

            statText = Text.init(newString, self.font, 20, self.color);
            textSize = statText.measure();
            cursorX  = endSection - textSize.width;
            _ = statText.draw(cursorX - 5, centeredY + 5);

            cursorX += textSize.width + 10;
        }

        return Size{ .width = self.width, .height = self.height };
    }

    pub fn measure(self: StatsBar) Size {
        return Size{ .width = self.width, .height = self.height };
    }
};
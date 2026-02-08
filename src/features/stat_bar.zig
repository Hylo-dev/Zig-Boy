const std = @import("std");
const ray = @import("../utils/raylib_import.zig").c;
const Size = @import("../theme/metrics.zig").Size;

// Definizione dei dati per ogni sezione
pub const StatItem = struct {
    label: [:0]const u8, // Es: "HP", "LVL"
    weight: f32,         // Percentuale (0.0 a 1.0)

    // Opzionali: se > 0 disegna la barra di progresso
    val: f32 = 0,
    max: f32 = 0,
};

pub const StatsBar = struct {
    items: []const StatItem,
    width: f32,          // Larghezza totale disponibile (es. ScreenWidth)
    height: f32,         // Altezza della barra
    font: ray.Font,
    color: ray.Color,

    pub fn init(
        width: f32,
        height: f32,
        items: []const StatItem,
        font: ray.Font,
        color: ray.Color
    ) StatsBar {
        return .{
            .width = width,
            .height = height,
            .items = items,
            .font = font,
            .color = color,
        };
    }

    pub fn draw(self: StatsBar, x: f32, y: f32) Size {
        var cursorX: f32 = x;
        var centeredY: f32 = 0;

        for (self.items, 0..) |item, i| {
            const sectionWidth = self.width * item.weight;
            const endSection   = cursorX + sectionWidth;
            var textSize: ray.Vector2 = .{};

            if (i == 0) {
                textSize  = ray.MeasureTextEx(self.font, item.label, 25, 1);
                centeredY = y + (textSize.y / 2);

                ray.DrawLineEx(
                    .{ .x = x, .y = centeredY},
                    .{ .x = x, .y = centeredY + 27},
                    2,
                    ray.GREEN
                );

                cursorX += sectionWidth - textSize.x;
                ray.DrawLineEx(
                    .{ .x = x, .y = centeredY},
                    .{ .x = cursorX, .y = centeredY},
                    2,
                    ray.GREEN
                );

                cursorX += 15;
                ray.DrawTextEx(
                    self.font,
                    item.label,
                    .{ .x = cursorX, .y = y},
                    25,
                    2,
                    ray.GREEN
                );

                cursorX += textSize.x + 15;
                continue;
            }

            ray.DrawLineEx(
                .{ .x = cursorX, .y = centeredY},
                .{ .x = endSection, .y = centeredY},
                2,
                ray.GREEN
            );

            ray.DrawLineEx(
                .{ .x = endSection, .y = centeredY},
                .{ .x = endSection, .y = centeredY + 27},
                2,
                ray.GREEN
            );

            textSize = ray.MeasureTextEx(self.font, item.label, 15, 1);
            ray.DrawTextEx(
                self.font,
                item.label,
                .{ .x = cursorX, .y = centeredY + 5},
                20,
                1,
                ray.GREEN
            );

            var buffer: [32]u8 = undefined;
            const newString = if (item.max > 0)
                std.fmt.bufPrintZ(&buffer, "{d:.0}/{d:.0}", .{item.val, item.max}) catch unreachable
            else
                std.fmt.bufPrintZ(&buffer, "{d:.0}", .{item.val}) catch unreachable;

            textSize = ray.MeasureTextEx(self.font, newString, 20, 1);
            cursorX  = endSection - textSize.x;
            ray.DrawTextEx(
                self.font,
                newString,
                .{ .x = cursorX - 5, .y = centeredY + 5},
                20,
                1,
                ray.GREEN
            );

            cursorX += textSize.x + 10;

        }


        return Size{ .width = self.width, .height = self.height };
    }

    pub fn measure(self: StatsBar) Size {
        return Size{ .width = self.width, .height = self.height };
    }
};
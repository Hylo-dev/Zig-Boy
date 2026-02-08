const std          = @import("std");
const ray_import   = @import("utils/raylib_import.zig");
const components   = @import("utils/components_import.zig");
const header       = @import("features/stat_bar.zig");
const ray          = ray_import.c;

const time = @cImport({
    @cInclude("time.h");
});

const TimeState = struct {
    day  : u32 = 0,
    month: u32 = 0,
    year : u32 = 0,
    hour : u32 = 0,
    min  : u32 = 0,
    timer: f32 = 1.0,

    date_buf  : [32]      u8 = undefined,
    time_buf  : [32]      u8 = undefined,
    date_slice: [:0]const u8 = "",
    time_slice: [:0]const u8 = "",
};

fn handleButtonClick(ptr: *anyopaque) void {
    const state = @as(*TimeState, @ptrCast(@alignCast(ptr)));
    std.debug.print("Debug OK button, {d}\n", .{state.hour});
}


pub fn main() !void {
    ray.SetConfigFlags(ray.FLAG_WINDOW_RESIZABLE);

    ray.InitWindow(960, 544, "Vaul-Tec");
    defer ray.CloseWindow();

    ray.SetTargetFPS(60);

    const font = ray.LoadFontEx("assets/fonts/monofonto.otf", 128, null, 0);
    defer ray.UnloadFont(font);

    var state = TimeState{};

    const palette = components.Palette.init(
        ray.GREEN,
        ray.GREEN,
        ray.GREEN,
        ray.BLACK
    );

    while (!ray.WindowShouldClose()) {
        updateTime(&state);

        ray.BeginDrawing();
        defer ray.EndDrawing();

        ray.ClearBackground(ray.BLACK);

        // const header = HStack(.{
        //     .frame = Frame {
        //         .maxWidth = @floatFromInt(ray.GetScreenWidth())
        //     },
        //     .padding = Padding {
        //         .leading = 0,
        //         .bottom  = 0,
        //         .top     = 0
        //     },
        //     .distribution = .SpaceEvenly,
        //     .alignment    = .Center,
        //     .children = .{
        //         Text.init("STAT", font, 30, palette.primary),
        //         Text.init("INV", font, 30, palette.primary),
        //         Text.init("DATA", font, 30, palette.primary),
        //         Text.init("MAP", font, 30, palette.primary),
        //         Text.init("RADIO", font, 30, palette.primary)
        //
        //     }
        // });

        const statsData = &[_]header.StatItem{
            .{ .label = "STATS", .weight = 0.10 },
            .{ .label = "LVL",   .weight = 0.13, .val = 20 },
            .{ .label = "HP",    .weight = 0.22, .val = 200, .max = 200 },
            .{ .label = "AP",    .weight = 0.22, .val = 80, .max = 80 },
            .{ .label = "XP",    .weight = 0.25, .val = 10, .max = 200 },
        };

        // CREA IL COMPONENTE
        const topBar = header.StatsBar.init(
            @floatFromInt(ray.GetScreenWidth()), // Larghezza totale schermo
            60,                                  // Altezza barra (es. 60px)
            statsData,
            font,
            palette.primary
        );

        var stack = components.VStack(.{
            .distribution = .SpaceBetween,
            .alignment    = .Top,
            .frame = components.Frame {
                .maxWidth  = @floatFromInt(ray.GetScreenWidth()),
                .maxHeight = @floatFromInt(ray.GetScreenHeight())
            },
            .children = .{
                topBar,

            }
        });

        _ = stack.draw(0, 0);
    }
}

fn updateTime(state: *TimeState) void {
    state.timer += ray.GetFrameTime();

    if (state.timer >= 1.0) {
        state.timer = 0;

        var raw_time: time.time_t = time.time(null);
        const time_info = time.localtime(&raw_time);

        const new_min = @as(u32, @intCast(time_info.*.tm_min));

        if (new_min != state.min or state.year == 0) {
            state.day   = @as(u32, @intCast(time_info.*.tm_mday));
            state.month = @as(u32, @intCast(time_info.*.tm_mon + 1));
            state.year  = @as(u32, @intCast(time_info.*.tm_year + 1900));
            state.hour  = @as(u32, @intCast(time_info.*.tm_hour));
            state.min   = @as(u32, @intCast(time_info.*.tm_min));

            state.date_slice = std.fmt.bufPrintZ(
                &state.date_buf,
                "DATE: {d:0>2}.{d:0>2}.{d}",
                .{
                    state.month,
                    state.day,
                    state.year
                }
            ) catch "ERR";
                
            state.time_slice = std.fmt.bufPrintZ(
                &state.time_buf,
                "TIME: {d:0>2}:{d:0>2}",
                .{
                    state.hour,
                    state.min
                }
            ) catch "ERR";
        }
    }
}
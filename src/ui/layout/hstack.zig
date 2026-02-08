const std     = @import("std");
const ray     = @import("../../utils/raylib_import.zig").c;
const metrics = @import("../../theme/metrics.zig");
const Divider = @import("../widgets/divider.zig").Divider;
const layout  = @import("alignment.zig");


const Frame        = metrics.Frame;
const Padding      = metrics.Padding;
const Size         = metrics.Size;

const Alignment    = layout.Alignment;
const Distribution = layout.Distribution;

pub fn HStack(props: anytype) HStackType(@TypeOf(props.children)) {
    const ChildrenType = @TypeOf(props.children);

    // =============== Create default values ===============
    const defaultFrame   = Frame {};
    const defaultPadding = Padding {};

    // =============== Control exist field ===============
    const hasFrame       : bool = @hasField(@TypeOf(props), "frame"       );
    const hasPadding     : bool = @hasField(@TypeOf(props), "padding"     );
    const hasSpacing     : bool = @hasField(@TypeOf(props), "spacing"     );
    const hasAlignment   : bool = @hasField(@TypeOf(props), "aligment"    );
    const hasDistribution: bool = @hasField(@TypeOf(props), "distribution");

    // ============== Set Values ==============
    const frame       : Frame        = if (hasFrame       ) props.frame        else defaultFrame;
    const padding     : Padding      = if (hasPadding     ) props.padding      else defaultPadding;
    const spacing     : f32          = if (hasSpacing     ) props.spacing      else 10;
    const alignment   : Alignment    = if (hasAlignment   ) props.aligment     else .Top;
    const distribution: Distribution = if (hasDistribution) props.distribution else .Leading;

    // ============== Set Struct HStack ==============
    return HStackType(ChildrenType) {
        .children     = props.children,
        .padding      = padding,
        .spacing      = spacing,
        .alignment    = alignment,
        .distribution = distribution,
        .frame        = frame
    };
}

fn HStackType(comptime ChildrenType: type) type {
    return struct {
        children    : ChildrenType,
        padding     : Padding,
        spacing     : f32,
        alignment   : Alignment,
        distribution: Distribution,
        frame       : Frame,

        pub fn draw(
            self: *@This(),
            x   :  f32,
            y   :  f32
        ) Size {
            const count = self.children.len;
            if (count == 0) return Size{ .width = 0, .height = 0 };

            var sizes: [count]Size = undefined;
            var totalChildrenWidth: f32 = 0;
            var maxChildHeight: f32 = 0;

            // ============== Calc Size all Children ==============
            inline for (&self.children, 0..) |*child, i| {
                sizes[i] = child.measure();
                totalChildrenWidth += sizes[i].width;
                if (sizes[i].height > maxChildHeight) {
                    maxChildHeight = sizes[i].height;
                }
            }

            const totalSpacing = self.spacing * @as(f32, @floatFromInt(count - 1));

            const calculatedHeight = maxChildHeight + self.padding.top + self.padding.bottom;
            const containerHeight  = if (self.frame.maxHeight > 0)
                @max(self.frame.maxHeight, calculatedHeight)
            else calculatedHeight;

            const contentWidth    = totalChildrenWidth + totalSpacing;
            const calculatedWidth = contentWidth + self.padding.leading + self.padding.trailing;
            const containerWidth  = if (self.frame.maxWidth > 0)
                @max(self.frame.maxWidth, calculatedWidth)
            else calculatedWidth;


            const availableWidth  = containerWidth  - (self.padding.leading + self.padding.trailing);
            const availableHeight = containerHeight - (self.padding.top + self.padding.bottom);

            var currentX: f32 = x + self.padding.leading;
            var gap     : f32 = self.spacing;

            switch (self.distribution) {
                .Leading => {
                    currentX = x + self.padding.leading;
                },
                .Trailing => {
                    currentX = x + containerWidth - self.padding.trailing - contentWidth;
                },
                .Center => {
                    const freeSpace = availableWidth - contentWidth;
                    currentX = x + self.padding.leading + (freeSpace / 2.0);
                },
                .SpaceBetween => {
                    if (count > 1) {
                        const freeSpace = availableWidth - totalChildrenWidth;
                        gap = freeSpace / @as(f32, @floatFromInt(count - 1));
                        currentX = x + self.padding.leading;
                    }
                },
                .SpaceEvenly => {
                    const freeSpace = availableWidth - totalChildrenWidth;
                    gap = freeSpace / @as(f32, @floatFromInt(count + 1));
                    currentX = x + self.padding.leading + gap;
                },
            }

            inline for (&self.children, 0..) |*child, i| {
                const childSize = sizes[i];
                var childY: f32 = y + self.padding.top;

                switch (self.alignment) {
                    .Top => {
                        childY = y + self.padding.top;
                    },
                    .Center => {
                        childY = y + self.padding.top + (availableHeight - childSize.height) / 2.0;
                    },
                    .Bottom => {
                        childY = y + containerHeight - self.padding.bottom - childSize.height;
                    },
                }

                const ChildType = @TypeOf(child.*);
                if (ChildType == Divider) {
                    const lineX: c_int = @intFromFloat(currentX);

                    _ = child.draw(
                        lineX,
                        lineX,
                        @intFromFloat(y + self.padding.top),
                        @intFromFloat(y + containerHeight - self.padding.bottom)
                    );

                } else {
                    _ = child.draw(currentX, childY);
                }

                currentX += childSize.width + gap;
            }

            return Size {
                .width  = containerWidth,
                .height = containerHeight
            };
        }

        pub fn measure(self: @This()) Size {
            const count = self.children.len;
            if (count == 0) return Size{ .width = 0, .height = 0 };

            var sizes: [count]Size = undefined;
            var totalChildrenWidth: f32 = 0;
            var maxChildHeight: f32 = 0;

            // ============== Calc Size all Children ==============
            inline for (&self.children, 0..) |*child, i| {
                sizes[i] = child.measure();
                totalChildrenWidth += sizes[i].width;
                if (sizes[i].height > maxChildHeight) {
                    maxChildHeight = sizes[i].height;
                }
            }

            const totalSpacing = self.spacing * @as(f32, @floatFromInt(count - 1));
            const contentWidth = totalChildrenWidth + totalSpacing;

            const containerHeight = if (self.frame.maxHeight > 0)
                self.frame.maxHeight
            else (maxChildHeight + self.padding.top + self.padding.bottom);

            const containerWidth = if (self.frame.maxWidth > 0)
                self.frame.maxWidth
            else (contentWidth + self.padding.leading + self.padding.trailing);

            return Size {
                .width  = containerWidth,
                .height = containerHeight
            };
        }
    };
}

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

pub fn VStack(props: anytype) VStackType(@TypeOf(props.children)) {
    const ChildrenType   = @TypeOf(props.children);
    const defaultFrame   = Frame   {};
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

    return VStackType(ChildrenType) {
        .children     = props.children,
        .padding      = padding,
        .spacing      = spacing,
        .alignment    = alignment,
        .distribution = distribution,
        .frame        = frame
    };
}

fn VStackType(comptime ChildrenType: type) type {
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
            var totalChildrenHeight: f32 = 0;
            var maxChildWidth: f32 = 0;

            // ============== Calc Size all Children ==============
            inline for (&self.children, 0..) |*child, i| {
                sizes[i] = child.measure();
                totalChildrenHeight += sizes[i].height;

                if (sizes[i].width > maxChildWidth) {
                    maxChildWidth = sizes[i].width;
                }
            }

            const totalSpacing     = self.spacing * @as(f32, @floatFromInt(count - 1));
            const contentHeight    = totalChildrenHeight + totalSpacing;
            const calculatedHeight = contentHeight + self.padding.top + self.padding.bottom;

            const containerHeight = if (self.frame.maxHeight > 0)
                @max(self.frame.maxHeight, calculatedHeight)
            else calculatedHeight;

            const calculatedWidth = maxChildWidth + self.padding.leading + self.padding.trailing;
            const containerWidth  = if (self.frame.maxWidth > 0)
                @max(self.frame.maxWidth, calculatedWidth)
            else calculatedWidth;

            const availableWidth  = containerWidth  - (self.padding.leading + self.padding.trailing);
            const availableHeight = containerHeight - (self.padding.top + self.padding.bottom);

            var currentY: f32 = y + self.padding.top;
            var gap     : f32 = self.spacing;

            // ============== Distribution (Main Axis: Vertical) ==============
            switch (self.distribution) {
                .Leading => { // Top
                    currentY = y + self.padding.top;
                },
                .Trailing => { // Bottom
                    currentY = y + containerHeight - self.padding.bottom - contentHeight;
                },
                .Center => {
                    const freeSpace = availableHeight - contentHeight;
                    currentY = y + self.padding.top + (freeSpace / 2.0);
                },
                .SpaceBetween => {
                    if (count > 1) {
                        const freeSpace = availableHeight - totalChildrenHeight;
                        gap = freeSpace / @as(f32, @floatFromInt(count - 1));
                        currentY = y + self.padding.top;
                    }
                },
                .SpaceEvenly => {
                    const freeSpace = availableHeight - totalChildrenHeight;
                    gap = freeSpace / @as(f32, @floatFromInt(count + 1));
                    currentY = y + self.padding.top + gap;
                },
            }

            // ============== Draw Children & Alignment ==============
            inline for (&self.children, 0..) |*child, i| {
                const childSize = sizes[i];
                var childX: f32 = x + self.padding.leading;

                switch (self.alignment) {
                    .Top => {
                        childX = x + self.padding.leading;
                    },
                    .Center => {
                        childX = x + self.padding.leading + (availableWidth - childSize.width) / 2.0;
                    },
                    .Bottom => {
                        childX = x + containerWidth - self.padding.trailing - childSize.width;
                    }
                }

                const ChildType = @TypeOf(child.*);
                if (ChildType == Divider) {
                    const lineY: c_int = @intFromFloat(currentY);

                    _ = child.draw(
                        @intFromFloat(x + self.padding.leading),
                        @intFromFloat(x + containerWidth - self.padding.trailing),
                        lineY,
                        lineY
                    );

                } else {
                    _ = child.draw(childX, currentY);
                }

                currentY += childSize.height + gap;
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
            var totalChildrenHeight: f32 = 0;
            var maxChildWidth: f32 = 0;

            // ============== Calc Size all Children ==============
            inline for (&self.children, 0..) |*child, i| {
                sizes[i] = child.measure();
                totalChildrenHeight += sizes[i].height;

                if (sizes[i].width > maxChildWidth) {
                    maxChildWidth = sizes[i].width;
                }
            }

            const totalSpacing = self.spacing * @as(f32, @floatFromInt(count - 1));
            const contentHeight = totalChildrenHeight + totalSpacing;

            const containerHeight = if (self.frame.maxHeight > 0)
                self.frame.maxHeight
            else (contentHeight + self.padding.top + self.padding.bottom);

            const containerWidth = if (self.frame.maxWidth > 0)
                self.frame.maxWidth
            else (maxChildWidth + self.padding.leading + self.padding.trailing);

            return Size {
                .width  = containerWidth,
                .height = containerHeight
            };
        }
    };
}
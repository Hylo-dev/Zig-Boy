const Shape        = @import("../../theme/shapes.zig").Shape;
const ColorsButton = @import("../../theme/colors.zig").ColorsButton;
const Text         = @import("text.zig").Text;
const Size         = @import("../../theme/metrics.zig").Size;
const ray          = @import("../../utils/raylib_import.zig").c;
    
pub const Button = struct {
    shape  : Shape,
    colors : ColorsButton,
    text   : Text,
    onClick: *const fn (ctx: *anyopaque) void,
    context: *anyopaque,

    pub fn init(
        shape  : Shape,
        colors : ColorsButton,
        text   : Text,
        action : *const fn (ctx: *anyopaque) void,
        context: *anyopaque
    ) Button {
            
        return .{
            .shape   = shape,
            .colors  = colors,
            .text    = text,
            .onClick = action,
            .context = context
        };
    }

    pub fn draw(
        self: *Button,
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
                
                // Update logic
                self.update();
                
                ray.DrawRectangleRec(rect.*, self.colors.render);
                ray.DrawRectangleLinesEx(rect.*, 2, self.colors.border);

                textX = rect.x + (rect.width  / 2) - (textWidth  / 2);
                textY = rect.y + (rect.height / 2) - (textHeight / 2);
            },
            
            .circle => |*circ| {
                circ.center.x = x + (textWidth  / 2);
                circ.center.y = y + (textHeight / 2);
                
                // Update logic
                self.update();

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

    pub fn measure(self: Button) Size {
        return Size {
            .width  = if (self.shape == .rectangle) self.shape.rectangle.width
                        else self.shape.circle.radius * 2,
                          
            .height = if (self.shape == .rectangle) self.shape.rectangle.height
                        else self.shape.circle.radius * 2 
        };
    }

    fn update(self: *Button) void {
        const isHover = self.isMouseOver();

        if (isHover) {
            self.colors.render = self.colors.border;
            self.text.color    = self.colors.body;
            
        } else {
            self.colors.render = self.colors.body;
            self.text.color    = self.colors.border;
        }
        
        if (isHover and ray.IsMouseButtonPressed(ray.MOUSE_BUTTON_LEFT)) {
            self.onClick(self.context);
        }
      
    }

    fn isMouseOver(self: Button) bool {
        const mouse = ray.GetMousePosition();
        return switch (self.shape) {
            .rectangle => |rect| ray.CheckCollisionPointRec(mouse, rect),
            .circle    => |circ| ray.CheckCollisionPointCircle(mouse, circ.center, circ.radius),
        };
    }
};

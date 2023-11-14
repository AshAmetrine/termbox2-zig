const std = @import("std");
const testing = std.testing;
const c = @cImport({
    @cDefine("TB_IMPL", {});
    @cInclude("termbox2.h");
});

const TB_OK = c.TB_OK;

pub const TermboxError = error{
    Err,
    NeedMore,
    InitAlready,
    InitOpen,
    Mem,
    NoEvent,
    NoTerm,
    NotInit,
    OutOfBounds,
    Read,
    ResizeIoctl,
    ResizePipe,
    ResizeSigaction,
    Poll,
    Tcgetattr,
    Tcsetattr,
    UnsupportedTerm,
    ResizeWrite,
    ResizePoll,
    ResizeRead,
    ResizeSscanf,
    CapCollision,
};

fn tbToError(tb: c_int) TermboxError {
    std.debug.assert(tb != TB_OK);
    return switch (tb) {
        c.TB_ERR => TermboxError.Err,
        c.TB_ERR_NEED_MORE => TermboxError.NeedMore,
        c.TB_ERR_INIT_ALREADY => TermboxError.InitAlready,
        c.TB_ERR_INIT_OPEN => TermboxError.InitOpen,
        c.TB_ERR_MEM => TermboxError.Mem,
        c.TB_ERR_NO_EVENT => TermboxError.NoEvent,
        c.TB_ERR_NO_TERM => TermboxError.NoTerm,
        c.TB_ERR_NOT_INIT => TermboxError.NotInit,
        c.TB_ERR_OUT_OF_BOUNDS => TermboxError.OutOfBounds,
        c.TB_ERR_READ => TermboxError.Read,
        c.TB_ERR_RESIZE_IOCTL => TermboxError.ResizeIoctl,
        c.TB_ERR_RESIZE_PIPE => TermboxError.ResizePipe,
        c.TB_ERR_RESIZE_SIGACTION => TermboxError.ResizeSigaction,
        c.TB_ERR_POLL => TermboxError.Poll,
        c.TB_ERR_TCGETATTR => TermboxError.Tcgetattr,
        c.TB_ERR_TCSETATTR => TermboxError.Tcsetattr,
        c.TB_ERR_UNSUPPORTED_TERM => TermboxError.UnsupportedTerm,
        c.TB_ERR_RESIZE_WRITE => TermboxError.ResizeWrite,
        c.TB_ERR_RESIZE_POLL => TermboxError.ResizePoll,
        c.TB_ERR_RESIZE_READ => TermboxError.ResizeRead,
        c.TB_ERR_RESIZE_SSCANF => TermboxError.ResizeSscanf,
        c.TB_ERR_CAP_COLLISION => TermboxError.CapCollision,
        else => unreachable,
    };
}

pub const InputMode = enum(u8) {
    current = c.TB_INPUT_CURRENT,
    esc = c.TB_INPUT_ESC,
    alt = c.TB_INPUT_ALT,
    mouse = c.TB_INPUT_MOUSE,
};

pub const OutputMode = enum(u8) {
    current = c.TB_OUTPUT_CURRENT,
    normal = c.TB_OUTPUT_NORMAL,
    m256 = c.TB_OUTPUT_256,
    m216 = c.TB_OUTPUT_216,
    grayscale = c.TB_OUTPUT_GRAYSCALE,
};

pub const AttributeSet = struct {
    pub const Attribute = enum(c.uintattr_t) {
        default = c.TB_DEFAULT,
        black = c.TB_BLACK,
        red = c.TB_RED,
        green = c.TB_GREEN,
        yellow = c.TB_YELLOW,
        blue = c.TB_BLUE,
        magenta = c.TB_MAGENTA,
        cyan = c.TB_CYAN,
        white = c.TB_WHITE,
        bold = c.TB_BOLD,
        underline = c.TB_UNDERLINE,
        reverse = c.TB_REVERSE,
        italic = c.TB_ITALIC,
        blink = c.TB_BLINK,
        hi_black = c.TB_HI_BLACK,
        bright = c.TB_BRIGHT,
        dim = c.TB_DIM,
    };

    back: c.uintattr_t,

    pub fn init(attr: Attribute) AttributeSet {
        return .{ .back = @intFromEnum(attr) };
    }

    pub fn add(self: AttributeSet, attr: Attribute) AttributeSet {
        return .{ .back = self.back | @intFromEnum(attr) };
    }
};

pub const Event = struct {
    pub const Kind = enum(u8) {
        key = c.TB_EVENT_KEY,
        resize = c.TB_EVENT_RESIZE,
        mouse = c.TB_EVENT_MOUSE,
    };

    pub const Mod = enum(u8) {
        none = 0,
        alt = c.TB_MOD_ALT,
        ctrl = c.TB_MOD_CTRL,
        shift = c.TB_MOD_SHIFT,
        motion = c.TB_MOD_MOTION,
    };

    pub const Key = enum(u16) {
        none = 0,
        // ctrl_tilde = c.TB_KEY_CTRL_TILDE,
        // ctrl_2 = c.TB_KEY_CTRL_2,
        ctrl_a = c.TB_KEY_CTRL_A,
        ctrl_b = c.TB_KEY_CTRL_B,
        ctrl_c = c.TB_KEY_CTRL_C,
        ctrl_d = c.TB_KEY_CTRL_D,
        ctrl_e = c.TB_KEY_CTRL_E,
        ctrl_f = c.TB_KEY_CTRL_F,
        ctrl_g = c.TB_KEY_CTRL_G,
        backspace = c.TB_KEY_BACKSPACE,
        // ctrl_h = c.TB_KEY_CTRL_H,
        tab = c.TB_KEY_TAB,
        // ctrl_i = c.TB_KEY_CTRL_I,
        ctrl_j = c.TB_KEY_CTRL_J,
        ctrl_k = c.TB_KEY_CTRL_K,
        ctrl_l = c.TB_KEY_CTRL_L,
        enter = c.TB_KEY_ENTER,
        // ctrl_m = c.TB_KEY_CTRL_M,
        ctrl_n = c.TB_KEY_CTRL_N,
        ctrl_o = c.TB_KEY_CTRL_O,
        ctrl_p = c.TB_KEY_CTRL_P,
        ctrl_q = c.TB_KEY_CTRL_Q,
        ctrl_r = c.TB_KEY_CTRL_R,
        ctrl_s = c.TB_KEY_CTRL_S,
        ctrl_t = c.TB_KEY_CTRL_T,
        ctrl_u = c.TB_KEY_CTRL_U,
        ctrl_v = c.TB_KEY_CTRL_V,
        ctrl_w = c.TB_KEY_CTRL_W,
        ctrl_x = c.TB_KEY_CTRL_X,
        ctrl_y = c.TB_KEY_CTRL_Y,
        ctrl_z = c.TB_KEY_CTRL_Z,
        esc = c.TB_KEY_ESC,
        // ctrl_lsq_bracket = c.TB_KEY_CTRL_LSQ_BRACKET,
        // ctrl_3 = c.TB_KEY_CTRL_3,
        ctrl_4 = c.TB_KEY_CTRL_4,
        // ctrl_backslash = c.TB_KEY_CTRL_BACKSLASH,
        ctrl_5 = c.TB_KEY_CTRL_5,
        // ctrl_rsq_bracket = c.TB_KEY_CTRL_RSQ_BRACKET,
        ctrl_6 = c.TB_KEY_CTRL_6,
        ctrl_7 = c.TB_KEY_CTRL_7,
        // ctrl_slash = c.TB_KEY_CTRL_SLASH,
        // ctrl_underscore = c.TB_KEY_CTRL_UNDERSCORE,
        space = c.TB_KEY_SPACE,
        backspace2 = c.TB_KEY_BACKSPACE2,
        // ctrl_8 = c.TB_KEY_CTRL_8,
        f1 = c.TB_KEY_F1,
        f2 = c.TB_KEY_F2,
        f3 = c.TB_KEY_F3,
        f4 = c.TB_KEY_F4,
        f5 = c.TB_KEY_F5,
        f6 = c.TB_KEY_F6,
        f7 = c.TB_KEY_F7,
        f8 = c.TB_KEY_F8,
        f9 = c.TB_KEY_F9,
        f10 = c.TB_KEY_F10,
        f11 = c.TB_KEY_F11,
        f12 = c.TB_KEY_F12,
        insert = c.TB_KEY_INSERT,
        delete = c.TB_KEY_DELETE,
        home = c.TB_KEY_HOME,
        end = c.TB_KEY_END,
        pgup = c.TB_KEY_PGUP,
        pgdn = c.TB_KEY_PGDN,
        arrow_up = c.TB_KEY_ARROW_UP,
        arrow_down = c.TB_KEY_ARROW_DOWN,
        arrow_left = c.TB_KEY_ARROW_LEFT,
        arrow_right = c.TB_KEY_ARROW_RIGHT,
        back_tab = c.TB_KEY_BACK_TAB,
        mouse_left = c.TB_KEY_MOUSE_LEFT,
        mouse_right = c.TB_KEY_MOUSE_RIGHT,
        mouse_middle = c.TB_KEY_MOUSE_MIDDLE,
        mouse_release = c.TB_KEY_MOUSE_RELEASE,
        mouse_wheel_up = c.TB_KEY_MOUSE_WHEEL_UP,
        mouse_wheel_down = c.TB_KEY_MOUSE_WHEEL_DOWN,
    };

    kind: Kind,
    mod: Mod,
    key: Key,
    ch: u32,
    w: i32,
    h: i32,
    x: i32,
    y: i32,
};

pub fn init() !void {
    const rv = c.tb_init();
    if (rv != TB_OK) {
        return tbToError(rv);
    }
}

pub fn shutdown() !void {
    const rv = c.tb_shutdown();
    if (rv != TB_OK) {
        return tbToError(rv);
    }
}

pub fn width() !i32 {
    const w = c.tb_width();
    if (w < 0) {
        return tbToError(w);
    }
    return @intCast(w);
}

pub fn height() !i32 {
    const h = c.tb_height();
    if (h < 0) {
        return tbToError(h);
    }
    return @intCast(h);
}

pub fn clear() !void {
    const rv = c.tb_clear();
    if (rv != TB_OK) {
        return tbToError(rv);
    }
}

pub fn present() !void {
    const rv = c.tb_present();
    if (rv != TB_OK) {
        return tbToError(rv);
    }
}

pub fn setCursor(cx: i32, cy: i32) !void {
    const rv = c.tb_set_cursor(cx, cy);
    if (rv != TB_OK) {
        return tbToError(rv);
    }
}

pub fn hideCursor() !void {
    const rv = c.tb_hide_cursor();
    if (rv != TB_OK) {
        return tbToError(rv);
    }
}

pub fn setCell(x: i32, y: i32, ch: u32, fg: AttributeSet, bg: AttributeSet) !void {
    const rv = c.tb_set_cell(x, y, ch, fg.back, bg.back);
    if (rv != TB_OK) {
        return tbToError(rv);
    }
}

pub fn peekEvent(timeout_ms: i32) !Event {
    var tb_event: c.tb_event = undefined;
    const rv = c.tb_peek_event(&tb_event, timeout_ms);
    if (rv != TB_OK) {
        return tbToError(rv);
    }
    const event = Event{
        .kind = @enumFromInt(tb_event.type),
        .mod = @enumFromInt(tb_event.mod),
        .key = @enumFromInt(tb_event.key),
        .ch = tb_event.ch,
        .w = tb_event.w,
        .h = tb_event.h,
        .x = tb_event.x,
        .y = tb_event.y,
    };
    return event;
}

pub fn pollEvent() !Event {
    var tb_event: c.tb_event = undefined;
    const rv = c.tb_poll_event(&tb_event);
    if (rv != TB_OK) {
        return tbToError(rv);
    }
    const event = Event{
        .kind = @enumFromInt(tb_event.type),
        .mod = @enumFromInt(tb_event.mod),
        .key = @enumFromInt(tb_event.key),
        .ch = tb_event.ch,
        .w = tb_event.w,
        .h = tb_event.h,
        .x = tb_event.x,
        .y = tb_event.y,
    };
    return event;
}

pub fn print(x: i32, y: i32, fg: AttributeSet, bg: AttributeSet, str: [:0]const u8) !void {
    const rv = c.tb_print(x, y, fg.back, bg.back, str);
    if (rv != TB_OK) {
        return tbToError(rv);
    }
}

pub fn printf(
    x: i32,
    y: i32,
    fg: AttributeSet,
    bg: AttributeSet,
    comptime fmt: []const u8,
    args: anytype,
) !void {
    var buf: [c.TB_OPT_PRINTF_BUF]u8 = undefined;
    const str = try std.fmt.bufPrintZ(&buf, fmt, args);
    try print(x, y, fg, bg, str);
}

test "functionality" {
    try init();
    try printf(3, 4, AttributeSet.init(.red), AttributeSet.init(.default), "hello {s}!", .{"username"});
    try present();
    _ = try pollEvent();
    try shutdown();
}

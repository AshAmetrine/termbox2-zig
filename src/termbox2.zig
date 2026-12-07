const std = @import("std");
const c = @import("termbox2-c");

pub const TermboxError = error{
    Ok,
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
    return switch (tb) {
        c.TB_OK => TermboxError.Ok,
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

fn errorToTB(err: TermboxError) c_int {
    return switch (err) {
        TermboxError.Ok => c.TB_OK,
        TermboxError.Err => c.TB_ERR,
        TermboxError.NeedMore => c.TB_ERR_NEED_MORE,
        TermboxError.InitAlready => c.TB_ERR_INIT_ALREADY,
        TermboxError.InitOpen => c.TB_ERR_INIT_OPEN,
        TermboxError.Mem => c.TB_ERR_MEM,
        TermboxError.NoEvent => c.TB_ERR_NO_EVENT,
        TermboxError.NoTerm => c.TB_ERR_NO_TERM,
        TermboxError.NotInit => c.TB_ERR_NOT_INIT,
        TermboxError.OutOfBounds => c.TB_ERR_OUT_OF_BOUNDS,
        TermboxError.Read => c.TB_ERR_READ,
        TermboxError.ResizeIoctl => c.TB_ERR_RESIZE_IOCTL,
        TermboxError.ResizePipe => c.TB_ERR_RESIZE_PIPE,
        TermboxError.ResizeSigaction => c.TB_ERR_RESIZE_SIGACTION,
        TermboxError.Poll => c.TB_ERR_POLL,
        TermboxError.Tcgetattr => c.TB_ERR_TCGETATTR,
        TermboxError.Tcsetattr => c.TB_ERR_TCSETATTR,
        TermboxError.UnsupportedTerm => c.TB_ERR_UNSUPPORTED_TERM,
        TermboxError.ResizeWrite => c.TB_ERR_RESIZE_WRITE,
        TermboxError.ResizePoll => c.TB_ERR_RESIZE_POLL,
        TermboxError.ResizeRead => c.TB_ERR_RESIZE_READ,
        TermboxError.ResizeSscanf => c.TB_ERR_RESIZE_SSCANF,
        TermboxError.CapCollision => c.TB_ERR_CAP_COLLISION,
    };
}

pub const InputMode = packed struct {
    keyboard: enum(u2) { esc = 1, alt = 2 } = .esc,
    mouse: bool = false,
    _padding: u5 = 0,

    pub fn set(mode: InputMode) !void {
        const rv = c.tb_set_input_mode(@as(u8, @bitCast(mode)));
        if (rv != c.TB_OK) {
            return tbToError(rv);
        }
    }
};

pub const OutputMode = if (c.TB_OPT_ATTR_W >= 32) enum(u8) {
    normal = c.TB_OUTPUT_NORMAL,
    m256 = c.TB_OUTPUT_256,
    m216 = c.TB_OUTPUT_216,
    grayscale = c.TB_OUTPUT_GRAYSCALE,
    truecolor = c.TB_OUTPUT_TRUECOLOR,

    pub const set = setOutputMode;
    pub const get = getOutputMode;
} else enum(u8) {
    normal = c.TB_OUTPUT_NORMAL,
    m256 = c.TB_OUTPUT_256,
    m216 = c.TB_OUTPUT_216,
    grayscale = c.TB_OUTPUT_GRAYSCALE,

    pub const set = setOutputMode;
    pub const get = getOutputMode;
};

fn setOutputMode(mode: OutputMode) !void {
    const rv = c.tb_set_output_mode(@backingInt(mode));
    if (rv != c.TB_OK) {
        return tbToError(rv);
    }
}

fn getOutputMode() !OutputMode {
    const rv = c.tb_set_output_mode(c.TB_OUTPUT_CURRENT);
    if (rv < 0) {
        return tbToError(rv);
    }
    return @fromBackingInt(@intCast(rv));
}

pub const Attributes = struct {
    pub const AttributeSet = struct {
        /// Use named colors in `.normal` mode, `.indexed` in `.m256`,
        /// and `.rgb` in `.truecolor`. `.default` works in every mode.\
        /// Use `.hi_black` for black in `.m256` and `.truecolor`.
        pub const Color = if (c.TB_OPT_ATTR_W >= 32) union(enum) {
            default,
            black,
            red,
            green,
            yellow,
            blue,
            magenta,
            cyan,
            white,
            hi_black,
            indexed: u8,
            rgb: u24,
        } else union(enum) {
            default,
            black,
            red,
            green,
            yellow,
            blue,
            magenta,
            cyan,
            white,
            hi_black,
            indexed: u8,
        };

        pub const Style = if (c.TB_OPT_ATTR_W == 64) enum(c.uintattr_t) {
            bold = c.TB_BOLD,
            underline = c.TB_UNDERLINE,
            reverse = c.TB_REVERSE,
            italic = c.TB_ITALIC,
            blink = c.TB_BLINK,
            bright = c.TB_BRIGHT,
            dim = c.TB_DIM,
            strikeout = c.TB_STRIKEOUT,
            underline_2 = c.TB_UNDERLINE_2,
            overline = c.TB_OVERLINE,
            invisible = c.TB_INVISIBLE,
        } else enum(c.uintattr_t) {
            bold = c.TB_BOLD,
            underline = c.TB_UNDERLINE,
            reverse = c.TB_REVERSE,
            italic = c.TB_ITALIC,
            blink = c.TB_BLINK,
            bright = c.TB_BRIGHT,
            dim = c.TB_DIM,
        };

        /// Style flags for the configured attribute width.
        pub const StyleOptions = std.enums.EnumFieldStruct(Style, bool, false);

        back: c.uintattr_t = c.TB_DEFAULT,

        pub fn init(color: Color, styles: StyleOptions) AttributeSet {
            var attrs = initRaw(switch (color) {
                .default => c.TB_DEFAULT,
                .black => c.TB_BLACK,
                .red => c.TB_RED,
                .green => c.TB_GREEN,
                .yellow => c.TB_YELLOW,
                .blue => c.TB_BLUE,
                .magenta => c.TB_MAGENTA,
                .cyan => c.TB_CYAN,
                .white => c.TB_WHITE,
                .hi_black => c.TB_HI_BLACK,
                inline else => |value| if (value == 0) c.TB_HI_BLACK else value,
            });
            inline for (@typeInfo(Style).@"enum".field_names) |name| {
                if (@field(styles, name)) {
                    attrs = attrs.addStyle(@field(Style, name));
                }
            }
            return attrs;
        }

        pub fn initRaw(raw: c.uintattr_t) AttributeSet {
            return .{ .back = raw };
        }

        pub fn addStyle(self: AttributeSet, style: Style) AttributeSet {
            return self.addRaw(@backingInt(style));
        }

        pub fn addRaw(self: AttributeSet, raw: c.uintattr_t) AttributeSet {
            return .{ .back = self.back | raw };
        }
    };

    fg: AttributeSet = .{},
    bg: AttributeSet = .{},
};

pub const Event = union(enum) {
    pub const Type = std.meta.Tag(Event);

    pub const Key = struct {
        pub const Modifiers = packed struct(u8) {
            alt: bool = false,
            ctrl: bool = false,
            shift: bool = false,
            _padding: u5 = 0,
        };

        const named_key_offset: u21 = 0x110000;

        pub const backspace: u21 = named_key_offset + c.TB_KEY_BACKSPACE;
        pub const tab: u21 = named_key_offset + c.TB_KEY_TAB;
        pub const enter: u21 = named_key_offset + c.TB_KEY_ENTER;
        pub const escape: u21 = named_key_offset + c.TB_KEY_ESC;
        pub const f1: u21 = named_key_offset + c.TB_KEY_F1;
        pub const f2: u21 = named_key_offset + c.TB_KEY_F2;
        pub const f3: u21 = named_key_offset + c.TB_KEY_F3;
        pub const f4: u21 = named_key_offset + c.TB_KEY_F4;
        pub const f5: u21 = named_key_offset + c.TB_KEY_F5;
        pub const f6: u21 = named_key_offset + c.TB_KEY_F6;
        pub const f7: u21 = named_key_offset + c.TB_KEY_F7;
        pub const f8: u21 = named_key_offset + c.TB_KEY_F8;
        pub const f9: u21 = named_key_offset + c.TB_KEY_F9;
        pub const f10: u21 = named_key_offset + c.TB_KEY_F10;
        pub const f11: u21 = named_key_offset + c.TB_KEY_F11;
        pub const f12: u21 = named_key_offset + c.TB_KEY_F12;
        pub const insert: u21 = named_key_offset + c.TB_KEY_INSERT;
        pub const delete: u21 = named_key_offset + c.TB_KEY_DELETE;
        pub const home: u21 = named_key_offset + c.TB_KEY_HOME;
        pub const end: u21 = named_key_offset + c.TB_KEY_END;
        pub const page_up: u21 = named_key_offset + c.TB_KEY_PGUP;
        pub const page_down: u21 = named_key_offset + c.TB_KEY_PGDN;
        pub const up: u21 = named_key_offset + c.TB_KEY_ARROW_UP;
        pub const down: u21 = named_key_offset + c.TB_KEY_ARROW_DOWN;
        pub const left: u21 = named_key_offset + c.TB_KEY_ARROW_LEFT;
        pub const right: u21 = named_key_offset + c.TB_KEY_ARROW_RIGHT;

        codepoint: u21,
        mods: Modifiers = .{},

        pub fn matches(self: @This(), codepoint: u21, mods: Modifiers) bool {
            return self.codepoint == codepoint and std.meta.eql(self.mods, mods);
        }

        fn fromTB(event: *const c.tb_event) @This() {
            const keyboard_mask: u8 = c.TB_MOD_ALT | c.TB_MOD_CTRL | c.TB_MOD_SHIFT;
            var mods: Modifiers = @bitCast(event.mod & keyboard_mask);
            if (event.ch != 0) {
                const replacement = std.unicode.replacement_character;
                const ch = std.math.cast(u21, event.ch) orelse replacement;
                const codepoint = if (std.unicode.utf8ValidCodepoint(ch)) ch else replacement;
                return .{ .codepoint = codepoint, .mods = mods };
            }

            const codepoint: u21 = switch (event.key) {
                0x00, 0x01...0x07, 0x0a...0x0c, 0x0e...0x1a, 0x1c...0x1f => control: {
                    mods.ctrl = true;
                    break :control switch (event.key) {
                        0x00 => '@',
                        0x1c...0x1f => @as(u21, event.key) + 0x40,
                        else => @as(u21, event.key) + 0x60,
                    };
                },
                c.TB_KEY_BACKSPACE,
                c.TB_KEY_BACKSPACE2,
                c.TB_KEY_TAB,
                c.TB_KEY_ENTER,
                c.TB_KEY_ESC,
                => named: {
                    mods.ctrl = false;
                    break :named if (event.key == c.TB_KEY_BACKSPACE2)
                        backspace
                    else
                        named_key_offset + @as(u21, event.key);
                },
                c.TB_KEY_SPACE => ' ',
                c.TB_KEY_BACK_TAB => back_tab: {
                    mods.shift = true;
                    break :back_tab tab;
                },
                else => named_key_offset + @as(u21, event.key),
            };
            return .{ .codepoint = codepoint, .mods = mods };
        }
    };

    pub const MouseKey = enum(u16) {
        mouse_left = c.TB_KEY_MOUSE_LEFT,
        mouse_right = c.TB_KEY_MOUSE_RIGHT,
        mouse_middle = c.TB_KEY_MOUSE_MIDDLE,
        mouse_release = c.TB_KEY_MOUSE_RELEASE,
        mouse_wheel_up = c.TB_KEY_MOUSE_WHEEL_UP,
        mouse_wheel_down = c.TB_KEY_MOUSE_WHEEL_DOWN,
    };

    pub const Mod = struct {
        pub const Kind = enum(u8) {
            none = 0,
            alt = c.TB_MOD_ALT,
            ctrl = c.TB_MOD_CTRL,
            shift = c.TB_MOD_SHIFT,
            motion = c.TB_MOD_MOTION,
        };

        back: u8,

        pub fn check(self: Mod, kinds: anytype) bool {
            var val: u8 = 0;
            inline for (kinds) |kind| {
                val |= @backingInt(kind);
            }
            return self.back == val;
        }
    };

    key: Event.Key,
    resize: struct {
        w: u31,
        h: u31,
    },
    mouse: struct {
        key: MouseKey,
        mod: Mod,
        x: u31,
        y: u31,
    },

    pub fn peek(io: std.Io, timeout_ms: u31) !?Event {
        var tb_event: c.tb_event = undefined;
        const end_ms = std.Io.Timestamp.now(io, .awake).toMilliseconds() + timeout_ms;
        var wait_ms = timeout_ms;

        while (true) {
            const rv = c.tb_peek_event(&tb_event, wait_ms);
            switch (rv) {
                c.TB_OK => return try fromTB(&tb_event),
                c.TB_ERR_NO_EVENT => return null,
                c.TB_ERR_POLL => {
                    if (c.tb_last_errno() != @backingInt(std.posix.E.INTR)) {
                        return tbToError(rv);
                    }
                },
                else => return tbToError(rv),
            }

            const now_ms = std.Io.Timestamp.now(io, .awake).toMilliseconds();
            const remaining_ms = end_ms - now_ms;
            if (remaining_ms <= 0) return null;
            wait_ms = @intCast(remaining_ms);
        }
    }

    pub fn poll() !Event {
        var tb_event: c.tb_event = undefined;
        const rv = c.tb_poll_event(&tb_event);
        if (rv == c.TB_ERR_POLL and c.tb_last_errno() == @backingInt(std.posix.E.INTR)) {
            return poll();
        }
        if (rv != c.TB_OK) {
            return tbToError(rv);
        }
        return fromTB(&tb_event);
    }

    fn fromTB(tb_event: *const c.tb_event) !Event {
        switch (tb_event.type) {
            c.TB_EVENT_KEY => return .{ .key = Event.Key.fromTB(tb_event) },
            c.TB_EVENT_RESIZE => {
                if (tb_event.w < 0 or tb_event.h < 0) return error.InvalidTerminalSize;
                return .{
                    .resize = .{
                        .w = @intCast(tb_event.w),
                        .h = @intCast(tb_event.h),
                    },
                };
            },
            c.TB_EVENT_MOUSE => {
                if (tb_event.x < 0 or tb_event.y < 0) return error.InvalidMousePosition;
                return .{
                    .mouse = .{
                        .key = @fromBackingInt(@intCast(tb_event.key)),
                        .mod = .{ .back = tb_event.mod },
                        .x = @intCast(tb_event.x),
                        .y = @intCast(tb_event.y),
                    },
                };
            },
            else => unreachable,
        }
    }
};

pub const Cell = c.tb_cell;

pub fn init() !void {
    const rv = c.tb_init();
    if (rv != c.TB_OK) {
        return tbToError(rv);
    }
}

pub fn initFile(path: [:0]const u8) !void {
    const rv = c.tb_init_file(path);
    if (rv != c.TB_OK) {
        return tbToError(rv);
    }
}

pub fn initFD(fd: c_int) !void {
    const rv = c.tb_init_fd(fd);
    if (rv != c.TB_OK) {
        return tbToError(rv);
    }
}

pub fn initRWFD(rfd: c_int, wfd: c_int) !void {
    const rv = c.tb_init_rwfd(rfd, wfd);
    if (rv != c.TB_OK) {
        return tbToError(rv);
    }
}

pub fn shutdown() !void {
    const rv = c.tb_shutdown();
    if (rv != c.TB_OK) {
        return tbToError(rv);
    }
}

pub fn width() !u31 {
    const w = c.tb_width();
    if (w < 0) {
        return tbToError(w);
    }
    return @intCast(w);
}

pub fn height() !u31 {
    const h = c.tb_height();
    if (h < 0) {
        return tbToError(h);
    }
    return @intCast(h);
}

pub fn clear() !void {
    const rv = c.tb_clear();
    if (rv != c.TB_OK) {
        return tbToError(rv);
    }
}

pub fn setClearAttrs(attrs: Attributes) !void {
    const rv = c.tb_set_clear_attrs(attrs.fg.back, attrs.bg.back);
    if (rv != c.TB_OK) {
        return tbToError(rv);
    }
}

pub fn present() !void {
    const rv = c.tb_present();
    if (rv != c.TB_OK) {
        return tbToError(rv);
    }
}

pub fn invalidate() !void {
    const rv = c.tb_invalidate();
    if (rv != c.TB_OK) {
        return tbToError(rv);
    }
}

pub fn setCursor(cx: u31, cy: u31) !void {
    const rv = c.tb_set_cursor(cx, cy);
    if (rv != c.TB_OK) {
        return tbToError(rv);
    }
}

pub fn hideCursor() !void {
    const rv = c.tb_hide_cursor();
    if (rv != c.TB_OK) {
        return tbToError(rv);
    }
}

const CellBuffer = enum(i32) {
    front = 0,
    back = 1,
};

pub fn getCell(x: u31, y: u31, buffer: CellBuffer) !*const Cell {
    var cell: [*c]Cell = undefined;
    const rv = c.tb_get_cell(x, y, @backingInt(buffer), &cell);
    if (rv != c.TB_OK) {
        return tbToError(rv);
    }
    return cell;
}

pub fn setCell(x: u31, y: u31, ch: u21, attrs: Attributes) !void {
    const rv = c.tb_set_cell(x, y, ch, attrs.fg.back, attrs.bg.back);
    if (rv != c.TB_OK) {
        return tbToError(rv);
    }
}

pub fn setCellEX(x: u31, y: u31, ch: []u32, attrs: Attributes) !void {
    if (ch.len == 0) return error.EmptyCodepoints;
    const rv = c.tb_set_cell_ex(x, y, ch.ptr, ch.len, attrs.fg.back, attrs.bg.back);
    if (rv != c.TB_OK) {
        return tbToError(rv);
    }
}

pub fn extendCell(x: u31, y: u31, ch: u21) !void {
    const rv = c.tb_extend_cell(x, y, ch);
    if (rv != c.TB_OK) {
        return tbToError(rv);
    }
}

pub fn getFDs() !struct { tty_fd: c_int, resize_fd: c_int } {
    var tty_fd: c_int = undefined;
    var resize_fd: c_int = undefined;
    const rv = c.tb_get_fds(&tty_fd, &resize_fd);
    if (rv != c.TB_OK) {
        return tbToError(rv);
    }
    return .{
        .tty_fd = tty_fd,
        .resize_fd = resize_fd,
    };
}

pub fn print(x: u31, y: u31, attrs: Attributes, str: [:0]const u8) !usize {
    var w: usize = undefined;
    const rv = c.tb_print_ex(x, y, attrs.fg.back, attrs.bg.back, &w, str);
    if (rv != c.TB_OK) {
        return tbToError(rv);
    }
    return w;
}

pub fn printf(
    x: u31,
    y: u31,
    attrs: Attributes,
    comptime fmt: []const u8,
    args: anytype,
) !usize {
    var buf: [c.TB_OPT_PRINTF_BUF]u8 = undefined;
    const str = try std.mem.printSentinel(&buf, fmt, args, 0);
    return try print(x, y, attrs, str);
}

pub fn send(buf: []const u8) !void {
    const rv = c.tb_send(buf.ptr, buf.len);
    if (rv != c.TB_OK) {
        return tbToError(rv);
    }
}

pub fn sendf(comptime fmt: []const u8, args: anytype) !void {
    var buf: [c.TB_OPT_PRINTF_BUF]u8 = undefined;
    const raw = try std.fmt.bufPrint(&buf, fmt, args);
    return try send(raw);
}

pub fn wcwidth(codepoint: u21) i32 {
    return c.tb_wcwidth(codepoint);
}

pub fn lastErrno() c_int {
    const rv = c.tb_last_errno();
    return rv;
}

pub fn strError(err: TermboxError) [*:0]const u8 {
    const tb = errorToTB(err);
    const rv = c.tb_strerror(tb);
    return rv;
}

pub fn cellBuffer() !?[]Cell {
    const rv = c.tb_cell_buffer();
    if (rv == null) {
        return null;
    }
    const len: usize = @intCast(try width() * try height());
    const slice = rv[0..len];
    return slice;
}

pub fn hasTruecolor() bool {
    const rv = c.tb_has_truecolor();
    return if (rv == 0) false else true;
}

pub fn hasEgc() bool {
    const rv = c.tb_has_egc();
    return if (rv == 0) false else true;
}

pub fn attrWidth() i32 {
    const rv = c.tb_attr_width();
    return rv;
}

pub fn version() [*:0]const u8 {
    const rv = c.tb_version();
    return rv;
}

test "require" {
    comptime {
        std.testing.refAllDecls(@This());
        std.testing.refAllDecls(Event);
        std.testing.refAllDecls(InputMode);
        std.testing.refAllDecls(OutputMode);
    }
}

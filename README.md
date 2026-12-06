# termbox2-zig

Zig 0.17 bindings for [Termbox2](https://github.com/termbox/termbox2) v2.7.0.

## Usage

Add the dependency with `zig fetch`:

```sh
zig fetch --save git+https://github.com/ashametrine/termbox2-zig
```

In `build.zig`, configure the dependency and add the module to your executable:

```zig
const termbox2 = b.dependency("termbox2_zig", .{
    .target = target,
    .optimize = optimize,
});
exe.root_module.addImport("termbox2", termbox2.module("termbox2"));
```

Building for musl targets requires GNU `patch`.

## Example

```zig
const tb = @import("termbox2");
const Attr = tb.AttributeSet;

pub fn main() !void {
    try tb.init();
    defer tb.shutdown() catch {};

    const fg = Attr.init(.default);
    const bg = Attr.init(.default);

    _ = try tb.print(0, 0, Attr.init(.red).add(.bold), bg, "hello world!");
    _ = try tb.printf(0, 1, fg, Attr.init(.green), "width = {}, height = {}", .{
        try tb.width(),
        try tb.height(),
    });
    try tb.present();

    const event = try tb.pollEvent();
    _ = try tb.printf(0, 2, fg, Attr.init(.blue), "event type = {s}", .{@tagName(event)});
    try tb.present();

    _ = try tb.pollEvent();
}
```

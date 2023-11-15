# termbox2-zig

Zig bindings for [termbox2](https://github.com/termbox/termbox2).

## Usage
Add the this project to your `build.zig.zon`, for example:
```
.{
    .name = "projectname",
    .version = "0.0.0",
    .dependencies = .{
        .termbox2 = .{
            .url = "https://git.sr.ht/~kolunmi/termbox2-zig/archive/<commit hash>.tar.gz",
            .hash = "<hash>",
        },
    },
}
```
Then modify your `build.zig`:
```zig
const termbox2 = b.dependency("termbox2", .{
    .target = target,
    .optimize = optimize,
});
exe.linkLibrary(termbox2.artifact("termbox2-zig"));
exe.addModule("termbox2", termbox2.module("termbox2"));
@import("termbox2").addPaths(exe);
```

## Example
```zig
const tb = @import("termbox2");
const Attr = tb.AttributeSet;

pub fn main() !void {
    try tb.init();

    _ = try tb.print(0, 0, Attr.init(.red).add(.bold), Attr.init(.default), "hello world!");
    _ = try tb.printf(0, 1, Attr.init(.default), Attr.init(.green), "width = {}, height = {}", .{ try tb.width(), try tb.height() });
    try tb.present();

    const event = try tb.pollEvent();
    _ = try tb.printf(0, 2, Attr.init(.default), Attr.init(.blue), "event type = {s}", .{@tagName(event.kind)});
    try tb.present();

    _ = try tb.pollEvent();
    try tb.shutdown();
}
```

const std = @import("std");
const Translator = @import("translate_c").Translator;

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const attr_width = b.option(i32, "attr_w", "integer width of fg and bg attributes");
    const egc_support = b.option(bool, "egc", "enable extended grapheme cluster support");
    const printf_buf = b.option(usize, "printf_buf", "buffer size for printf operations");
    const read_buf = b.option(usize, "read_buf", "buffer size for tty reads");

    const termbox2_c_dep = b.dependency("termbox2", .{});
    const upstream_header = termbox2_c_dep.path("termbox2.h");
    // translate-c cannot translate FreeBSD's fortified libc wrappers.
    const disable_fortify = target.result.os.tag == .freebsd and optimize == .safe;
    const header = if (target.result.abi.isMusl()) patched: {
        const patch = b.addSystemCommand(&.{ "patch", "-fo" });
        const output = patch.addOutputFileArg("termbox2.h");
        patch.addFileArg(upstream_header);
        patch.addFileArg(b.path("patches/termbox2-musl.patch"));
        break :patched output;
    } else if (disable_fortify)
        b.addWriteFiles().add("termbox2-freebsd.h",
            \\#undef _FORTIFY_SOURCE
            \\#include <termbox2.h>
        )
    else
        upstream_header;

    const translate_c = b.dependency("translate_c", .{});
    const termbox_c: Translator = .init(translate_c, .{
        .c_source_file = header,
        .target = target,
        .optimize = optimize,
    });
    if (disable_fortify) termbox_c.addIncludePath(termbox2_c_dep.path(""));

    termbox_c.defineCMacro("TB_IMPL", null);
    if (attr_width) |width| {
        termbox_c.defineCMacro("TB_OPT_ATTR_W", b.fmt("{d}", .{width}));
    }
    if (egc_support orelse false) {
        termbox_c.defineCMacro("TB_OPT_EGC", null);
    }
    if (printf_buf) |size| {
        termbox_c.defineCMacro("TB_OPT_PRINTF_BUF", b.fmt("{d}", .{size}));
    }
    if (read_buf) |size| {
        termbox_c.defineCMacro("TB_OPT_READ_BUF", b.fmt("{d}", .{size}));
    }

    const termbox2 = b.addModule("termbox2", .{
        .root_source_file = b.path("src/termbox2.zig"),
        .target = target,
        .optimize = optimize,
        .link_libc = true,
        .imports = &.{
            .{ .name = "termbox2-c", .module = termbox_c.mod },
        },
    });

    const lib = b.addLibrary(.{
        .name = "termbox2-zig",
        .root_module = termbox2,
        .linkage = .static,
    });
    b.installArtifact(lib);

    const main_tests = b.addTest(.{
        .root_module = termbox2,
    });

    const run_main_tests = b.addRunArtifact(main_tests);
    const test_step = b.step("test", "Run library tests");
    test_step.dependOn(&run_main_tests.step);

    const docs = b.addObject(.{
        .name = "termbox2-zig",
        .root_module = termbox2,
    });
    const docs_install = b.addInstallDirectory(.{
        .source_dir = docs.getEmittedDocs(),
        .install_dir = .prefix,
        .install_subdir = "docs",
    });
    b.step("docs", "Generate API documentation").dependOn(&docs_install.step);
}

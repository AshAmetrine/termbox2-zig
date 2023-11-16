const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const build_options = b.addOptions();
    if (b.option(i32, "attr_w", "integer width of fg and bg attributes")) |val| {
        build_options.addOption(i32, "attr_w", val);
    }
    if (b.option(bool, "egc", "enable extended grapheme cluster support")) |val| {
        build_options.addOption(bool, "egc", val);
    }
    if (b.option(usize, "printf_buf", "buffer size for printf operations")) |val| {
        build_options.addOption(usize, "printf_buf", val);
    }
    if (b.option(usize, "read_buf", "buffer size for tty reads")) |val| {
        build_options.addOption(usize, "read_buf", val);
    }

    const build_options_dep = build_options.createModule();
    const termbox2 = b.addModule("termbox2", .{
        .source_file = .{ .path = "src/termbox2.zig" },
        .dependencies = &.{
            .{ .name = "build_options", .module = build_options_dep },
        },
    });
    _ = termbox2;

    const lib = b.addStaticLibrary(.{
        .name = "termbox2-zig",
        .root_source_file = .{ .path = "src/termbox2.zig" },
        .target = target,
        .optimize = optimize,
    });

    lib.addModule("build_options", build_options_dep);
    lib.linkLibC();
    lib.addIncludePath(.{ .path = "include" });
    b.installArtifact(lib);

    const main_tests = b.addTest(.{
        .root_source_file = .{ .path = "src/termbox2.zig" },
        .target = target,
        .optimize = optimize,
    });

    main_tests.addModule("build_options", build_options_dep);
    main_tests.linkLibC();
    main_tests.addIncludePath(.{ .path = "include" });
    const run_main_tests = b.addRunArtifact(main_tests);

    const test_step = b.step("test", "Run library tests");
    test_step.dependOn(&run_main_tests.step);
}

pub fn addPaths(step: *std.build.CompileStep) void {
    const include = comptime blk: {
        const root_dir = std.fs.path.dirname(@src().file) orelse ".";
        break :blk root_dir ++ "/include";
    };
    step.addIncludePath(.{ .path = include });
}

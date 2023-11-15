const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const termbox2 = b.addModule("termbox2", .{ .source_file = .{ .path = "src/termbox2.zig" } });
    _ = termbox2;

    const lib = b.addStaticLibrary(.{
        .name = "termbox2-zig",
        .root_source_file = .{ .path = "src/termbox2.zig" },
        .target = target,
        .optimize = optimize,
    });

    lib.linkLibC();
    lib.addIncludePath(.{ .path = "include" });
    b.installArtifact(lib);

    const main_tests = b.addTest(.{
        .root_source_file = .{ .path = "src/termbox2.zig" },
        .target = target,
        .optimize = optimize,
    });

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

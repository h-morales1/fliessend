const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    // --- Generate layer-shell protocol C code ---
    const scanner_layer_h = b.addSystemCommand(&.{ "wayland-scanner", "client-header" });
    scanner_layer_h.addFileArg(b.path("protocol/wlr-layer-shell-unstable-v1.xml"));
    const layer_shell_h = scanner_layer_h.addOutputFileArg("wlr-layer-shell-unstable-v1-client-protocol.h");

    const scanner_layer_c = b.addSystemCommand(&.{ "wayland-scanner", "private-code" });
    scanner_layer_c.addFileArg(b.path("protocol/wlr-layer-shell-unstable-v1.xml"));
    const layer_shell_c = scanner_layer_c.addOutputFileArg("wlr-layer-shell-unstable-v1-protocol.c");

    // --- Generate xdg-shell protocol C code ---
    const scanner_xdg_h = b.addSystemCommand(&.{ "wayland-scanner", "client-header" });
    scanner_xdg_h.addFileArg(b.path("protocol/xdg-shell.xml"));
    const xdg_shell_h = scanner_xdg_h.addOutputFileArg("xdg-shell-client-protocol.h");

    const scanner_xdg_c = b.addSystemCommand(&.{ "wayland-scanner", "private-code" });
    scanner_xdg_c.addFileArg(b.path("protocol/xdg-shell.xml"));
    const xdg_shell_c = scanner_xdg_c.addOutputFileArg("xdg-shell-protocol.c");

    // --- Executable module ---
    const exe_mod = b.createModule(.{
        .root_source_file = b.path("src/main.zig"),
        .target = target,
        .optimize = optimize,
        .link_libc = true,
    });

    // Link system libraries
    exe_mod.linkSystemLibrary("wayland-client", .{});
    exe_mod.linkSystemLibrary("xkbcommon", .{});
    exe_mod.linkSystemLibrary("freetype2", .{});
    exe_mod.linkSystemLibrary("fontconfig", .{});

    // Add generated C sources
    exe_mod.addCSourceFile(.{ .file = layer_shell_c });
    exe_mod.addCSourceFile(.{ .file = xdg_shell_c });

    // Include paths for generated headers
    exe_mod.addIncludePath(layer_shell_h.dirname());
    exe_mod.addIncludePath(xdg_shell_h.dirname());

    const exe = b.addExecutable(.{
        .name = "fliessend",
        .root_module = exe_mod,
    });
    b.installArtifact(exe);

    // Run step
    const run_cmd = b.addRunArtifact(exe);
    run_cmd.step.dependOn(b.getInstallStep());
    if (b.args) |args| run_cmd.addArgs(args);
    const run_step = b.step("run", "Run fliessend");
    run_step.dependOn(&run_cmd.step);
}

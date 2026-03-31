const std = @import("std");

// Verify C imports work
const wl = @cImport({
    @cInclude("wayland-client.h");
    @cInclude("wlr-layer-shell-unstable-v1-client-protocol.h");
});
const xkb = @cImport({
    @cInclude("xkbcommon/xkbcommon.h");
});
const fc = @cImport({
    @cInclude("fontconfig/fontconfig.h");
});
const ft = @cImport({
    @cInclude("ft2build.h");
    @cInclude("freetype/freetype.h");
});

pub fn main() !void {
    std.debug.print("fliessend: all C imports resolved\n", .{});
}

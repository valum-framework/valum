/*
 * Meson passes '--pkg lua5.1' to valac for the 'lua5.1' pkg-config module,
 * but Vala ships the Lua 5.1 bindings as 'lua'. This empty VAPI only pulls
 * them in through 'lua5.1.deps'.
 */

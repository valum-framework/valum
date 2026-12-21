# the 'lua' VAPI shipped with Vala describes the Lua 5.1 API, 'vapi/lua5.1'
# maps the pkg-config module name onto it
lua = dependency('lua5.1', required: false)
if lua.found()
    executable('lua', 'app.vala',
               dependencies: [glib, gobject, gio, soup, vsgi, valum_dep, lua],
               vala_args: ['--vapidir=' + meson.current_source_dir() + '/vapi'],
               # Vala's 'lua' VAPI omits the header of luaL_openlibs()
               c_args: ['-include', 'lualib.h'])
else
    warning('This example will not be built: lua5.1 is missing.')
endif

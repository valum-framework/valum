# the bindings in 'vapi' target the discount 3 API (mkd_flag_t)
markdown = dependency('libmarkdown', version: '>=3', required: false)
if markdown.found()
    executable('markdown', 'app.vala',
               dependencies: [glib, gobject, gio, soup, vsgi, valum_dep, markdown],
               vala_args: ['--vapidir=' + meson.current_source_dir() + '/vapi'])
else
    warning('This example will not be built: libmarkdown (discount) >= 3 is missing.')
endif

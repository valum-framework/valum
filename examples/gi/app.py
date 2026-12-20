#!/usr/bin/env python3
#
# This file is part of Valum.
#
# Valum is free software: you can redistribute it and/or modify it under the
# terms of the GNU Lesser General Public License as published by the Free
# Software Foundation, either version 3 of the License, or (at your option) any
# later version.
#
# Valum is distributed in the hope that it will be useful, but WITHOUT ANY
# WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS FOR
# A PARTICULAR PURPOSE.  See the GNU Lesser General Public License for more
# details.
#
# You should have received a copy of the GNU Lesser General Public License
# along with Valum.  If not, see <http://www.gnu.org/licenses/>.

"""
A VSGI handler written in Python with PyGObject.

VSGI exposes a GObject Introspection typelib, so any language with GI
bindings can implement a 'VSGI.Handler'. Configure with
'-D vsgi:with_introspection=true' (needs gobject-introspection), build, then
point GI and VSGI at the build directory and run:

    GI_TYPELIB_PATH=build/subprojects/vsgi/src \
    LD_LIBRARY_PATH=build/subprojects/vsgi/src \
    VSGI_SERVER_PATH=build/subprojects/vsgi/src/servers \
    python3 examples/gi/app.py

then open http://127.0.0.1:3003/.
"""

import gi

gi.require_version("VSGI", "0.4")

from gi.repository import GLib, Gio, VSGI


class App(VSGI.Handler):
    """Answer every request with 'Hello world!'."""

    # virtual methods are overridden with a 'do_' prefix
    def do_handle(self, req, res):
        res.get_headers().set_content_type("text/plain", None)
        return res.expand_utf8("Hello world!", None)


# load the 'http' server implementation with our handler
server = VSGI.Server.new_with_handler("http", App())

# listen on 127.0.0.1:3003 and serve until interrupted
server.listen(Gio.InetSocketAddress.new(Gio.InetAddress.new_loopback(Gio.SocketFamily.IPV4), 3003))
GLib.MainLoop().run()

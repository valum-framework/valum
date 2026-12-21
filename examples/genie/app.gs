/*
 * This file is part of Valum.
 *
 * Valum is free software: you can redistribute it and/or modify it under the
 * terms of the GNU Lesser General Public License as published by the Free
 * Software Foundation, either version 3 of the License, or (at your option) any
 * later version.
 *
 * Valum is distributed in the hope that it will be useful, but WITHOUT ANY
 * WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS FOR
 * A PARTICULAR PURPOSE.  See the GNU Lesser General Public License for more
 * details.
 *
 * You should have received a copy of the GNU Lesser General Public License
 * along with Valum.  If not, see <http://www.gnu.org/licenses/>.
 */

/*
 * 'Hello world!' written in Genie, the Python-like syntax of the Vala
 * compiler: valac compiles '.gs' files against the same libraries.
 *
 *   ./build/examples/genie/genie
 *
 * then open http://127.0.0.1:3003/.
 */

[indent=4]

uses
    Valum
    VSGI

// handler for 'GET /': write a plain text response
def home (req : Request, res : Response) : bool raises Error
    res.headers.set_content_type ("text/plain", null)
    return res.expand_utf8 ("Hello world!")

init
    var app = new Router ()

    // 'basic' turns thrown status codes into HTTP responses
    app.use (basic ())

    app.get ("/", home)

    // load the 'http' server implementation and run it with the command-line
    // arguments
    Server.@new ("http", handler: app).run (args)

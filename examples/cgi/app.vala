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
 * The same 'Hello world!' application, served through CGI.
 *
 * With CGI, the web server spawns the program for every request and passes
 * the request in environment variables and stdin; the response is written
 * on stdout. Build with '-D enable_examples=true' into the 'build' directory
 * and, from the root of the source tree, run:
 *
 *   lighttpd -D -f examples/cgi/lighttpd.conf
 *
 * then open http://127.0.0.1:3003/app.cgi/ (the route matches the path after the
 * script name).
 */

using Valum;
using Valum.ContentNegotiation;
using VSGI;

var app = new Router ();

// 'basic' turns thrown status codes into HTTP responses and 'accept'
// negotiates the 'Content-Type' of the response
app.use (basic ());
app.use (accept ("text/plain"));

app.get ("/", (req, res) => {
	return res.expand_utf8 ("Hello world!");
});

// load the 'cgi' server implementation and handle the request
Server.@new ("cgi", handler: app).run ();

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
 * The same 'Hello world!' application, served through FastCGI.
 *
 * Unlike CGI, the process stays alive and handles many requests over a
 * socket shared with the web server. The FastCGI server implementation is
 * optional in VSGI: configure with '-D vsgi:with_fcgi=true' (libfcgi is
 * required). Build into the 'build' directory and, from the root of the
 * source tree, run:
 *
 *   lighttpd -D -f examples/fastcgi/lighttpd.conf
 *
 * then open http://127.0.0.1:3003/. lighttpd spawns the application itself
 * ('bin-path'); it can also be started on its own, see '--help'.
 */

using Valum;
using Valum.ContentNegotiation;
using VSGI;

public static int main (string[] args) {
	var app = new Router ();

	// 'basic' turns thrown status codes into HTTP responses and 'accept'
	// negotiates the 'Content-Type' of the response
	app.use (basic ());
	app.use (accept ("text/plain"));

	app.get ("/", (req, res) => {
		return res.expand_utf8 ("Hello world!");
	});

	// load the 'fastcgi' server implementation and run it with the command-line
	// arguments
	return Server.@new ("fastcgi", handler: app).run (args);
}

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
 * Render an HTML page with template-glib.
 *
 * The template ('templates/home.html') is compiled into the executable as a
 * GResource, so the example runs from any directory:
 *
 *   ./build/examples/template-glib/template-glib
 *
 * then open http://127.0.0.1:3003/.
 */

using Template;
using Valum;
using Valum.ContentNegotiation;
using VSGI;

var app = new Router ();

// parse the template once at startup, it is expanded for each request; the
// 'null' locator means that the template includes no other file
var home_template = new Template.Template (null);

try {
	home_template.parse_resource ("/templates/home.html");
} catch (GLib.Error err) {
	error (err.message);
}

// 'basic' turns thrown status codes into HTTP responses and 'accept'
// negotiates the 'Content-Type' of the response
app.use (basic ());
app.use (accept ("text/html"));

app.get ("/", (req, res) => {
	// the scope holds the variables available in the template, here
	// '{{ message }}'
	var scope = new Scope ();
	scope.set_string ("message", "Hello world!");
	// write the expanded template directly into the response body
	return home_template.expand (res.body, scope);
});

// serve the application over HTTP on port 3003
Server.@new ("http", handler: app).run ();


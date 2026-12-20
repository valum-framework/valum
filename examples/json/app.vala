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
 * Produce a JSON document with json-glib and stream it in the response.
 *
 *   ./build/examples/json/json
 *
 * then open http://127.0.0.1:3003/.
 */

using Valum;
using Valum.ContentNegotiation;
using VSGI;

var app = new Router ();

// 'basic' turns thrown status codes into HTTP responses and 'accept'
// sets 'Content-Type: application/json' (or answers '406 Not Acceptable')
app.use (basic ());
app.use (accept ("application/json"));

app.get ("/", (req, res) => {
	// the builder assembles the document tree, the generator serializes it
	var builder   = new Json.Builder ();
	var generator = new Json.Generator ();

	builder.begin_object ();

	builder.set_member_name ("latitude");
	builder.add_double_value (5.40000123);

	builder.set_member_name ("longitude");
	builder.add_double_value (56.34318);

	builder.set_member_name ("elevation");
	builder.add_double_value (2.18);

	builder.end_object ();

	generator.root   = builder.get_root ();
	generator.pretty = true;

	// write the JSON directly into the response body, without an
	// intermediate string
	return generator.to_stream (res.body);
});

// serve the application over HTTP on port 3003
Server.@new ("http", handler: app).run ();

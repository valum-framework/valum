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
 * Calling a remote JSON API from a request handler.
 *
 * The handler queries the OpenWeatherMap "current weather" API with an
 * asynchronous libsoup request and renders the result as HTML.  The router
 * thread is never blocked: the handler returns right away and the response
 * is written once the remote API has answered.
 *
 * OpenWeatherMap requires a (free) API key, passed through the environment:
 *
 *   OPENWEATHERMAP_API_KEY=... ./build/examples/api-interaction/api-interaction
 *
 * then open http://127.0.0.1:3003/.
 */

using Valum;
using Valum.ContentNegotiation;
using VSGI;

var app = new Router ();

// a single session is shared by all requests so that connections are reused
var openweathermap = new Soup.Session ();

// 'basic' turns thrown status codes (ClientError, ServerError, ...) into
// proper HTTP responses and 'accept' negotiates the 'Content-Type'
app.use (basic ());
app.use (accept ("text/html"));

app.get ("/", (req, res, next, ctx) => {
	var api_key = Environment.get_variable ("OPENWEATHERMAP_API_KEY");
	if (api_key == null) {
		throw new ServerError.INTERNAL_SERVER_ERROR ("The 'OPENWEATHERMAP_API_KEY' environment variable is not set.");
	}

	var query = Soup.Form.encode ("q", "Montreal", "units", "metric", "appid", api_key);
	var msg   = new Soup.Message ("GET", "https://api.openweathermap.org/data/2.5/weather?" + query);

	// the request is sent asynchronously: the closure below keeps a reference
	// on 'res', so the response stays open until it gets written
	openweathermap.send_async.begin (msg, Priority.DEFAULT, null, (obj, result) => {
		try {
			var body = openweathermap.send_async.end (result);

			if (msg.status_code != Soup.Status.OK) {
				res.status = Soup.Status.BAD_GATEWAY;
				res.expand_utf8 ("<p>OpenWeatherMap replied with '%u %s'.</p>".printf (msg.status_code, msg.reason_phrase));
				return;
			}

			var parser = new Json.Parser ();
			parser.load_from_stream (body);

			// numeric members are read as doubles, json-glib converts integers
			var _main = parser.get_root ().get_object ().get_object_member ("main");

			res.expand_utf8 ("""
			<h1>Weather in Montreal</h1>
			<dl>
			  <dt>Humidity</dt><dd>%g%%</dd>
			  <dt>Pressure</dt><dd>%ghPa</dd>
			  <dt>Temperature</dt><dd>%g°C</dd>
			  <dt>Max</dt><dd>%g°C</dd>
			  <dt>Min</dt><dd>%g°C</dd>
			</dl>
			""".printf (_main.get_double_member ("humidity"),
			            _main.get_double_member ("pressure"),
			            _main.get_double_member ("temp"),
			            _main.get_double_member ("temp_max"),
			            _main.get_double_member ("temp_min")));
		} catch (Error err) {
			// errors cannot be thrown back to the router from an async
			// callback, so they are reported here
			critical (err.message);
		}
	});

	// the request has been handled, even if the response is not written yet
	return true;
});

Server.@new ("http", handler: app).run ();

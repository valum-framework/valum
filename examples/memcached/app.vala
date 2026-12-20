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
 * A tiny key-value HTTP API backed by memcached:
 *
 *   PUT    /<key>  store the request body
 *   GET    /<key>  read it back
 *   DELETE /<key>  remove it
 *
 * Start a memcached server on localhost (default port 11211), then:
 *
 *   ./build/examples/memcached/memcached
 *   curl -X PUT -d 'Hello world!' http://127.0.0.1:3003/greeting
 *   curl http://127.0.0.1:3003/greeting
 */

using Valum;
using VSGI;

var app       = new Router ();
// connect to the memcached server, see libmemcached_configuration(3)
var memcached = new Memcached.Context.from_configuration ("--SERVER=localhost".data);

// 'basic' turns the status codes thrown below (ClientError, Success, ...)
// into HTTP responses
app.use (basic ());

// read a value, '404 Not Found' if the key is missing
app.get ("/<key>", (req, res, next, context) => {
	var key = context["key"].get_string ();

	uint32 flags;
	Memcached.ReturnCode error;
	var data = memcached.get (key.data, out flags, out error);

	switch (error) {
		case Memcached.ReturnCode.SUCCESS:
			return res.expand (data);
		case Memcached.ReturnCode.NOTFOUND:
			throw new ClientError.NOT_FOUND ("The key '%s' was not found.", key);
		default:
			throw new ServerError.INTERNAL_SERVER_ERROR (memcached.strerror (error));
	}
});

// store the request body under the key, '201 Created' on success
app.put ("/<key>", (req, res, next, context) => {
	var key = context["key"].get_string ();

	var error = memcached.set (key.data, req.flatten (), 0, 0);

	switch (error) {
		case Memcached.ReturnCode.SUCCESS:
			throw new Success.CREATED ("/%s", key);
		default:
			throw new ServerError.INTERNAL_SERVER_ERROR (memcached.strerror (error));
	}
});

// remove a key, '204 No Content' on success
app.delete ("/<key>", (req, res, next, context) => {
	var key = context["key"].get_string ();

	var error = memcached.delete (key.data, 0);

	switch (error) {
		case Memcached.ReturnCode.SUCCESS:
			throw new Success.NO_CONTENT ("The key '%s' has been successfully deleted.", key);
		case Memcached.ReturnCode.NOTFOUND:
			throw new ClientError.NOT_FOUND ("The key '%s' was not found.", key);
		default:
			throw new ServerError.INTERNAL_SERVER_ERROR (memcached.strerror (error));
	}
});

// serve the application over HTTP on port 3003
Server.@new ("http", handler: app).run ();

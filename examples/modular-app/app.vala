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
 * Split an application into several routers, one per area, each in its own
 * file ('user-router.vala', 'admin-router.vala'), and mount them in a main
 * router.
 *
 *   ./build/examples/modular-app/modular-app
 *
 * then open http://127.0.0.1:3003/.
 */

using Valum;
using Valum.ContentNegotiation;
using VSGI;

var app = new Router ();

// 'basic' turns thrown status codes into HTTP responses and 'accept'
// negotiates the 'Content-Type' of the response
app.use (basic ());
app.use (accept ("text/html"));

// the home page links to both areas
app.get ("/", (req, res) => {
	return res.expand_utf8 (
	"""
	<!DOCTYPE html>
	<html>
	<body>
	<a href="/user/5">View a wonderful user profile</a>
	<a href="/admin/view">Enter administrative business</a>
	</body>
	</html>
	""");
});

// delegate every request below '/user/' and '/admin/' to the corresponding
// router: a router is itself a handler. The sub-routers match on full paths,
// so their routes start with '/user' and '/admin' too.
app.rule (Method.ANY, "/user/*", new UserRouter ().handle);
app.rule (Method.ANY, "/admin/*", new AdminRouter ().handle);

// serve the application over HTTP on port 3003
Server.@new ("http", handler: app).run ();

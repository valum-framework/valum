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
 * Valum is written in Vala, which compiles to C: the very same API can be
 * used from plain C through the generated 'valum.h' and 'vsgi.h' headers.
 *
 *   ./build/examples/c/c
 *
 * then open http://127.0.0.1:3003/.
 */

#include <libsoup/soup.h>
#include <vsgi.h>
#include <valum.h>

/*
 * Handler for 'GET /'.
 *
 * Vala delegates map to a function pointer followed by a 'user_data'
 * argument, so 'next' comes with 'next_user_data'. Errors are reported
 * through the trailing 'GError **' argument and a FALSE return value.
 */
static gboolean
home_handler (VSGIRequest        *req,
              VSGIResponse       *res,
              ValumNextCallback   next,
              void               *next_user_data,
              ValumContext       *context,
              void               *user_data,
              GError            **error)
{
	soup_message_headers_set_content_type (vsgi_response_get_headers (res), "text/plain", NULL);
	return vsgi_response_expand_utf8 (res, "Hello world!", NULL, error);
}

int
main (int argc, char** argv)
{
	/* g_autoptr() unrefs the objects when they get out of scope */
	g_autoptr (ValumRouter) app = NULL;
	g_autoptr (VSGIServer) server = NULL;
	gint ret;

	app = valum_router_new ();

	/* the last three arguments are the handler's user data, its destroy
	 * notify and an optional route name */
	valum_router_get (app, "/", home_handler, NULL, NULL, NULL);

	/* load the 'http' server implementation and set its 'handler' property,
	 * the property list is NULL-terminated like g_object_new() */
	server = vsgi_server_new ("http", "handler", app, NULL);

	/* parse the command line (see '--help') and serve until interrupted */
	ret = vsgi_server_run (server, argv, argc);

	return ret;
}

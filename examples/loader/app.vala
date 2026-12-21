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
 * A handler built as a loadable module.
 *
 * Instead of an executable, the application is a shared library that
 * exposes a 'handler_init' function. The 'vsgi-loader' program (built with
 * the vsgi subproject) loads it, instantiates the handler and serves it:
 *
 *   VSGI_SERVER_PATH=build/subprojects/vsgi/src/servers \
 *   ./build/subprojects/vsgi/bin/vsgi-loader-0.4 \
 *       --directory=build/examples/loader --server=http loader
 *
 * then open http://127.0.0.1:3003/. Options after '--' are forwarded to the
 * server, see '--help'.
 */

using VSGI;

/**
 * Entry point looked up by the loader: it returns the type of the handler to
 * instantiate.
 */
[ModuleInit]
public Type handler_init (TypeModule type_module) {
	return typeof (MyApp);
}

/**
 * A bare VSGI handler: no router, just a function of a request and a
 * response.
 */
public class MyApp : Handler {

	public override bool handle (Request req, Response res) throws Error {
		res.headers.set_content_type ("text/plain", null);
		return res.expand_utf8 ("Hello world!");
	}
}


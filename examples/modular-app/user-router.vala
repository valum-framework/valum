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

using Valum;
using VSGI;

/**
 * Routes of the user area, set up in the constructor so that creating the
 * router is enough to use it.
 */
public class UserRouter : Router {

	construct {
		// '<int:id>' only matches digits, e.g. '/user/5'
		get ("/user/<int:id>", view);
	}

	/**
	 * Greet the user identified in the path.
	 */
	public bool view (Request req, Response res, NextCallback next, Context ctx) throws Error {
		res.headers.set_content_type ("text/plain", null);
		return res.expand_utf8 ("Hello, user %s!".printf (ctx["id"].get_string ()));
	}
}

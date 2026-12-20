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
 * Embed a Lua interpreter and let Lua scripts produce the responses.
 *
 * Lua 5.1 is required, the version described by the 'lua' VAPI shipped with
 * Vala. 'hello.lua' is loaded relative to the working directory, so run the
 * example from the root of the source tree:
 *
 *   ./build/examples/lua/lua
 *
 * then open http://127.0.0.1:3003/ and http://127.0.0.1:3003/hello.
 */

using Lua;
using Valum;
using Valum.ContentNegotiation;
using VSGI;

/**
 * Pop the value returned by the last chunk and convert it to a string.
 *
 * 'do_string' and 'do_file' return 'true' on failure and leave the error
 * message on the stack instead of the result.
 */
string pop_result (LuaVM state, bool failed) throws ServerError {
	var result = state.to_string (-1);
	state.pop (1);
	if (failed) {
		throw new ServerError.INTERNAL_SERVER_ERROR ("Lua error: %s", result);
	}
	return result;
}

var app = new Router ();

// a single interpreter with the standard libraries (string, table, ...); the
// server handles one request at a time, so it can be shared
var vm = new LuaVM ();
vm.open_libs ();

// 'basic' turns thrown status codes into HTTP responses and 'accept'
// negotiates the 'Content-Type' of the response
app.use (basic ());
app.use (accept ("text/plain"));

// run an inline chunk of Lua: the value it returns becomes the response body
app.get ("/", (req, res) => {
	var failed = vm.do_string ("""
		local greetings = {}
		for i, who in ipairs {"world", "Valum", "Lua"} do
			greetings[i] = string.format("Hello %s!", who)
		end
		return table.concat(greetings, "\n")""");
	return res.expand_utf8 (pop_result (vm, failed));
});

// run a Lua script from a file
app.get ("/hello", (req, res) => {
	var failed = vm.do_file ("examples/lua/hello.lua");
	return res.expand_utf8 (pop_result (vm, failed));
});

// serve the application over HTTP on port 3003
Server.@new ("http", handler: app).run ();

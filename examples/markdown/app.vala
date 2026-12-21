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
 * Render Markdown to HTML with discount (libmarkdown 3).
 *
 *   ./build/examples/markdown/markdown
 *
 * then open http://127.0.0.1:3003/.
 */

using Markdown;
using Valum;
using Valum.ContentNegotiation;
using VSGI;

const string SOURCE = """
# Hello world!

This page was written in *Markdown* and rendered by
[discount](https://www.pell.portland.or.us/~orc/Code/discount/).

```
fenced code blocks are enabled
```
""";

var app = new Router ();

// 'basic' turns thrown status codes into HTTP responses and 'accept'
// negotiates the 'Content-Type' of the response
app.use (basic ());
app.use (accept ("text/html"));

app.get ("/", (req, res) => {
	// discount 3 keeps the processing options in a set of flags
	var flags = new Flags ();
	flags.set (Flag.FENCEDCODE);

	// parse the source and compile it to HTML
	var doc = new Document.from_string (SOURCE, SOURCE.length, flags);
	if (!doc.compile (flags)) {
		throw new ServerError.INTERNAL_SERVER_ERROR ("Could not compile the Markdown document.");
	}

	// the HTML is owned by the document, which lives until the end of the
	// handler, so it can be written without a copy
	unowned string html;
	if (doc.document (out html) == -1) {
		throw new ServerError.INTERNAL_SERVER_ERROR ("Could not render the Markdown document.");
	}

	return res.expand_utf8 (html);
});

// serve the application over HTTP on port 3003
Server.@new ("http", handler: app).run ();

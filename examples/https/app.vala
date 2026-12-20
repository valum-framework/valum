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
 * 'Hello world!' served over HTTPS.
 *
 * The TLS certificate and key are the self-signed ones used by the VSGI test
 * suite, so run the example from the root of the source tree:
 *
 *   ./build/examples/https/https
 *
 * then open https://127.0.0.1:3003/ and accept the self-signed certificate
 * (or use 'curl -k'). libsoup needs a GIO TLS backend such as glib-networking.
 */

using Valum;
using Valum.ContentNegotiation;
using VSGI;

public int main (string[] args) {
	var app = new Router ();

	// 'basic' turns thrown status codes into HTTP responses and 'accept'
	// negotiates the 'Content-Type' of the response
	app.use (basic ());
	app.use (accept ("text/plain"));

	app.get ("/", (req, res) => {
		return res.expand_utf8 ("Hello world!");
	});

	// load the certificate and its private key from PEM files
	TlsCertificate tls_certificate;
	try {
		tls_certificate = new TlsCertificate.from_files ("subprojects/vsgi/tests/data/http-server/cert.pem",
		                                                 "subprojects/vsgi/tests/data/http-server/key.pem");
	} catch (Error err) {
		critical (err.message);
		return 1;
	}

	// the 'http' server speaks HTTPS when 'https' is set and a certificate
	// is provided
	return Server.@new ("http", handler: app, https: true, tls_certificate: tls_certificate).run (args);
}

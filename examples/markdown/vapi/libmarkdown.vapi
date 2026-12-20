/* libmarkdown Vala Bindings
 * Copyright 2016 Guillaume Poirier-Morency <guillaumepoiriermorency@gmail.com>
 *
 * Redistribution and use in source and binary forms, with or without
 * modification, are permitted provided that the following conditions
 * are met:
 *
 * 1.  Redistributions of works must retain the original copyright notice,
 *     this list of conditions and the following disclaimer.
 * 2.  Redistributions in binary form must reproduce the original copyright
 *     notice, this list of conditions and the following disclaimer in the
 *     documentation and/or other materials provided with the distribution.
 * 3.  Neither my name (David L Parsons) nor the names of contributors to
 *     this code may be used to endorse or promote products derived
 *     from this work without specific prior written permission.
 *
 * THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS
 * "AS IS" AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT
 * LIMITED TO, THE IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS
 * FOR A PARTICULAR PURPOSE ARE DISCLAIMED. IN NO EVENT SHALL THE
 * COPYRIGHT OWNER OR CONTRIBUTORS BE LIABLE FOR ANY DIRECT, INDIRECT,
 * INCIDENTAL, SPECIAL, EXEMPLARY, OR CONSEQUENTIAL DAMAGES (INCLUDING,
 * BUT NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR SERVICES;
 * LOSS OF USE, DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER
 * CAUSED AND ON ANY THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT
 * LIABILITY, OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN
 * ANY WAY OUT OF THE USE OF THIS SOFTWARE, EVEN IF ADVISED OF THE
 * POSSIBILITY OF SUCH DAMAGE.
 */

/*
 * Bindings for the discount 3 API ('mkdio.h'): processing flags are an
 * opaque set (mkd_flag_t) instead of a bit mask.
 */
[CCode (cheader_filename = "mkdio.h")]
namespace Markdown
{
	public void initialize ();

	[CCode (cname = "markdown_version", array_length = false)]
	public char[] version;

	/**
	 * Processing flags, to be set in a {@link Flags} set.
	 */
	[CCode (cname = "int", cprefix = "MKD_", has_type_id = false)]
	public enum Flag
	{
		NOLINKS,
		NOIMAGE,
		NOPANTS,
		NOHTML,
		NORMAL_LISTITEM,
		TAGTEXT,
		NO_EXT,
		EXPLICITLIST,
		CDATA,
		NOSUPERSCRIPT,
		STRICT,
		NOTABLES,
		NOSTRIKETHROUGH,
		@1_COMPAT,
		TOC,
		AUTOLINK,
		NOHEADER,
		TABSTOP,
		SAFELINK,
		NODIVQUOTE,
		NOALPHALIST,
		EXTRA_FOOTNOTE,
		NOSTYLE,
		DLDISCOUNT,
		DLEXTRA,
		FENCEDCODE,
		IDANCHOR,
		GITHUBTAGS,
		URLENCODEDANCHOR,
		LATEX,
		ALT_AS_TITLE,
		EXTENDED_ATTR,
		HTML5
	}

	/**
	 * A set of {@link Flag}.
	 */
	[Compact]
	[CCode (cname = "mkd_flag_t", cprefix = "mkd_", free_function = "mkd_free_flags")]
	public class Flags
	{
		[CCode (cname = "mkd_flags")]
		public Flags ();
		[CCode (cname = "mkd_copy_flags")]
		public Flags copy ();
		[CCode (cname = "mkd_flag_isset")]
		public bool is_set (Flag flag);
		[CCode (cname = "mkd_set_flag_num")]
		public void set (Flag flag);
		[CCode (cname = "mkd_clr_flag_num")]
		public void clear (Flag flag);
		/**
		 * Set flags by name, e.g. "fencedcode,toc".
		 *
		 * @return the first unknown name, or null on success
		 */
		[CCode (cname = "mkd_set_flag_string")]
		public unowned string? set_from_string (string names);
	}

	[Compact]
	[CCode (cname = "MMIOT", cprefix = "mkd_", free_function = "mkd_cleanup")]
	public class Document
	{
		[CCode (cname = "mkd_in")]
		public Document.from_in (GLib.FileStream file, Flags? flags);
		[CCode (cname = "mkd_string")]
		public Document.from_string (string doc, int size, Flags? flags);
		[CCode (cname = "gfm_in")]
		public Document.from_gfm_in (GLib.FileStream file, Flags? flags);
		[CCode (cname = "gfm_string")]
		public Document.from_gfm_string (string doc, int size, Flags? flags);

		public void basename (string @base);
		public bool compile (Flags? flags);

		public int dump (GLib.FileStream file, Flags? flags, string title);
		[CCode (cname = "markdown")]
		public int markdown (GLib.FileStream file, Flags? flags);
		public int xhtmlpage (Flags? flags, GLib.FileStream file);

		public unowned string? doc_title ();
		public unowned string? doc_author ();
		public unowned string? doc_date ();

		/**
		 * Get the HTML of a compiled document, owned by the document.
		 *
		 * @return the length of the HTML, or -1 on error
		 */
		public int document ([CCode (type = "char**")] out unowned string text);
		public int toc ([CCode (type = "char**")] out unowned string text);
		public int css ([CCode (type = "char**")] out unowned string text);

		public int generatehtml (GLib.FileStream file);
		public int generatetoc (GLib.FileStream file);
		public int generatecss (GLib.FileStream file);

		public void ref_prefix (string prefix);
	}
}

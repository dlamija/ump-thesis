UMP Thesis Template using LaTeX
===============================

The LaTex class for Universiti Malaysia Pahang

-- Noted that it's not fully completed yet!

-- Used at your own risk!

Start your thesis
=================

This repository is a TEMPLATE, not a place to write. Do not clone it and
write inside the clone: your commits would belong to your own copy anyway,
and it is easy to confuse the two.

1. On GitHub, open https://github.com/dlamija/ump-thesis and click
   "Use this template" -> "Create a new repository".
2. Name it for yourself, for example `thesis-<yourname>`, and choose
   Private if you do not want your writing public.
3. Clone YOUR new repository (not this one):

       git clone git@github.com:<you>/thesis-<yourname>.git
       cd thesis-<yourname>

4. Edit `main.tex`, `md/`, `tex/`, `bib/`, and add your images to
   `figures/`. Commit and push to YOUR repository as usual.
5. Run `git remote -v` any time you are unsure which repository you are
   pushing to.

`assets/` is for local files that must not be committed (raw data, private
images); it is git-ignored.

Pulling template updates later: this template changes over time. From your
own repository you can add this one as a second remote and merge a specific
release when you want the newer class:

    git remote add template git@github.com:dlamija/ump-thesis.git
    git fetch template
    git merge template/master     # resolve conflicts in your own content

Never push to `template` (or to this repository) from your thesis.

Description
===========

 Class File for Universiti Malaysia Pahang 
 Thesis Writing
 Following : 
 1. 2017 (April) Thesis_Guidelines_V2.pdf
 - http://ips.ump.edu.my/images/FIELD%20OF%20RESEARCH/Thesis_Guidelines_V2.pdf
 - 2017/04/12 - No reference to this file from Main IPS Website 
 2. 2016 (November) UMP Thesis Template v1.dotx
 - https://drive.google.com/drive/u/2/folders/0B99VRxsmhqOuTnVJbEhMak92cjA
 3. 2016 (February) THESIS_GUIDEBOOK_2016.pdf
 - No longer available online
 4. 2016 Verified Thesis Declaration form IPS.rar  version 1
 - From 'UMP Postgraduate Association' FB Group
 - https://www.facebook.com/groups/806896349436074/permalink/882148958577479/
 - Note : Not Sure about this; Maybe not official
 - Preformated Form for:
	i. Declaration of Thesis and Copyright
  ii. Thesis Declaration Letter
 iii. Student Declaration Form
  iv. Supervisor Declaration Form

Writing workflows
=================

One switch in `main.tex` chooses where the report body comes from:

    \umpWorkflow{latex}      % tex/<name>.tex      <- default
    \umpWorkflow{markdown-luatex}   % md/<name>.md, read by the `markdown` package (LuaLaTeX)
    \umpWorkflow{markdown-pandoc}   % md/<name>.md -> gen/<name>.tex via pandoc

The default is `latex`: `tex/` is committed, so a fresh clone builds with
plain `pdflatex` and no extra tools — which is also what Overleaf can do.

Keep exactly ONE active line; comment out the others with `%`. The class
turns `\umpChapter{introduction}` and `\umpFrontmatter{dedication}` into the
right source call for the selected mode. A missing source file stops the
build with an error naming the expected file.

latex — plain LaTeX (default)
-----------------------------
Write `tex/*.tex`. No Markdown, no pandoc, no pre-generation. Builds
anywhere with pdfLaTeX, including Overleaf.

markdown-luatex — Markdown with LuaTeX (`markdown` package at compile time)
-------------------------------------------------------------------------
Write `md/*.md`. The class loads the `markdown` package and reads `md/` while
compiling. This needs LuaLaTeX (not pdfLaTeX) plus `-shell-escape`;
`.latexmkrc` already enables `-shell-escape` for every engine. Pipe tables
are limited and there is no `longtable`.

markdown-pandoc — md/ -> gen/ before compiling
---------------------------------------------
Write `md/*.md`, generate LaTeX, then compile:

    make md     # md/*.md -> gen/*.tex
    make pdf    # makes gen/ (pandoc mode only), then latexmk -> main.pdf

Choosing markdown-pandoc means running `make md` first (pandoc must be installed),
because `gen/` is git-ignored. `make pdf` only depends on `md` when
`main.tex` selects markdown-pandoc; latex and markdown-luatex build without pandoc.
Supported/pinned pandoc version: 3.1.11.

Advantages of this mode:
 - pipe tables become real `longtable` + `booktabs` (three-line tables,
   caption above, no vertical rules)
 - `[@key]` becomes `\citep{key}` via `--natbib`
 - `#` becomes `\chapter{...}` via `--top-level-division=chapter`

If you cannot run pandoc (for example on Overleaf), use the default `latex`
mode, or run `make md` on a machine that has pandoc and commit the generated
`gen/*.tex` files (remove `gen/` from `.gitignore` in that case).

What works in md/ (markdown-pandoc and markdown-luatex, i.e. Markdown with Pandoc / with LuaTeX)
=============================================

Supported and rendered correctly:

| Markdown | Result |
|---|---|
| `#`, `##`, `###` | chapter / section / subsection, auto-labelled |
| `### Title {#sec:x}` | explicit label, referenceable |
| `*italic*`, `**bold**`, `***both***` | text styles |
| `` `code` `` | `\texttt` |
| `H~2~O`, `x^2^` | subscript / superscript |
| `- bullet`, nested | multi-level lists |
| `1.` with nested `a.` | numbered then alpha lists |
| `- [ ]`, `- [x]` | checkbox / ticked box |
| `Term` + `: Definition` | definition list |
| pipe table + `: Caption {#tab:x}` | numbered table, enters List of Tables |
| `$x$`, `$$...$$` | inline and display maths |
| `> quote` | block quote |
| `[^1]` | real footnote |
| `[@key]`, `@key` | `\citep` / `\citet` (APA round brackets) |
| `![Caption](f.png){#fig:x width=3cm}` | numbered figure, enters List of Figures |
| `[text](https://url)`, `<https://url>` | clickable hyperlink |
| `| line` (line block) | line break without a new paragraph |
| `\textbf{...}`, `{=latex}` blocks | passed through to LaTeX |

All three modes resolve images relative to the **repo root**, so put every
report image in `figures/` and reference it as `figures/name.png`:

    ![The system architecture](figures/architecture.png){#fig:arch}

Keep the path relative (never `/figures/...` or `../figures/...`) so it works
the same in every mode and on Overleaf. `figures/` is committed, like `tex/`.

Note: pandoc 3.2.1+ wraps images in `\pandocbounded` (to keep them inside the
text block); `main.tex` defines that command, and pandoc 3.1.11 (the CI pin)
does not emit it. Both versions therefore work.

Needs one preamble line already present in `main.tex`:

    \usepackage{soul}     % supplies \st, which pandoc emits for ~~strikethrough~~

Do NOT rely on these — they fail in ways students find confusing:

- **YAML metadata** (`---` / `title:` / `author:` / `---` at the top of a
  file) is DROPPED when converting a chapter fragment. Put front-matter in
  `main.tex`, not in the chapter file.
- **Fenced divs** (`::: {.note}`) keep their body text but lose all styling —
  no box, no colour. Use a `{=latex}` block with `tcolorbox` if you need a
  real callout.
- **Raw LaTeX that needs an unloaded package** (`\SI{5}{\metre}` from `siunitx`,
  `\rowcolor`, `\multicolumn` outside a `{=latex}` block) stops the build with
  "Undefined control sequence". The class loads: `newtx`, `geometry`,
  `hyperref`, `booktabs`, `longtable`, `graphicx`, `tabularx`, `caption`,
  `enumitem`, `tocloft`, `tikz`, `amssymb`, `soul`. Anything else must be added
  to `main.tex` first, or written inside a `{=latex}` block.
- **Tables with merged cells, coloured columns, or images inside cells** are
  not expressible as a pipe table. Fall back to a `{=latex}` block.

Raw LaTeX escape hatch
----------------------
All three workflows accept a fenced block that passes straight through:

    ```{=latex}
    \begin{equation}
    L = -\frac{1}{n}\sum_{i=1}^{n} y_i \log \hat{y}_i
    \end{equation}
    ```

Use it for TikZ diagrams, `\addsymbol`, `enumlist`, and anything Pandoc
or the markdown package does not understand.


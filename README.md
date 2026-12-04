UMP Thesis Template using LaTeX
===============================

The LaTex class for Universiti Malaysia Pahang

-- Noted that it's not fully completed yet!

-- Used at your own risk!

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

Markdown workflows
==================

Three ways to write the report body. Choose one in `main.tex`.

(A) Pandoc — DEFAULT
---------------------
Write `md/*.md`, then generate LaTeX into `gen/` before compiling:

    make md     # md/*.md  -> gen/*.tex
    make pdf    # make md, then latexmk -> main.pdf

`main.tex` uses `\input{gen/introduction}` etc. The generated files are
git-ignored: run `make md` once after cloning.

Advantages over the markdown package:
 - pipe tables become real `longtable` + `booktabs` (three-line tables,
   caption above, no vertical rules)
 - `[@key]` becomes `\citep{key}` via `--natbib`
 - `#` becomes `\chapter{...}` via `--top-level-division=chapter`
 - no `-shell-escape` needed at compile time

Requires `pandoc` (tested with 3.14) and `longtable` in the preamble.

(B) markdown package — at compile time
--------------------------------------
Uncomment `\usepackage[...]{markdown}` in `main.tex` and use
`\markdownInput{md/introduction.md}`. Needs `-shell-escape` on every
pdflatex run (already set in `.latexmkrc`). Simpler, but pipe tables are
limited and there is no `longtable`.

(C) Fully LaTeX
---------------
Write `tex/*.tex` and use `\input{tex/introduction}`. No Markdown, no
Pandoc, no shell-escape.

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


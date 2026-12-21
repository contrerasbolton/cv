# Personal Academic Curriculum Vitae

**English** | [Español](README.es.md)

Academic CV in LaTeX (moderncv + multibib), in Spanish and English, built from
a single source. It produces eight PDFs:

| Document               | Source              | Contents                                         |
|------------------------|---------------------|--------------------------------------------------|
| `cv_es`, `cv_en`       | `CV.tex`            | full CV                                          |
| `shortCV_es`, `shortCV_en` | `CV.tex`            | short CV (selected publications, fewer sections) |
| `pub_es`, `pub_en`     | `publicaciones.tex` | reviews, metrics and list of publications        |
| `tesis_es`, `tesis_en` | `tesis.tex`         | supervised theses                                |

The language and the short version are taken from the document name: names
ending in `_es` are in Spanish, and names starting with `shortCV` produce the
short version.

## Requirements

- TeX Live with LuaLaTeX and BibTeX (tested with TeX Live 2025).
- Packages: moderncv (`casual` style), babel (Spanish and English), natbib,
  multibib, etaremune, academicons, fontawesome5 (loaded by moderncv),
  booktabs, needspace, microtype, geometry, footmisc, etoolbox, xstring.
- Bash, for `compile.sh` and `git.sh`.

## Building

```bash
./compile.sh                 # all documents, in parallel
./compile.sh cv_es pub_en    # only the given ones
./compile.sh -s              # one at a time (if memory is low)
./compile.sh clean           # delete build/
```

Each document is built in `build/<document>/` (lualatex → bibtex → lualatex,
with extra passes when needed) and the final PDF is copied to this folder. The
script then prints the page count and any BibTeX warnings.

The `english.bst` and `spanish.bst` styles are not edited directly:
`compile.sh` generates them in `build/bst/` from the `bst/` folder, so build
with `compile.sh`. To use an editor (TeXstudio, Overleaf, …), run
`./compile.sh` once first and point BibTeX to `build/bst/`.

`./git.sh` commits the sources with the message "Updated <month>, <year>" (it
can be changed) and asks whether to push to GitHub. PDFs are not versioned.

## Files

| File                   | Contents                                                      |
|------------------------|---------------------------------------------------------------|
| `preamble.tex`         | shared preamble: packages, personal data, links and macros    |
| `CV.tex`               | CV contents                                                   |
| `supervision.tex`      | summary of supervised theses                                  |
| `reviews.tex`          | reviews for journals, conferences and grant agencies          |
| `metrics.tex`          | metrics table; reads `citations.txt`                          |
| `papers.tex`           | publication lists                                             |
| `publicaciones*.bib`   | publications: `Sometido` (submitted), `Revista` (journals), `Libro` (book chapters), `Proceeding`, `Conferencia` (other conferences) |
| `supervisor*.bib`      | finished theses: `Pregrado` (undergraduate), `Master`, `Doctorado` (Ph.D.) |
| `citations.txt`        | exported metrics (see below)                                  |
| `bst/cv.bst.in`        | shared bibliography style                                     |
| `img/udec.png`         | Universidad de Concepción coat of arms (black and white), icon of the UdeC profile |
| `bst/english.lang`, `bst/spanish.lang` | per-language text: style words, months, cities, programs, thesis titles and journals |

## Main macros

| Macro                    | Purpose                                                        |
|--------------------------|----------------------------------------------------------------|
| `\tr{español}{English}`  | text depending on the document language                        |
| `\short{short}{full}`    | text depending on whether this is the short or full version    |
| `\myurl{url}`            | link that shows the URL itself                                 |
| `\myurls{url}{text}`     | link with text                                                 |
| `\profile{icon}{url}{text}` | icon plus linked text, as in "Academic profiles" (empty url: plain text) |
| `\monthyear`             | current month and year, in the document language               |
| `\review{type}{n}{url}{name}` | one review entry; see `reviews.tex`                       |
| `\metric{source.field}`  | a value from `citations.txt`, e.g. `\metric{google.citations}` (sources: `google`, `wos`, `scopus`, `researchgate`; fields: `articles`, `articles5`, `citations`, `hindex`) |
| `\pdfmeta{title}`        | title in the PDF properties (publications and theses)          |

Contact details and profile links (`\urlScholar`, `\urlOrcid`, …) and the
identifiers shown in "Academic profiles" (`\idOrcid`, `\idScopus`,
`\idResearcherID`, `\idLinkedin`, `\idGithub`) are in `preamble.tex`. So is the current position (`\cargo`, `\cargodesde`,
`\departamento`, `\universidad`, `\oficina`), used in "Contact information"
and "Current position": when it changes, edit it there and add the previous
position to "Past positions".

## Common tasks

### Add a publication

1. Add it to the matching `.bib` file. Lists are printed in file order and
   numbered in descending order, so the newest entry goes at the end.
2. The key must be unique across **all** `.bib` files. Convention:
   `Contreras<year><letter>` for journals, `Contreras<year>C<letter>` for
   conferences and proceedings, and `Contreras<year>S<letter>` for submitted
   papers.
3. Write the name as `C. Contreras-Bolton`, without `\bf`. The style puts the
   name and the year of the owner's publications in bold.
4. For indexed journals, add the quartile and impact factor:
   `wos = {Q1, IF: 7.2}`. It is printed as "Indexed in WoS, Q1, IF: 7.2".
5. For proceedings, `note = isi` or `note = scopus` adds the indexing link.

```bibtex
@article{Contreras26c,
  author  = {A. Author and C. Contreras-Bolton and B. Author},
  title   = {Article title},
  journal = ejor,
  year    = {2026},
  volume  = {330},
  number  = {1},
  pages   = {1--15},
  doi     = {10.1016/j.ejor.2026.01.001},
  wos     = {Q1, IF: 6.0}
}
```

### Add a journal with a link

The `journal` field can be plain text or a macro with a link (`ejor`, `eswa`,
`cor`, …). To create a new macro, add it to **both** `bst/english.lang` and
`bst/spanish.lang`:

```
MACRO {ejor} {"\myurls{https://www.sciencedirect.com/journal/european-journal-of-operational-research}{European Journal of Operational Research}"}
```

### Move a paper from submitted to published

Move the entry from `publicacionesSometido.bib` to `publicacionesRevista.bib`:

- remove `note = submitted`;
- add volume, pages and DOI;
- drop the `S` from the key.

In `publicacionesSometido.bib`, entries are hidden by commenting them out
(`%article{...`).

### Add a finished thesis

In `supervisorPregrado.bib` (`@misc`) or `supervisorMaster.bib`
(`@mastersthesis`). The title is a macro (`BSC37`, `MSC10`, …) that must be
defined in both `.lang` files with the translated title. The same applies to
the program (`ICI-UDEC`, `MII-UDEC`, …) and the co-supervisor (`coAdvisorJO`,
…), which goes in `address`.

```bibtex
@misc{tesis37,
  author       = {\myurls{https://www.linkedin.com/in/...}{First Last}},
  title        = BSC37,
  howpublished = ICI-UDEC,
  address      = coAdvisorJO,
  year         = 2026,
  note         = {link: \myurls{https://...}{repositorio.personal}},
}
```

Totals of finished theses are counted from the `.bib` files automatically.

### Update data kept by hand

- **Reviews** (`reviews.tex`): one line per journal or event,
  `\review{journal|conference|project}{count}{url}{name}`. The total and the
  sorted list are computed automatically, and lines with 0 are skipped.
- **Metrics** (`citations.txt`): 16 numbers, one per line, in this order:
  Google Scholar, WoS, Scopus and ResearchGate, and for each source: articles,
  articles in the last 5 years, citations and h-index. If a number is missing
  or not numeric, LaTeX warns and prints `??`.
- **Ongoing theses and committees** (`supervision.tex`): `\PTp`, `\MTp`, `\DTp`
  (ongoing) and `\MTr`, `\TMr`, `\TDr` (reviewed as committee member).

### Choose the selected publications of the short CV

The short CVs list a selection of journal articles instead of all
publications. Edit the keys in `\selectedkeys` at the top of `CV.tex`,
**from oldest to newest**: they are printed in reverse order, newest first, as
in the full CV. The section title shows the count ("10 of 26 journal
articles") automatically.

### Add or change CV text

All visible text goes inside `\tr{…}{…}` so it appears in both languages.
Anything that must not appear in the short CV goes in the second argument of
`\short{}{…}`.

## Troubleshooting

- **`ERROR <document> (LaTeX)`**: `compile.sh` prints the first lines of the
  error. The full log is in `build/<document>/<document>.log`.
- **BibTeX warnings**: they are in `build/<document>/*.bibtex.log`. Usually a
  missing required field or a macro not defined in the `.lang` files.
- **Reference shows `??` or is missing**: check that the key is not repeated in
  another `.bib` file and that the macro used (`journal = xyz`) exists in both
  `.lang` files.
- **Odd results after many changes**: run `./compile.sh clean` and build again.

## License

LaTeX Project Public License 1.3c (see the header of the `.tex` files).

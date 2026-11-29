<p align="center">
  <img src="figures/tongjithesis.png" alt="TongjiThesis" width="550">
</p>

<p align="center">
  <a href="https://github.com/TJ-CSCCG/TongjiThesis/actions/workflows/ci.yml"><img src="https://github.com/TJ-CSCCG/TongjiThesis/actions/workflows/ci.yml/badge.svg" alt="CI"></a>
  <a href="https://github.com/TJ-CSCCG/TongjiThesis/releases"><img src="https://img.shields.io/github/v/release/TJ-CSCCG/TongjiThesis?label=Release" alt="Release"></a>
  <a href="https://www.overleaf.com/latex/templates/tongjithesis-tongji-university-thesis-template/tfvdvyggqybn"><img src="https://img.shields.io/badge/Overleaf-Template-138A07" alt="Overleaf"></a>
  <a href="https://www.latex-project.org/lppl/lppl-1-3c/"><img src="https://img.shields.io/badge/License-LPPL--1.3c-blue" alt="License"></a>
  <a href="https://github.com/TJ-CSCCG/TongjiThesis/stargazers"><img src="https://img.shields.io/github/stars/TJ-CSCCG/TongjiThesis?style=flat" alt="Stars"></a>
  <img src="https://img.shields.io/badge/TeX%20Live-2026-blue" alt="TeX Live 2026">
</p>

<p align="center">
  English | <a href="README.md">中文</a>
</p>

LaTeX template for Tongji University undergraduate theses (designs) and master's and doctoral theses.

> [!NOTE]
> Full sample PDFs: [Release page](https://github.com/TJ-CSCCG/TongjiThesis/releases), or run `texdoc tongjithesis` on a computer with TeX Live. Detailed option documentation is in the compiled template guide (Chapter 1).

---

## Quick Start

| Method             | Description                                                                                                                                             |
| ------------------ | ------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Overleaf**       | [Open the latest version in Overleaf](https://www.overleaf.com/docs?engine=xelatex&main_document=main.tex&snip_uri=https://github.com/TJ-CSCCG/TongjiThesis/releases/latest/download/TongjiThesis-overleaf.zip) to create a project in one click; see [Using Overleaf](#using-overleaf) |
| **Local**          | Install [TeX Live 2026+](https://tug.org/texlive/quickinstall.html), clone the repo, run `make`                                                         |
| **GitHub Actions** | Create a private repository from the template; each push [builds the thesis and forms for download](#compiling-in-github-actions) |

> [!TIP]
> This template is tested against **TeX Live 2026** in CI. If you encounter unexplained compilation errors locally, please check and upgrade your TeX Live to 2026 first.
>
> The bibliography follows GB/T 7714-2025. If the build reports the `gb7714-2025` style or `gbt7714-2025-numeric.bst` as *not found*, your local `biblatex-gb7714-2015` / `gbt7714` packages predate the 2025 styles — update them (requires TeX Live ≥ 2026):
>
> ```bash
> tlmgr update --self                         # run first if tlmgr asks to self-update
> tlmgr update gbt7714 biblatex-gb7714-2015
> ```
>
> On macOS / Linux system-wide installs, prefix the commands with `sudo`; on Windows, run them from an **Administrator** command prompt (no `sudo`). MiKTeX users: update these packages via the MiKTeX Console instead.

## Usage

### Online Use

#### Using Overleaf

[Open the latest version in Overleaf](https://www.overleaf.com/docs?engine=xelatex&main_document=main.tex&snip_uri=https://github.com/TJ-CSCCG/TongjiThesis/releases/latest/download/TongjiThesis-overleaf.zip): the link always points to the latest release's project file (`TongjiThesis-overleaf.zip`), and after you log in Overleaf creates a project with XeLaTeX and `main.tex` as the main file.

> [!IMPORTANT]
> - The compiler must be `XeLaTeX` or `LuaLaTeX` and the main file `main.tex`; `pdfLaTeX` is not supported.
> - If the build reports a bibliography style as not found, choose TeX Live 2026 or newer under **Menu → Settings → TeX Live version**.
> - Overleaf's free plan limits compile time, and a full thesis may time out. Comment out the chapters you are not working on in `main.tex`, or compile locally or with GitHub Actions.
> - To use the Zhongyi fonts of the Word template, upload the font files from `windows.zip` to a `fonts` folder in the project; see [Font Selection](#font-selection).

The version in Overleaf's [template gallery](https://www.overleaf.com/latex/templates/tongjithesis-tongji-university-thesis-template/tfvdvyggqybn) is updated only after Overleaf reviews it and may lag behind the latest release; you can also download this repository via `Code | Download ZIP` and drag the ZIP into Overleaf.

#### Compiling in GitHub Actions

You can compile the thesis on GitHub without installing TeX:

1. On this repository's page, click **Use this template → Create a new repository** and choose **Private**. A fork cannot be made private, so a draft in a fork is visible to everyone; write your thesis in a private repository.
2. Edit and push your sources in the new repository (for example `chapters/metadata.tex`) and the `Thesis` workflow compiles them. You can also run it from **Actions → Thesis → Run workflow** and choose the branch that holds your thesis.
3. Open the run and download the PDFs under **Summary → Artifacts**. Each archive is named after the document it holds and is kept for 30 days:

| File you need | Artifact |
| --- | --- |
| Thesis (`main.tex`) | `thesis` |
| Task book | `taskbook` |
| Proposal | `proposal` |
| Midterm report | `midterm` |
| Master's or doctoral thesis (`graduate.tex`) | `graduate` |
| Spine of the thesis (`spine.tex`) | `spine` |

The `Thesis` workflow uses the Zhongyi fonts of the Word template (`make fonts`) and runs on one Linux machine, so a run takes a few minutes. In a private repository the runs count against your account's [free GitHub Actions minutes](https://docs.github.com/en/billing/concepts/product-billing/github-actions), which are ample for a thesis. When a build fails, open the **Show the errors** step of the `thesis` job and read the first error it lists.

The repository's other workflows (`CI`, `Publish` and the rest) run only in TJ-CSCCG/TongjiThesis and skip themselves in your copy.

### Local Use

#### Installing TeX Distribution

Install TeX Live (Windows, Linux) or MacTeX (macOS) following the [official quick install guide](https://tug.org/texlive/quickinstall.html).

#### Building the Project

We recommend building via the command line. VS Code LaTeX Workshop is also supported.

##### Command Line

###### Makefile (Linux/macOS)

```shell
make all                # compile main.pdf
make ENGINE=$ENGINE all # use $ENGINE (where $ENGINE=-xelatex or -lualatex) to compile main.pdf
make clean              # remove intermediate files
make cleanall           # remove all intermediate files (including .pdf)
make wordcount          # word count
make taskbook           # compile taskbook.pdf (task book)
make proposal           # compile proposal.pdf (opening report)
make midterm            # compile midterm.pdf (mid-term report)
make forms              # compile taskbook.pdf, proposal.pdf, and midterm.pdf
make graduate           # compile graduate.pdf (master's or doctoral thesis)
make spine              # compile spine.pdf (the thesis's spine)
make update             # update the template's files to the latest release (see below)
```

###### Batchfile (Windows)

```bat
.\make.bat                # the same to "make.bat thesis"
.\make.bat thesis         # compile main.pdf
.\make.bat thesis $ENGINE # use $ENGINE (where $ENGINE=-xelatex or -lualatex) to compile main.pdf
.\make.bat clean          # clean all work files by latexmk -c
.\make.bat cleanall       # clean all work files and all output PDFs by latexmk -C
.\make.bat wordcount      # wordcount
.\make.bat taskbook       # compile taskbook.pdf (task book)
.\make.bat proposal       # compile proposal.pdf (opening report)
.\make.bat midterm        # compile midterm.pdf (mid-term report)
.\make.bat forms          # compile taskbook.pdf, proposal.pdf, and midterm.pdf
.\make.bat graduate       # compile graduate.pdf (master's or doctoral thesis)
.\make.bat spine          # compile spine.pdf (the thesis's spine)
.\make.bat update         # update the template's files to the latest release (see below)
.\make.bat help           # read the manual
```

##### Using VS Code and LaTeX Workshop Plugin

Install the LaTeX Workshop plugin, then **open this project's root directory directly** (the `TongjiThesis` folder — otherwise `.vscode/settings.json` won't take effect). Open `main.tex`, select `Recipe: latexmk (xelatex)` from the TeX sidebar panel, or save to trigger auto-compilation.

##### Using in Docker

For detailed usage, see [TongjiThesis-env](https://github.com/TJ-CSCCG/TongjiThesis-env).

### Updating the Template

An update replaces only the files the template brings and a writer has no need to edit: `style/`, `latexmkrc`, `Makefile`, `make.bat` and the others in [`scripts/template-files.txt`](scripts/template-files.txt). Your own `main.tex`, `chapters/`, `bib/` and the rest stay as they are. Choose the way that matches your setup:

- **Locally**: run `make update` in the project's root folder (Windows: `.\make.bat update`). It downloads `TongjiThesis-update.zip` from the latest release, checks it against the SHA-256 GitHub gives for it, backs up each file it replaces or removes in `.template-backup/<old version>/`, and then prints the change of version and a link to the release notes (it needs `curl` and `unzip`; on Windows, the PowerShell that comes with the system). When you changed a template file that the new version also changes, it lists those files and stops without changing anything; to replace them anyway, run `make update FORCE=1` (`.\make.bat update force`). To update to a given version: `make update VERSION=vX.Y.Z` (`.\make.bat update vX.Y.Z`).
- **A private copy made with "Use this template", or a fork**: `make update` works here too; commit the result. With git alone:

  ```bash
  git remote add upstream https://github.com/TJ-CSCCG/TongjiThesis.git
  git fetch upstream --tags
  git restore --source=vX.Y.Z --staged --worktree -- $(git show vX.Y.Z:scripts/template-files.txt | grep -v '^#')
  git commit -m "chore: update TongjiThesis to vX.Y.Z"
  ```

  `git restore` makes these paths match vX.Y.Z exactly, so it also deletes the files in them that the new version does not have, the files you committed in `style/` yourself (a custom font set, for example) among them; bring those back with `git restore --source=HEAD --staged --worktree -- <file>` before you commit. Do not `git merge` upstream: a copy made from the template shares no history with it, so a merge conflicts on every example file (`main.tex`, `chapters/` and the rest), and in a fork a merge brings upstream's edits to the example chapters into your thesis.
- **Overleaf**: download [`TongjiThesis-update.zip`](https://github.com/TJ-CSCCG/TongjiThesis/releases/latest/download/TongjiThesis-update.zip) from the latest release, unzip it, and upload its files and folders to the project's root, keeping the folder structure and replacing the files of the same name.

Projects made from v1.7.0 or earlier have neither `make update` nor the hashes of their template files. The first time, take `scripts/update.sh` (Windows: `scripts/update.ps1`) out of `TongjiThesis-update.zip`, put it in the project's `scripts/` folder, and run `bash scripts/update.sh --force` in the project's root (Windows: `powershell -ExecutionPolicy Bypass -File scripts\update.ps1 force`), which also backs up each file it replaces in `.template-backup/`; or use the git commands above. `make update` works from then on. After updating, read the notes of each version after yours in the [CHANGELOG](CHANGELOG.md) (the "Note" items above all), run `make cleanall`, compile again, and check what changed in the output.

TeX Live 2026 and later also carry the class (`tlmgr update tongjithesis`). The project's `style/` folder takes precedence over the TeX Live copy, so a thesis always uses the copy in its project and cannot change by surprise when the system updates.

### Template Configuration

#### Document Class Options

Configure in `main.tex` via `\documentclass`:

```latex
\documentclass[
  doctype=thesis,       % Document type: thesis body (default); taskbook/proposal/midterm — see "Task Book / Opening Report / Mid-term Report" below
  oneside,              % One-sided printing (default); use twoside for double-sided printing
  degree=bachelor,      % Degree: bachelor (default) / master / doctor; see "Master's and Doctoral Theses" below
  field=science,        % Major category: science = engineering/sciences (default) / humanities
  language=chinese,     % Writing language: chinese (default) / english; see "Theses in English" below
  bibstyle=auto,        % Bibliography: auto (default; numeric in Chinese, author-year in English) / numeric / authoryear
  algo=algpseudocode,   % algpseudocode (default): algorithm+algorithmicx; algorithm2e: standalone algorithm2e package
  minted=false,         % true: minted highlighting (needs Python+Pygments); false: listings (default)
  biblatex=true,        % true: biblatex+biber (default); false: bibtex+gbt7714
  fontset=auto,         % Font set: auto (default) picks the installed set closest to the Word template's fonts; see "Font Selection" below
  times=false,          % true: system Times New Roman; false: newtx (default)
  fullwidthstop=circle, % Period style: circle keeps "。" (default) / dot replaces with "．"
  blind=false,          % true: the version for blind review; see "Blind Review" below
  pdfa=false,           % true: PDF/A-2b output (long-term archiving); needs the pdfmanagement and colorprofiles packages
]{tongjithesis}

\tjbibresource{bib/note.bib}  % Bib database (supports multiple, comma-separated); styled per GB/T 7714-2025
```

> [!NOTE]
> Economics & Management: class of 2026 may choose `field=science` (recommended) or `field=humanities`; from class of 2027 onward, use `field=science` uniformly.

An option given a value it does not have stops the compilation with an error that lists the valid values.

#### Thesis Information

The information the cover, the info page and the 3 forms need is set with `\tjsetup` in `chapters/metadata.tex`:

```latex
\tjsetup{
  school     = 计算机科学与技术学院,
  student-id = 2654321,
  author     = 张同舟,
  date       = 2027-06-01,
}
```

The compiled template guide (chapter 1, "填写论文信息") lists every key. The commands of v1.6.0 and earlier, such as `\school`, `\student` and `\thesistitle`, still work and warn with the key to use instead.

### Task Book / Opening Report / Mid-term Report

Beyond the thesis body (`main.tex`), the template also provides 3 standalone, independently compilable official administrative documents, sharing the school/major/student/topic information in `chapters/metadata.tex` (the advisor is a handwritten signature slot on all 3 forms and is not prefilled):

| Document                    | Entry file      | Build command                            |
| --------------------------- | --------------- | ----------------------------------------- |
| Task book (任务书)          | `taskbook.tex`  | `make taskbook` / `.\make.bat taskbook`   |
| Opening report (开题报告)   | `proposal.tex`  | `make proposal` / `.\make.bat proposal`   |
| Mid-term report (中期报告)  | `midterm.tex`   | `make midterm` / `.\make.bat midterm`     |

Build all 3 at once: `make forms` / `.\make.bat forms`. The task book's duration (in weeks) is computed automatically from the `start-date` and `end-date` keys of `\tjsetup` (such as `start-date = 2026-09-01`), so it needs no manual entry. See the compiled template guide for details.

### Master's and Doctoral Theses

`graduate.tex` typesets a master's thesis (`degree=master`); change it to `degree=doctor` for a doctoral thesis. The format follows the graduate school's [writing guide for graduate theses](https://gs.tongji.edu.cn/info/1063/1754.htm) (《同济大学研究生学位论文写作参考指南》, October 2025) and the sample document the graduate school published with it (31 October 2025). Each degree evaluation subcommittee may set its own format, and where your college has its own rules, they take precedence.

- The thesis information goes in `chapters/graduate/metadata.tex`: besides the title, name and advisor, the degree type `degree-type` (`academic`, `professional`, or `equivalent-academic` and `equivalent-professional` for the academic and professional degrees of equivalent-education applicants), the discipline category, the first-level discipline or professional degree category, the second-level discipline or professional field, the research direction, a co-advisor or industry mentor, a joint training institution, a funding project (`funding-en` for the English cover), a secrecy level, an image of the official cover mark (`logo`; without it the cover shows the template's vector mark laid out as in the example: the emblem, the calligraphic 同济大学 and the English name), and the English cover's fields. Two advisors both go in `advisor`.
- The thesis consists of the Chinese cover, the English cover, 摘要, Abstract, the table of contents, an optional list of symbols, the chapters, the references, the appendices, the acknowledgements, the curriculum vitae and publications, and the originality declaration with the copyright authorization; `chapters/graduate/` holds samples of the list of symbols, the acknowledgements and the curriculum vitae.
- Printed two-sided from 摘要 on: with `twoside`, each of the two covers is followed by a blank page and each part starts on a recto; add `openany` to start parts on the next page, with fewer blank pages.
- `\MakeDeclarations` typesets the originality declaration and the copyright authorization, or inserts the signed and scanned PDF given as `declarations-file`; `\tjpublications` lists your own publications from the `.bib` in the reference format (`biblatex=true`) and drops their authors in the blind version.
- `spine.tex` (`doctype=spine`) makes the spine of the printed copy.
- Build with `make graduate` / `.\make.bat graduate`, and the spine with `make spine` / `.\make.bat spine`. In Overleaf, choose `graduate.tex` as the main document in the menu.

See the compiled template guide (chapter 1, "研究生学位论文") for details.

### Theses in English

A thesis may be written in English when the program is taught in English, and Chinese students who complete their thesis abroad in a dual-degree program may write it in a foreign language; international students in programs taught in Chinese write in Chinese (section 1 of the writing specification). With `language=english`, the template follows item (14) of section 4 of the specification, its reference for theses written in English: Latin text in Times New Roman, English formats for the table of contents, headings, abstracts, captions and cross-references, and a bibliography headed "Bibliography" that lists Chinese and English works together by author and year. The cover, the information page and the Chinese abstract stay in Chinese.

`main-en.tex` is a complete English sample (chapters in `chapters/en/`, bibliography in `bib/note-en.bib`); build it with `make english` / `.\make.bat english`; on Overleaf, choose `main-en.tex` as the main document in the menu. The sample also shows the `tjquote` environment for block quotations and the `tjsummary` environment for the Chinese summary a dual-degree thesis attaches. For a numeric bibliography, set `bibstyle=numeric`. The three forms and the spine stay in Chinese; with `degree=master|doctor` the graduate format stays and only the names turn English. See the section on English theses in chapter 1 of the compiled guide.

### Font Selection

The default `fontset=auto` picks the installed font set whose glyphs are closest to the Zhongyi fonts the Word template uses (SimSun, SimHei, KaiTi, FangSong), and names the set it chose in the compilation log:

1. `windows`: the Zhongyi fonts themselves (shipped with Windows, or placed in the project's `fonts/` folder);
2. `founder`: Founder ShuSong, Hei, Kai and FangSong (free to download from Founder, or placed in `fonts/`);
3. `fandol`: the Fandol fonts (shipped with older TeX Live and with Overleaf; withdrawn by their authors and due to leave TeX Live);
4. `texlive`: free fonts shipped with TeX Live (LXGW Neo ZhiSong, LXGW Neo XiHei, AR PL KaitiM GB, LXGW Zhuque Fangsong).

The compilation warns when it does not pick `windows`. To use the same fonts as the Word template:

- **Local compilation**: run `make fonts` (Windows: `.\make.bat fonts`) to download the Zhongyi fonts into the project's `fonts/` folder. `make fonts FONTSET=founder` (Windows: `.\make.bat fonts founder`) downloads the Founder fonts. The fonts come from the releases of [cjk-fonts-for-ctex](https://github.com/TJ-CSCCG/cjk-fonts-for-ctex).
- **Overleaf**: download `windows.zip` from the [latest cjk-fonts-for-ctex release](https://github.com/TJ-CSCCG/cjk-fonts-for-ctex/releases/latest), unzip it, and upload the font files into a folder named `fonts` in your project.

You can also name a set directly: `windows`, `founder`, `adobe`, `mac` (Songti SC and the other macOS fonts), `fandol` or `texlive`. The `fontdir` option sets the folder holding font files (default `fonts/`): `windows`, `founder`, `adobe` and `fandol` load their files from it when they are there, otherwise their fonts are looked up by name on the system; `mac` and `texlive` always use the system's or TeX Live's fonts. `fontset=auto` chooses a set only when all four of its fonts are present.

Chinese fonts have no italics, so the template uses Kai instead. The sets without a real bold Song and Hei (`windows`, `founder`, `adobe`, `texlive`) fake bold by stroking the outlines, with the same stroke width as Word (1/35 of the font size).

> [!NOTE]
> The fonts' copyright belongs to their owners; use them under their licences. After installing fonts on Linux, run `fc-cache -fv` to refresh the font cache.

### Blind Review

When an anonymized thesis is required (for example, a blind review organized by your college), change `blind=false` to `blind=true` and recompile instead of editing the content by hand:

- the cover keeps its fields but leaves the student's name, student ID and advisor blank, and the task book, opening report and mid-term report leave the name and student ID blank;
- the acknowledgements are left out (`\tjblind{\input{chapters/ack}}{}` in `main.tex`);
- the PDF's document properties name no author.

Mark other identifying text with `\tjblind{<official text>}{<blind text>}`, for example `\tjblind{National Natural Science Foundation of China (12345678)}{a funded project}`; list your own publications by author position only. The plagiarism-check upload and the spot checks of an undergraduate thesis require the official version (同济本〔2021〕33号; Shanghai's spot checks take the archived original), so do not use the blind version for them.

The blind version of a master's or doctoral thesis follows the graduate school's rules for blind-review copies (《同济大学研究生学位论文送盲审印刷格式的统一要求》): the covers leave the name, student ID, advisors and joint training institution blank and omit the funding project, the acknowledgements keep only their heading, and the declarations stay unsigned. The spine is a document of its own: set `blind=true` in `spine.tex` as well, and it names no author. Write the blind version of the curriculum vitae and publications with `\tjblind` (see `chapters/graduate/resume.tex`). A graduate thesis's plagiarism-check copy is the same as its blind-review copy, that is, the blind version.

### Code Highlighting & Algorithm Typesetting

#### Code Highlighting

1. **`listings`** (default): Pure LaTeX, no external dependencies. Suitable for most use cases.
2. **`minted`**: Python-based (Pygments) with richer syntax highlighting. Set `minted=true` in `main.tex` to enable. Requires Python 3.11–3.13 with `pygments` installed (`pip install pygments`). With several Python versions installed, minted uses the first `python` on PATH, so put the one with Pygments first; see the [FAQ](docs/faq.md).

#### Algorithm Typesetting

1. **`algpseudocode`** (default): Uses `algorithm` + `algorithmicx` + `algpseudocode` packages with `\State`, `\If`, `\For` commands.
2. **`algorithm2e`**: Standalone `algorithm2e` package with a different syntax. Set `algo=algorithm2e` in `main.tex` to switch.

## Contributing & Project History

See [CONTRIBUTING.md](CONTRIBUTING.md). Architecture notes and development conventions for AI coding agents live in [AGENTS.md](AGENTS.md).

## License

This project uses the [LPPL-1.3c license](https://www.latex-project.org/lppl/lppl-1-3c/). See [LICENSE](https://github.com/TJ-CSCCG/TongjiThesis/blob/master/LICENSE).

## Contact

For build and usage problems, see the [FAQ](docs/faq.md#english) first.

For questions, please use [Discussions](https://github.com/TJ-CSCCG/TongjiThesis/discussions).

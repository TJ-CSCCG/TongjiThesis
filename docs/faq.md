# 常见问题 | FAQ

本页收录写作者反复遇到的编译与使用问题，每条给出现象（有报错时附原文）、原因、解决办法和相关 Issue。这里没有你的问题时，使用问题请到 [Discussions][qa] 提问，确认是模板的 Bug 再[提交 Issue][new-issue]。

Problems writers run into again and again, each with the symptom (the exact error text where there is one), the cause, the fix and the issues behind it. The English version follows the Chinese one: [English](#english).

## 中文

### 版本与安装

#### TeX Live 版本过旧

- **现象**：本地编译出现难以解释的错误，同一份源文件在 CI 或 Overleaf 上却正常。
- **原因**：模板的 CI 在 TeX Live 2026 上测试。旧版本缺少模板所需的宏包版本，下面许多问题都由此引起。
- **解决**：`tex --version` 的第一行形如 `TeX 3.141592653 (TeX Live 2026)`。年份早于 2026 时，按[快速安装指南](https://tug.org/texlive/quickinstall.html)安装 TeX Live 2026（macOS 可安装 MacTeX）。同一年份内用 `tlmgr update --self --all` 更新全部宏包；`tlmgr` 报 `Local TeX Live (2025) is older than remote repository (2026).` 时需要跨年升级，按 [TeX Live 的升级说明](https://tug.org/texlive/upgrade.html)操作或重新安装。macOS 与 Linux 的系统级安装需在命令前加 `sudo`，Windows 请在管理员权限的命令行中运行。
- **相关**：[#57]、[#65]、[#123]、[#143]

#### `tlmgr: action not allowed in system mode`

- **现象**：`tlmgr update` 报 `tlmgr: action not allowed in system mode: update`。
- **原因**：TeX Live 是用系统的包管理器安装的（如 Homebrew 的 `texlive`、Linux 发行版的软件包）。这类安装不允许用 `tlmgr` 更新，宏包版本也常落后于官方发行版。
- **解决**：卸载后改用官方安装程序安装 TeX Live（macOS 安装 MacTeX），之后即可用 `tlmgr` 更新。
- **相关**：[#41]、[#65]

#### 图表的 `\label` 被当成文字印出

- **现象**：没有编译错误，但图、表旁边多出了标签一类的文字；删去 `\label{...}` 后恢复正常。
- **原因**：LaTeX 内核宏包（`l3kernel`、`l3backend`、`latex`、`latex-bin`）版本过旧，与 `cleveref` 的兼容问题尚未修复。系统包管理器安装的 TeX Live 常出现这种情况。
- **解决**：运行 `tlmgr update l3kernel l3backend latex latex-bin`，或 `tlmgr update --all`。无法使用 `tlmgr` 时，见上一条，改用官方安装的 TeX Live。
- **相关**：[#65]

#### 参考文献样式 `gb7714-2025` 找不到

- **现象**：`Package biblatex Error: Style 'gb7714-2025' not found.`；使用 `biblatex=false` 时，BibTeX 报 `I couldn't open style file gbt7714-2025-numeric.bst`。
- **原因**：自 v1.5.0 起参考文献遵循 GB/T 7714-2025，所需的 `biblatex-gb7714-2015` 与 `gbt7714` 版本随 TeX Live 2026 发布。
- **解决**：确认 TeX Live 为 2026 或更新后，运行 `tlmgr update --self` 与 `tlmgr update gbt7714 biblatex-gb7714-2015`。MiKTeX 请在 MiKTeX Console 中更新这两个宏包；Overleaf 请在 **Menu → Settings → TeX Live version** 中选择 2026 或更新的版本。
- **相关**：[#123]、[#124]

### ctex 与 cleveref

#### `\cref` 处报 `Extra \endcsname.`

- **现象**：`main.log` 中出现 `Extra \endcsname.`，其下 `l.<行号>` 一行含有 `\cref{...}`；latexmk 随后报 `Incomplete (and hence corrupt) bcf file 'main.bcf'`，PDF 只有前几页。
- **原因**：LaTeX 2024-11-01 版改动了计数器的内部实现，`ctex` 为兼容 `cleveref` 所打的补丁部分失效（[CTeX-org/ctex-kit#725](https://github.com/CTeX-org/ctex-kit/issues/725)）。2024 年底至 2025 年上半年的 TeX Live 2024、2025 受影响，LaTeX 内核随后修复了这一问题（[latex3/latex2e#1544](https://github.com/latex3/latex2e/issues/1544)）。
- **解决**：安装 TeX Live 2026，或用 `tlmgr update --self --all` 更新 TeX Live 2025。不要注释掉 `cleveref`：模板处处使用 `\cref`，去掉后每一处都会报 `Undefined control sequence`。当时建议的退回 TeX Live 2023 已不再需要。
- **相关**：[#57]、[#58]

### Windows

#### 在 Windows 上编译

- **现象**：PowerShell 提示无法识别 `make`；或早期版本的 `make.bat` 先输出 `Expected ENGINE in {-xelatex, -lualatex}, Got ""`，日志首行为 `This is pdfTeX`，随后编译失败。
- **原因**：Windows 上的构建入口是 `make.bat`。v1.0.2 等早期版本的 `make.bat` 在不写引擎参数时没有设置引擎，latexmk 便改用 pdfLaTeX，而本模板只支持 XeLaTeX 与 LuaLaTeX。
- **解决**：在项目根目录（`main.tex` 所在的文件夹）运行 `.\make.bat`（PowerShell 中必须带 `.\`）；改用 LuaLaTeX 时运行 `.\make.bat thesis -lualatex`；`.\make.bat help` 列出全部目标。提示 `Error: latexmk not found in PATH` 时，TeX Live 的 `bin` 目录不在 PATH 中，安装后请重新打开命令行窗口。使用早期版本时，换用最新 Release 中的 `make.bat`。
- **相关**：[#58]、[#60]

#### `make wordcount` 报 `:%i was unexpected at this time.`

- **现象**：在 cmd 中运行 `make wordcount`，输出 `Counting words in main.tex...` 后报 `:%i was unexpected at this time.`。
- **原因**：早期版本 `make.bat` 中字数统计部分的缺陷，现已修复。
- **解决**：换用最新 Release 中的 `make.bat`，运行 `.\make.bat wordcount`。提示 `Error: texcount not found in PATH` 时，运行 `tlmgr install texcount`。
- **相关**：[#60]

### 编译错误

#### 引用显示为 `??`，或 PDF 不完整

- **现象**：交叉引用或参考文献显示为 `??`，latexmk 汇总 `Latex failed to resolve N reference(s)`，或 PDF 只有前几页。
- **原因**：只运行了一次 `xelatex`，或目录中残留着上一次失败编译的辅助文件。交叉引用、目录和参考文献需要运行 biber 并多次编译。
- **解决**：用 `make`（Windows 为 `.\make.bat`）编译，latexmk 会按需运行 biber 并重复编译；仍不正常时先运行 `make cleanall` 再编译。编辑器只编译一次的方案不够，VS Code 见[下方一条](#latex-workshop-中没有-latexmk-xelatex-方案)。
- **相关**：[#57]、[#65]

#### 使用了 pdfLaTeX

- **现象**：日志首行为 `This is pdfTeX`，随后在加载 `tongjithesis.cls` 时报错。
- **原因**：模板通过 `fontspec` 加载中文字体，只支持 XeLaTeX 与 LuaLaTeX。
- **解决**：本地用 `make` 或 `.\make.bat` 编译（默认 XeLaTeX）；Overleaf 在 **Menu → Settings** 中把 **Compiler** 设为 XeLaTeX 或 LuaLaTeX，把 **Main document** 设为 `main.tex`。
- **相关**：[#58]

#### `minted=true` 时报 Python 或 Pygments 错误

- **现象**：`` Package minted Error: You must have `pygmentize' installed to use this package. ``（旧版 minted），或 `Package minted Error: minted v3+ executable is not installed or is not added to PATH`（minted 3）。
- **原因**：`minted` 在编译时调用 Python 高亮代码。命令行找到的 Python 不对、没有安装 Pygments，或 Python 版本过新（Homebrew 安装的 TeX Live 2026 中的 minted 不兼容 Python 3.14），都会失败。
- **解决**：不需要 `minted` 时保持 `minted=false`（v1.4.2 起为默认值），`listings` 没有外部依赖。需要时安装 Python 3.11–3.13 与 Pygments（`pip install pygments`），并让命令行中的 `python` 就是这一个（例如在 PATH 中把 conda 的 Python 排在前面），再用 `make` 或 `.\make.bat` 编译，它们已带 `-shell-escape`。
- **相关**：[#24]、[#58]、[#100]

### 字体

#### `The font "FandolSong-Regular" cannot be found`

- **现象**：`Package fontspec Error: The font "FandolSong-Regular" cannot be found;`，出错文件为 `tongji-cjk-font-fandol.def`。
- **原因**：Fandol 字体的作者撤回了该字体，`ctex` 也不再依赖它，新装或更新过的 TeX Live 可能没有 `fandol`。v1.5.1 及更早的版本默认 `fontset=fandol`。
- **解决**：更新到 v1.6.0 或更新的版本（见[写作中途更新模板](#写作中途更新模板)），并把 `main.tex` 中的 `fontset=fandol` 改为 `fontset=auto`，缺少 Fandol 时会自动换用其他字体集。暂时不能更新时，运行 `tlmgr install fandol`。
- **相关**：[#143]、[#146]

#### 编译警告 `fontset=auto chose ...`

- **现象**：日志中有 `Class tongjithesis Warning: fontset=auto chose texlive`（或 `founder`、`fandol`），字体与 Word 模板不同。
- **原因**：`fontset=auto` 依次检查 `windows`（中易字体，即 Word 模板所用的宋体、黑体、楷体、仿宋）、`founder`、`fandol`，选中第一个四种字体齐全的字体集，都不齐全时使用 `texlive`；没有选中 `windows` 时给出该警告。
- **解决**：本地运行 `make fonts`（Windows 为 `.\make.bat fonts`），把中易字体下载到项目的 `fonts/` 文件夹；Overleaf 见[下方一条](#overleaf-上使用中易字体)。字体装进 Linux 系统后需运行 `fc-cache -fv`。选中 `texlive` 后又提示找不到 `LXGWNeoZhiSong`、`gkai00mp` 等字体时，运行 `tlmgr install lxgw-fonts arphic-ttf`。西文默认使用 `newtx` 的 Times 风格字体，`times=true` 改用系统的 Times New Roman。
- **相关**：[#10]、[#143]、[#146]

### Overleaf

#### 免费账户编译超时

- **现象**：`Your compile timed out`，`Your project exceeded the compile timeout limit on our free plan.`；未作任何修改的模板也会出现。
- **原因**：免费账户的单次编译时间有限，而完整的论文要加载中文字体、运行 biber 并编译多次。
- **解决**：写作时在 `main.tex` 中暂时注释掉不在修改的章节（`\input{chapters/...}`）；保持 `minted=false`；可改用 `biblatex=false`（BibTeX 比 biber 快，两种后端都遵循 GB/T 7714-2025）。完整的 PDF 交给本地 `make`，或在用模板创建的私有仓库中[用 GitHub Actions 编译](../README.md#在-github-actions-中编译)。
- **相关**：[#56]

#### Overleaf 上使用中易字体

- **现象**：Overleaf 上编译出现 `fontset=auto chose ...` 警告，因为 Overleaf 没有中易字体。
- **解决**：从 [cjk-fonts-for-ctex 的最新发行版](https://github.com/TJ-CSCCG/cjk-fonts-for-ctex/releases/latest)下载 `windows.zip`，解压后把其中的字体文件上传到项目中名为 `fonts` 的文件夹（文件直接放在 `fonts` 下，不要再套一层文件夹），然后重新编译。
- **相关**：[#143]、[#146]

#### Overleaf 模板库中的版本较旧

- **现象**：从 Overleaf 模板库创建的项目缺少 Release 中已有的修正或选项。
- **原因**：模板库的每次更新都要经 Overleaf 人工审核，其中的版本可能落后于最新 Release。
- **解决**：用 README 中的[在 Overleaf 中打开最新版本](../README.md#在-overleaf-中使用)创建项目，它总是打开最新 Release；已在写作的项目按[写作中途更新模板](#写作中途更新模板)更新。
- **相关**：[Discussion #48][d48]

### VS Code

#### LaTeX Workshop 中没有 `latexmk (xelatex)` 方案

- **现象**：TeX 侧栏中没有 `Recipe: latexmk (xelatex)`；或只在 VS Code 中出现未定义的引用、PDF 不完整，终端中 `make` 却正常。
- **原因**：项目的编译方案写在 `.vscode/settings.json` 中，只有打开项目根目录（`main.tex` 与 `.vscode/` 所在的文件夹）时才生效；打开上层目录时，LaTeX Workshop 使用它自己的默认方案。
- **解决**：用 **File → Open Folder** 打开项目根目录，在 TeX 侧栏选择 `Recipe: latexmk (xelatex)`（保存时也会自动编译）。该方案调用 `latexmk`，需要 TeX Live 的 `bin` 目录在 PATH 中。结果仍与 `make` 不同时，以 `make` 为准，反馈时附上两份 `main.log`。
- **相关**：[#57]、[#63]、[#65]

### 盲审与更新

#### 盲审版本

- **问题**：如何生成匿名的盲审版本？查重上传哪个版本？
- **解决**：在 `main.tex` 中把 `blind=false` 改为 `blind=true` 后重新编译：封面上的学生姓名、学号、指导教师留空，不输出谢辞，PDF 文档属性中不写作者。正文中其他能识别身份的内容（项目名称、本人成果等）用 `\tjblind{<正式版内容>}{<盲审版内容>}` 标记。查重上传与本科毕业论文抽检要求提交正式版（同济本〔2021〕33号），提交前改回 `blind=false` 重新编译。
- **注意**：`blind` 选项在 v1.6.0 之后的版本中提供。从旧版本更新而来的 `main.tex` 没有这一选项，请在 `\documentclass` 的选项中加上 `blind=true`，并把 `\input{chapters/ack}` 改为 `\tjblind{\input{chapters/ack}}{}`。
- **相关**：[#151]

#### 写作中途更新模板

- **问题**：论文写到一半，如何换用新版本？
- **解决**：只替换模板自带的文件（[`scripts/template-files.txt`](../scripts/template-files.txt) 中的 `style/`、`latexmkrc`、`Makefile`、`make.bat` 等），自己的 `main.tex`、`chapters/`、`bib/` 与 `figures/` 中自己的图片保持不动（`figures/` 中的校标属于模板，随更新替换）。各种使用方式的步骤见 README 的[更新模板](../README.md#更新模板)：
  1. 本地运行 `make update`（Windows：`.\make.bat update`）；Overleaf 上传 [`TongjiThesis-update.zip`][update-zip] 解压后的文件，覆盖同名文件；用 git 管理的仓库也可以用 `git restore --source=vX.Y.Z`。v1.7.0 及更早版本的项目还没有 `make update`，第一次的做法见 README。
  2. `make update` 发现你改过的模板文件在新版本中也有改动时，会列出这些文件并停止：把改动移到自己的文件中（例如 `main.tex` 的导言区），或用 `make update FORCE=1`（`.\make.bat update force`）替换，原来的文件保存在 `.template-backup/` 中。
  3. 阅读 [CHANGELOG](../CHANGELOG.md) 中自己所用版本之后的条目（v1.5.0 之前的版本见 Release 说明），按其中的变化修改 `main.tex`，例如 v1.6.0 起用 `fontset=auto` 代替 `fontset=fandol`；然后运行 `make cleanall` 再编译，核对输出的变化。
  4. 更新改动了 `.github/workflows/thesis.yml` 时，推送可能报 `refusing to allow a Personal Access Token to create or update workflow`：推送所用的令牌需要 `workflow` 权限。
  5. v1.6.0 及之前，写错的选项值以及 `\infotype`、`\midtermdecision` 写错的值会被静默接受；更新后它们会报错并列出可用的值，按提示修改 `\documentclass[...]` 与 `chapters/metadata.tex`。旧的信息命令（`\school`、`\thesistitle` 等）仍可使用，编译时提示应改用的 `\tjsetup` 键。
- **相关**：[#58]、[#60]、[#143]

### 其他

#### 封面题目过长

- **现象**：题目或副标题超出封面的下划线，或换行位置不理想。
- **解决**：在 `chapters/metadata.tex` 中 `\tjsetup` 的 `title`、`subtitle` 与 `title-en`、`subtitle-en` 中用 `\\` 指定封面上的换行位置，信息说明页与摘要页会自动去掉这些换行；摘要页需要不同的换行时，另设 `abstract-title`、`abstract-title-en` 等键。英文题名也在 `title-en` 中修改。v1.6.0 及之前的版本用 `\thesistitle{...}{...}` 与 `\thesistitleeng{...}{...}`。
- **相关**：[#42]、[#46]、[#54]、[#55]、[#114]、[#116]

### 提交 Issue 前

1. 先运行 `make cleanall` 再 `make`，并在未修改的最新 Release 上编译一次，确认问题仍在。
2. 在 `main.log` 中找到第一条错误（以 `!` 开头，或形如 `./chapters/02_intro.tex:12:`），连同前后几行一起贴出。
3. 记下 `tex --version` 的第一行与模板版本：`main.log` 中以 `Class tongjithesis Info: TongjiThesis v` 开头的几行（写明版本与生效的选项；v1.6.0 及之前的版本没有这几行，请找以 `Document Class: tongjithesis` 开头的一行），或 `style/tongjithesis.cls` 开头 `\ProvidesClass` 一行中的版本号。

使用问题请到 [Discussions][qa] 提问；确认是 Bug 时，用 [Bug 反馈表单][bug-form]提交。

## English

### Versions and installation

#### TeX Live is too old

- **Symptom**: a local build fails with errors that are hard to explain, while the same sources compile in CI or on Overleaf.
- **Cause**: the template's CI tests on TeX Live 2026. An older TeX Live lacks package versions the template needs, and many of the entries below come from that.
- **Fix**: the first line of `tex --version` reads like `TeX 3.141592653 (TeX Live 2026)`. For a year before 2026, install TeX Live 2026 from the [quick install guide](https://tug.org/texlive/quickinstall.html) (MacTeX on macOS). Within one year, `tlmgr update --self --all` updates every package; when `tlmgr` reports `Local TeX Live (2025) is older than remote repository (2026).`, the update crosses a year, so follow [TeX Live's upgrade notes](https://tug.org/texlive/upgrade.html) or install afresh. A system-wide install on macOS or Linux needs `sudo` before the command; on Windows, run it in an administrator command prompt.
- **Issues**: [#57], [#65], [#123], [#143]

#### `tlmgr: action not allowed in system mode`

- **Symptom**: `tlmgr update` reports `tlmgr: action not allowed in system mode: update`.
- **Cause**: TeX Live came from a system package manager (Homebrew's `texlive`, a Linux distribution's packages). Such installs do not let `tlmgr` update them, and their packages often lag the official release.
- **Fix**: uninstall it and install TeX Live with the official installer (MacTeX on macOS); `tlmgr` then updates it.
- **Issues**: [#41], [#65]

#### A figure's or table's `\label` is printed as text

- **Symptom**: no compile error, but label-like text appears next to figures and tables; removing `\label{...}` makes it go away.
- **Cause**: the LaTeX kernel packages (`l3kernel`, `l3backend`, `latex`, `latex-bin`) are too old and still carry a `cleveref` incompatibility. TeX Live installed by a system package manager often has this.
- **Fix**: run `tlmgr update l3kernel l3backend latex latex-bin`, or `tlmgr update --all`. If `tlmgr` cannot run, see the previous entry and install the official TeX Live.
- **Issues**: [#65]

#### Bibliography style `gb7714-2025` not found

- **Symptom**: `Package biblatex Error: Style 'gb7714-2025' not found.`; with `biblatex=false`, BibTeX reports `I couldn't open style file gbt7714-2025-numeric.bst`.
- **Cause**: since v1.5.0 the bibliography follows GB/T 7714-2025, and the `biblatex-gb7714-2015` and `gbt7714` versions it needs ship with TeX Live 2026.
- **Fix**: with TeX Live 2026 or later, run `tlmgr update --self` and `tlmgr update gbt7714 biblatex-gb7714-2015`. On MiKTeX, update both packages in MiKTeX Console; on Overleaf, choose 2026 or later under **Menu → Settings → TeX Live version**.
- **Issues**: [#123], [#124]

### ctex and cleveref

#### `Extra \endcsname.` at a `\cref`

- **Symptom**: `main.log` shows `Extra \endcsname.` with a `\cref{...}` on the `l.<line>` line below it; latexmk then reports `Incomplete (and hence corrupt) bcf file 'main.bcf'`, and the PDF has only its first pages.
- **Cause**: LaTeX 2024-11-01 changed how counters work internally, which broke part of the patch `ctex` applies for `cleveref` ([CTeX-org/ctex-kit#725](https://github.com/CTeX-org/ctex-kit/issues/725)). TeX Live 2024 and 2025 from late 2024 to mid-2025 are affected; the LaTeX kernel fixed it later ([latex3/latex2e#1544](https://github.com/latex3/latex2e/issues/1544)).
- **Fix**: install TeX Live 2026, or update TeX Live 2025 with `tlmgr update --self --all`. Do not comment out `cleveref`: the template uses `\cref` throughout, and each use then fails with `Undefined control sequence`. The old advice to go back to TeX Live 2023 no longer applies.
- **Issues**: [#57], [#58]

### Windows

#### Compiling on Windows

- **Symptom**: PowerShell does not recognize `make`; or an early `make.bat` prints `Expected ENGINE in {-xelatex, -lualatex}, Got ""`, the log starts with `This is pdfTeX`, and the build fails.
- **Cause**: the build entry point on Windows is `make.bat`. In early versions such as v1.0.2, `make.bat` set no engine when none was given, so latexmk fell back to pdfLaTeX, which the template does not support.
- **Fix**: run `.\make.bat` in the project root (the folder holding `main.tex`; PowerShell needs the `.\`); for LuaLaTeX, run `.\make.bat thesis -lualatex`; `.\make.bat help` lists every target. `Error: latexmk not found in PATH` means TeX Live's `bin` folder is not on PATH: open a new terminal after installing. On an early version, take `make.bat` from the latest release.
- **Issues**: [#58], [#60]

#### `make wordcount` reports `:%i was unexpected at this time.`

- **Symptom**: `make wordcount` in cmd prints `Counting words in main.tex...` and then `:%i was unexpected at this time.`.
- **Cause**: a defect in the word-count part of early versions of `make.bat`, since fixed.
- **Fix**: take `make.bat` from the latest release and run `.\make.bat wordcount`. On `Error: texcount not found in PATH`, run `tlmgr install texcount`.
- **Issues**: [#60]

### Compile errors

#### References show as `??`, or the PDF is incomplete

- **Symptom**: cross-references or citations print as `??`, latexmk sums up `Latex failed to resolve N reference(s)`, or the PDF has only its first pages.
- **Cause**: `xelatex` ran once, or auxiliary files from an earlier failed build are left over. Cross-references, the table of contents and the bibliography need biber and several passes.
- **Fix**: build with `make` (`.\make.bat` on Windows); latexmk runs biber and repeats the passes as needed. If it is still wrong, run `make cleanall` and build again. An editor recipe that compiles once is not enough; for VS Code, see [the entry below](#latex-workshop-has-no-latexmk-xelatex-recipe).
- **Issues**: [#57], [#65]

#### Compiled with pdfLaTeX

- **Symptom**: the log starts with `This is pdfTeX`, and errors follow while `tongjithesis.cls` loads.
- **Cause**: the template loads its Chinese fonts through `fontspec` and supports only XeLaTeX and LuaLaTeX.
- **Fix**: build locally with `make` or `.\make.bat` (XeLaTeX by default); on Overleaf, under **Menu → Settings**, set **Compiler** to XeLaTeX or LuaLaTeX and **Main document** to `main.tex`.
- **Issues**: [#58]

#### Python or Pygments errors with `minted=true`

- **Symptom**: `` Package minted Error: You must have `pygmentize' installed to use this package. `` (older minted), or `Package minted Error: minted v3+ executable is not installed or is not added to PATH` (minted 3).
- **Cause**: `minted` runs Python during the build to highlight code. It fails when the shell finds the wrong Python, Pygments is missing, or Python is too new (minted in Homebrew's TeX Live 2026 does not work with Python 3.14).
- **Fix**: if you do not need `minted`, keep `minted=false` (the default since v1.4.2); `listings` needs nothing outside TeX. Otherwise install Python 3.11–3.13 with Pygments (`pip install pygments`), make it the `python` your shell finds (for example, put conda's Python first on PATH), and build with `make` or `.\make.bat`, which already pass `-shell-escape`.
- **Issues**: [#24], [#58], [#100]

### Fonts

#### `The font "FandolSong-Regular" cannot be found`

- **Symptom**: `Package fontspec Error: The font "FandolSong-Regular" cannot be found;`, raised in `tongji-cjk-font-fandol.def`.
- **Cause**: the author of the Fandol fonts withdrew them and `ctex` no longer depends on them, so a fresh or updated TeX Live may lack `fandol`. v1.5.1 and earlier default to `fontset=fandol`.
- **Fix**: update to v1.6.0 or later (see [Updating the template mid-thesis](#updating-the-template-mid-thesis)) and change `fontset=fandol` to `fontset=auto` in `main.tex`; without Fandol it picks another font set. If you cannot update yet, run `tlmgr install fandol`.
- **Issues**: [#143], [#146]

#### Warning `fontset=auto chose ...`

- **Symptom**: the log has `Class tongjithesis Warning: fontset=auto chose texlive` (or `founder`, `fandol`), and the fonts differ from the Word template's.
- **Cause**: `fontset=auto` checks `windows` (the Zhongyi fonts the Word template uses: SimSun, SimHei, KaiTi, FangSong), then `founder` and `fandol`, and picks the first set whose four fonts are all present, or `texlive` when none is; it warns whenever it does not pick `windows`.
- **Fix**: locally, run `make fonts` (`.\make.bat fonts` on Windows) to download the Zhongyi fonts into the project's `fonts/` folder; on Overleaf, see [the entry below](#zhongyi-fonts-on-overleaf). After installing fonts into a Linux system, run `fc-cache -fv`. If `texlive` is chosen and fonts such as `LXGWNeoZhiSong` or `gkai00mp` are then not found, run `tlmgr install lxgw-fonts arphic-ttf`. Latin text uses `newtx`'s Times-style fonts by default; `times=true` uses the system's Times New Roman.
- **Issues**: [#10], [#143], [#146]

### Overleaf

#### Compile timeout on the free plan

- **Symptom**: `Your compile timed out`, `Your project exceeded the compile timeout limit on our free plan.`, even for the unmodified template.
- **Cause**: the free plan limits how long one compile may run, and a full thesis loads Chinese fonts, runs biber and compiles several times.
- **Fix**: while writing, comment out the chapters you are not editing in `main.tex` (`\input{chapters/...}`); keep `minted=false`; consider `biblatex=false` (BibTeX is faster than biber, and both backends follow GB/T 7714-2025). Build the full PDF locally with `make`, or [in GitHub Actions](../README-EN.md#compiling-in-github-actions) in a private repository created from the template.
- **Issues**: [#56]

#### Zhongyi fonts on Overleaf

- **Symptom**: an Overleaf build warns `fontset=auto chose ...`, because Overleaf has no Zhongyi fonts.
- **Fix**: download `windows.zip` from [the latest cjk-fonts-for-ctex release](https://github.com/TJ-CSCCG/cjk-fonts-for-ctex/releases/latest), unzip it and upload its font files to a folder named `fonts` in the project (the files go directly in `fonts`, with no folder in between), then recompile.
- **Issues**: [#143], [#146]

#### The Overleaf gallery version is old

- **Symptom**: a project created from the Overleaf template gallery lacks fixes or options the releases already have.
- **Cause**: Overleaf reviews every gallery update by hand, so the gallery can lag the latest release.
- **Fix**: create the project with the README's [Open the latest version in Overleaf](../README-EN.md#using-overleaf) link, which always opens the latest release; for a thesis already under way, see [Updating the template mid-thesis](#updating-the-template-mid-thesis).
- **Issues**: [Discussion #48][d48]

### VS Code

#### LaTeX Workshop has no `latexmk (xelatex)` recipe

- **Symptom**: the TeX sidebar has no `Recipe: latexmk (xelatex)`; or undefined references and an incomplete PDF appear only in VS Code, while `make` in a terminal works.
- **Cause**: the project's recipe lives in `.vscode/settings.json` and applies only when the project root (the folder holding `main.tex` and `.vscode/`) is open; with a parent folder open, LaTeX Workshop uses its own default recipes.
- **Fix**: open the project root with **File → Open Folder** and choose `Recipe: latexmk (xelatex)` in the TeX sidebar (it also builds on save). The recipe runs `latexmk`, so TeX Live's `bin` folder must be on PATH. If the result still differs from `make`, trust `make` and attach both `main.log` files when you report it.
- **Issues**: [#57], [#63], [#65]

### Blind review and updates

#### The blind-review version

- **Question**: how do I make the anonymized version for blind review, and which version goes to the plagiarism check?
- **Fix**: change `blind=false` to `blind=true` in `main.tex` and recompile: the cover leaves the student's name, student ID and advisor blank, the acknowledgements are left out, and the PDF's document properties name no author. Mark other identifying text (project names, your own publications) with `\tjblind{<official text>}{<blind text>}`. The plagiarism-check upload and the undergraduate thesis spot checks require the official version (同济本〔2021〕33号), so switch back to `blind=false` and recompile before submitting.
- **Note**: the `blind` option comes in the versions after v1.6.0. A `main.tex` carried over from an older version lacks the option: add `blind=true` to the `\documentclass` options, and change `\input{chapters/ack}` to `\tjblind{\input{chapters/ack}}{}`.
- **Issues**: [#151]

#### Updating the template mid-thesis

- **Question**: how do I move a half-written thesis to a new version?
- **Fix**: replace only the files the template brings (`style/`, `latexmkrc`, `Makefile`, `make.bat` and the others in [`scripts/template-files.txt`](../scripts/template-files.txt)) and leave your own `main.tex`, `chapters/`, `bib/` and your own images in `figures/` as they are (the university marks in `figures/` belong to the template and are replaced). The steps for each setup are in the README's [Updating the Template](../README-EN.md#updating-the-template):
  1. Locally, run `make update` (Windows: `.\make.bat update`); on Overleaf, upload the unzipped files of [`TongjiThesis-update.zip`][update-zip] over the project's; a repository kept with git can also use `git restore --source=vX.Y.Z`. Projects made from v1.7.0 or earlier do not have `make update` yet; the README says what to do the first time.
  2. When you changed a template file that the new version also changes, `make update` lists those files and stops: move your changes into your own files (the preamble of `main.tex`, for example), or replace them with `make update FORCE=1` (`.\make.bat update force`), which keeps the old files in `.template-backup/`.
  3. Read the [CHANGELOG](../CHANGELOG.md) entries after your version (for versions before v1.5.0, the release notes) and change `main.tex` to match, for example `fontset=auto` in place of `fontset=fandol` from v1.6.0; then run `make cleanall`, build, and check what changed in the output.
  4. When the update changes `.github/workflows/thesis.yml`, a push may report `refusing to allow a Personal Access Token to create or update workflow`: the token you push with needs the `workflow` scope.
  5. Up to v1.6.0 a wrong option value, or a wrong value for `\infotype` or `\midtermdecision`, was accepted silently; after updating it is an error that lists the valid values, so fix `\documentclass[...]` and `chapters/metadata.tex` as it says. The old metadata commands (`\school`, `\thesistitle`, ...) still work and warn with the `\tjsetup` key to use instead.
- **Issues**: [#58], [#60], [#143]

### Other

#### The cover title is too long

- **Symptom**: the title or subtitle runs past the cover's underline, or breaks in the wrong place.
- **Fix**: put `\\` where the cover should break the line, in the `title`, `subtitle`, `title-en` and `subtitle-en` keys of `\tjsetup` in `chapters/metadata.tex`; the info page and the abstracts drop those breaks. For different breaks on the abstract pages, set `abstract-title`, `abstract-title-en` and their subtitle keys. The English title is also changed in `title-en`. v1.6.0 and earlier use `\thesistitle{...}{...}` and `\thesistitleeng{...}{...}`.
- **Issues**: [#42], [#46], [#54], [#55], [#114], [#116]

### Before filing an issue

1. Run `make cleanall`, then `make`, and compile the unmodified latest release once to check that the problem remains.
2. Find the first error in `main.log` (it starts with `!` or looks like `./chapters/02_intro.tex:12:`) and paste it with a few lines around it.
3. Note the first line of `tex --version` and the template version: the lines that start with `Class tongjithesis Info: TongjiThesis v` in `main.log`, which also name the options in effect (v1.6.0 and earlier lack them; use the line starting `Document Class: tongjithesis`), or the version on the `\ProvidesClass` line at the top of `style/tongjithesis.cls`.

Ask usage questions in [Discussions][qa]; for a confirmed bug, use the [bug report form][bug-form].

[qa]: https://github.com/TJ-CSCCG/TongjiThesis/discussions/categories/q-a
[new-issue]: https://github.com/TJ-CSCCG/TongjiThesis/issues/new/choose
[bug-form]: https://github.com/TJ-CSCCG/TongjiThesis/issues/new?template=bug_report.yml
[update-zip]: https://github.com/TJ-CSCCG/TongjiThesis/releases/latest/download/TongjiThesis-update.zip
[d48]: https://github.com/TJ-CSCCG/TongjiThesis/discussions/48
[#10]: https://github.com/TJ-CSCCG/TongjiThesis/issues/10
[#24]: https://github.com/TJ-CSCCG/TongjiThesis/issues/24
[#41]: https://github.com/TJ-CSCCG/TongjiThesis/issues/41
[#42]: https://github.com/TJ-CSCCG/TongjiThesis/issues/42
[#46]: https://github.com/TJ-CSCCG/TongjiThesis/issues/46
[#54]: https://github.com/TJ-CSCCG/TongjiThesis/issues/54
[#55]: https://github.com/TJ-CSCCG/TongjiThesis/issues/55
[#56]: https://github.com/TJ-CSCCG/TongjiThesis/issues/56
[#57]: https://github.com/TJ-CSCCG/TongjiThesis/issues/57
[#58]: https://github.com/TJ-CSCCG/TongjiThesis/issues/58
[#60]: https://github.com/TJ-CSCCG/TongjiThesis/issues/60
[#63]: https://github.com/TJ-CSCCG/TongjiThesis/issues/63
[#65]: https://github.com/TJ-CSCCG/TongjiThesis/issues/65
[#100]: https://github.com/TJ-CSCCG/TongjiThesis/issues/100
[#114]: https://github.com/TJ-CSCCG/TongjiThesis/issues/114
[#116]: https://github.com/TJ-CSCCG/TongjiThesis/pull/116
[#123]: https://github.com/TJ-CSCCG/TongjiThesis/issues/123
[#124]: https://github.com/TJ-CSCCG/TongjiThesis/pull/124
[#143]: https://github.com/TJ-CSCCG/TongjiThesis/issues/143
[#146]: https://github.com/TJ-CSCCG/TongjiThesis/pull/146
[#151]: https://github.com/TJ-CSCCG/TongjiThesis/pull/151

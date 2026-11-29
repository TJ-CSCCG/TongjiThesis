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
  中文 | <a href="README-EN.md">English</a>
</p>

同济大学本科毕业设计（论文）与硕士、博士学位论文 LaTeX 模板。

> [!NOTE]
> 完整样例 PDF 可在 [Release 页](https://github.com/TJ-CSCCG/TongjiThesis/releases) 下载，或在安装了 TeX Live 的电脑上运行 `texdoc tongjithesis` 打开。各选项的详细用法见编译后的模板使用指南（第 1 章）。

---

## 快速开始

| 方式               | 说明                                                                                                                                            |
| ------------------ | ----------------------------------------------------------------------------------------------------------------------------------------------- |
| **Overleaf**       | [在 Overleaf 中打开最新版本](https://www.overleaf.com/docs?engine=xelatex&main_document=main.tex&snip_uri=https://github.com/TJ-CSCCG/TongjiThesis/releases/latest/download/TongjiThesis-overleaf.zip)，一键创建项目，详见[在 Overleaf 中使用](#在-overleaf-中使用) |
| **本地编译**       | 安装 [TeX Live 2026+](https://tug.org/texlive/quickinstall.html)，克隆仓库，运行 `make`                                                         |
| **GitHub Actions** | 用模板创建私有仓库，推送后[自动编译并下载正文与表单 PDF](#在-github-actions-中编译) |

> [!TIP]
> 本模板的 CI 在 **TeX Live 2026** 上测试。本地编译遇到难以解释的错误时，请先检查 TeX Live 版本，并升级到 2026。
>
> 参考文献样式遵循 GB/T 7714-2025。若编译报 `gb7714-2025` 样式或 `gbt7714-2025-numeric.bst` 未找到，说明本地 `biblatex-gb7714-2015` / `gbt7714` 宏包版本过旧，尚未包含 2025 样式，更新即可（需 TeX Live ≥ 2026）：
>
> ```bash
> tlmgr update --self                         # tlmgr 提示需自更新时先执行
> tlmgr update gbt7714 biblatex-gb7714-2015
> ```
>
> macOS / Linux 系统级安装需在命令前加 `sudo`；Windows 用户请在**管理员权限**的命令行中运行（无需 `sudo`）。若使用 MiKTeX，请改用 MiKTeX Console 更新上述宏包。

## 使用方法

### 在线使用

#### 在 Overleaf 中使用

[在 Overleaf 中打开最新版本](https://www.overleaf.com/docs?engine=xelatex&main_document=main.tex&snip_uri=https://github.com/TJ-CSCCG/TongjiThesis/releases/latest/download/TongjiThesis-overleaf.zip)：链接总是指向最新 Release 的项目文件（`TongjiThesis-overleaf.zip`），登录后 Overleaf 会以 XeLaTeX、`main.tex` 为主文件创建项目。

> [!IMPORTANT]
> - 编译器须为 `XeLaTeX` 或 `LuaLaTeX`，主文件须为 `main.tex`；本模板不支持 `pdfLaTeX`。
> - 若编译提示参考文献样式未找到，在 **Menu → Settings → TeX Live version** 中选择 2026 或更新的版本。
> - Overleaf 免费账户的编译时间有限，完整论文可能超时。可在 `main.tex` 中暂时注释不在写作中的章节，或改用本地编译、GitHub Actions。
> - 要使用与 Word 模板相同的中易字体，把 `windows.zip` 中的字体文件上传到项目的 `fonts` 文件夹，见[字体选择](#字体选择)。

Overleaf [模板库](https://www.overleaf.com/latex/templates/tongjithesis-tongji-university-thesis-template/tfvdvyggqybn)中的版本需经人工审核后更新，可能落后于最新 Release；也可以通过 `Code | Download ZIP` 下载本仓库后拖拽上传至 Overleaf。

#### 在 GitHub Actions 中编译

不装 TeX 也能在 GitHub 上编译论文：

1. 在本仓库页面点 **Use this template → Create a new repository**，可见性选 **Private**。fork 不能设为私有，fork 中的论文草稿任何人都能看到，所以写论文请用私有仓库。
2. 在新仓库中修改并推送论文源文件（例如 `chapters/metadata.tex`），`Thesis` 工作流会自动编译；也可以打开 **Actions → Thesis → Run workflow** 手动运行，并选择存放论文的分支。
3. 打开运行记录，在 **Summary → Artifacts** 中下载 PDF。每个压缩包以其中的文档命名，保留 30 天：

| 需要的文件 | Artifact |
| --- | --- |
| 论文正文（`main.tex`） | `thesis` |
| 毕业设计任务书 | `taskbook` |
| 开题报告 | `proposal` |
| 中期报告 | `midterm` |
| 硕士、博士学位论文（`graduate.tex`） | `graduate` |
| 学位论文书脊（`spine.tex`） | `spine` |

`Thesis` 工作流使用与 Word 模板相同的中易字体（`make fonts`），一次运行只用一台 Linux 机器，几分钟即可完成。私有仓库的运行时间计入账户的 [GitHub Actions 免费额度](https://docs.github.com/en/billing/concepts/product-billing/github-actions)，写论文绰绰有余。编译失败时，打开 `thesis` 任务的 **Show the errors** 步骤，先看列出的第一条错误。

仓库中的其他工作流（`CI`、`Publish` 等）只在 TJ-CSCCG/TongjiThesis 中运行，在你的仓库中会自动跳过。

### 本地使用

#### 安装 TeX 发行版

我们建议参照[官方快速安装指南](https://tug.org/texlive/quickinstall.html)安装 TeX Live（Windows、Linux）或 MacTeX（macOS）。

#### 构建项目

我们推荐使用命令行构建项目，也支持通过 VS Code 的 LaTeX Workshop 插件构建。

##### 通过命令行

###### Makefile (Linux/macOS)

```shell
make all                # compile main.pdf
make ENGINE=$ENGINE all # use $ENGINE (where $ENGINE=-xelatex or -lualatex) to compile main.pdf
make clean              # rm intermediate files
make cleanall           # rm all intermediate files (including .pdf)
make wordcount          # wordcount
make taskbook           # compile taskbook.pdf (任务书)
make proposal           # compile proposal.pdf (开题报告)
make midterm            # compile midterm.pdf (中期报告)
make forms              # compile taskbook.pdf, proposal.pdf, and midterm.pdf
make graduate           # compile graduate.pdf (硕士、博士学位论文)
make spine              # compile spine.pdf (学位论文书脊)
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
.\make.bat taskbook       # compile taskbook.pdf (任务书)
.\make.bat proposal       # compile proposal.pdf (开题报告)
.\make.bat midterm        # compile midterm.pdf (中期报告)
.\make.bat forms          # compile taskbook.pdf, proposal.pdf, and midterm.pdf
.\make.bat graduate       # compile graduate.pdf (硕士、博士学位论文)
.\make.bat spine          # compile spine.pdf (学位论文书脊)
.\make.bat update         # update the template's files to the latest release (see below)
.\make.bat help           # read the manual
```

##### 通过 VS Code 及 LaTeX Workshop 插件

安装 LaTeX Workshop 插件后，**直接打开本项目根目录**（即 `TongjiThesis` 文件夹）；打开其他目录时 `.vscode/settings.json` 不会生效。项目已预配置编译方案：打开 `main.tex`，在侧栏 TeX 面板中选择 `Recipe: latexmk (xelatex)` 即可编译，保存时也会自动编译。

##### 在 Docker 中使用

详细使用方法见 [TongjiThesis-env](https://github.com/TJ-CSCCG/TongjiThesis-env)。

### 更新模板

更新只替换模板自带、写作者无需修改的文件：`style/`、`latexmkrc`、`Makefile`、`make.bat` 等，完整列表见 [`scripts/template-files.txt`](scripts/template-files.txt)。`main.tex`、`chapters/`、`bib/` 等自己写的内容不受影响。按使用方式选择一种：

- **本地**：在项目根目录运行 `make update`（Windows：`.\make.bat update`）。它下载最新 Release 中的 `TongjiThesis-update.zip`，用 GitHub 给出的 SHA-256 校验，把要替换或删除的文件备份到 `.template-backup/<原版本>/` 后再更新，最后打印版本的变化与更新说明的链接（需要 `curl` 与 `unzip`，Windows 使用系统自带的 PowerShell）。改过的模板文件在新版本中也有改动时，它列出这些文件并停止，什么也不改；确认后用 `make update FORCE=1`（`.\make.bat update force`）替换。更新到指定版本：`make update VERSION=vX.Y.Z`（`.\make.bat update vX.Y.Z`）。
- **用“Use this template”创建的私有仓库或 fork**：同样可以 `make update`，然后提交。也可以只用 git：

  ```bash
  git remote add upstream https://github.com/TJ-CSCCG/TongjiThesis.git
  git fetch upstream --tags
  git restore --source=vX.Y.Z --staged --worktree -- $(git show vX.Y.Z:scripts/template-files.txt | grep -v '^#')
  git commit -m "chore: update TongjiThesis to vX.Y.Z"
  ```

  `git restore` 让这些路径与 vX.Y.Z 完全一致，也会删除其中新版本已没有的文件，包括你自己提交到 `style/` 中的文件（例如自定义字体集），提交前用 `git restore --source=HEAD --staged --worktree -- <文件>` 找回。不要 `git merge` 上游：用模板创建的仓库与上游没有共同的历史，合并会在每个示例文件（`main.tex`、`chapters/` 等）上冲突；fork 合并则会把上游对示例章节的修改带进你的论文。
- **Overleaf**：下载最新 Release 中的 [`TongjiThesis-update.zip`](https://github.com/TJ-CSCCG/TongjiThesis/releases/latest/download/TongjiThesis-update.zip) 并解压，把其中的文件与文件夹上传到项目根目录，保持原有的文件夹结构，覆盖同名文件。

v1.7.0 及更早版本的项目还没有 `make update`，也没有记录模板文件的哈希值。第一次请从 `TongjiThesis-update.zip` 中取出 `scripts/update.sh`（Windows：`scripts/update.ps1`）放进项目的 `scripts/` 文件夹，在项目根目录运行 `bash scripts/update.sh --force`（Windows：`powershell -ExecutionPolicy Bypass -File scripts\update.ps1 force`），被替换的文件同样备份在 `.template-backup/` 中；也可以用上面的 git 命令。之后即可 `make update`。更新后阅读 [CHANGELOG](CHANGELOG.md) 中原版本之后各版本的说明（尤其是“注意”），运行 `make cleanall` 后重新编译，核对输出的变化。

TeX Live 2026 起也收录了本模板的类文件（`tlmgr update tongjithesis` 更新）；项目中的 `style/` 文件夹优先于 TeX Live 中的版本，所以论文始终使用项目中这一份，不会因系统更新而意外改变。

### 模板配置

#### 文档类选项

在 `main.tex` 的 `\documentclass` 中配置：

```latex
\documentclass[
  doctype=thesis,       % 文档类型：thesis 论文正文（默认）；taskbook/proposal/midterm 见下方“任务书/开题报告/中期报告”
  oneside,              % 单面打印（默认），使用 twoside 可启用双面打印
  degree=bachelor,      % 学位：bachelor 本科（默认）/ master 硕士 / doctor 博士，见下方“研究生学位论文”
  field=science,        % 专业类别：science 理工科（默认）/ humanities 文科
  language=chinese,     % 撰写语言：chinese（默认）/ english 英文论文，见下方“英文论文”
  bibstyle=auto,        % 参考文献：auto（默认，中文为顺序编码制，英文为著者-出版年制）/ numeric / authoryear
  algo=algpseudocode,   % algpseudocode（默认）：algorithm+algorithmicx；algorithm2e：独立 algorithm2e 宏包
  minted=false,         % true：minted 代码高亮（需 Python+Pygments）；false：listings（默认）
  biblatex=true,        % true：biblatex+biber（默认）；false：bibtex+gbt7714
  fontset=auto,         % 字体集：auto（默认）选择已安装的、最接近 Word 模板字体的字体集，见下方“字体选择”
  times=false,          % true：使用系统 Times New Roman；false：使用 newtx（默认）
  fullwidthstop=circle, % 句号样式：circle 保留“。”（默认）/ dot 替换为“．”
  blind=false,          % true：盲审版本，见下方“盲审版本”
  pdfa=false,           % true：输出 PDF/A-2b（长期存档），需 pdfmanagement 与 colorprofiles 宏包
]{tongjithesis}

\tjbibresource{bib/note.bib}  % 参考文献数据库（支持多文件，逗号分隔）；样式遵循 GB/T 7714-2025
```

> [!NOTE]
> 经管类属社科类。26 届为过渡期，可选 `field=science`（推荐）或 `field=humanities`；自 27 届起统一使用 `field=science`。

选项的值写错时，编译报错并列出全部可用的值。

#### 论文信息

封面、信息说明页与 3 份表格所需的信息在 `chapters/metadata.tex` 中用 `\tjsetup` 设置：

```latex
\tjsetup{
  school     = 计算机科学与技术学院,
  student-id = 2654321,
  author     = 张同舟,
  date       = 2027-06-01,
}
```

全部的键见编译后的模板使用指南（第 1 章“填写论文信息”）。v1.6.0 及之前的 `\school`、`\student`、`\thesistitle` 等命令仍然有效，编译时提示应改用的键。

### 任务书 / 开题报告 / 中期报告

除正文 `main.tex` 外，模板还提供 3 份可独立编译的官方表格，与正文共用 `chapters/metadata.tex` 中的学院/专业/学生/课题信息（指导教师在 3 份表格中均为手写签字位，不预填）：

| 文档     | 入口文件        | 构建命令                                |
| -------- | --------------- | --------------------------------------- |
| 任务书   | `taskbook.tex`  | `make taskbook` / `.\make.bat taskbook`  |
| 开题报告 | `proposal.tex`  | `make proposal` / `.\make.bat proposal`  |
| 中期报告 | `midterm.tex`   | `make midterm` / `.\make.bat midterm`    |

一次性构建全部 3 个文档：`make forms` / `.\make.bat forms`。任务书的起讫周数由 `\tjsetup` 的 `start-date`、`end-date`（如 `start-date = 2026-09-01`）自动换算，无需手动填写。详见编译后的模板使用指南。

### 研究生学位论文

`graduate.tex` 排版硕士学位论文（`degree=master`），改为 `degree=doctor` 即为博士学位论文。格式依据研究生院[《同济大学研究生学位论文写作参考指南》](https://gs.tongji.edu.cn/info/1063/1754.htm)（2025 年 10 月）及研究生院随之发布的写作参考示例（2025 年 10 月 31 日）；各学位评定分委员会可自行制定格式，学院另有规定时以学院的规定为准。

- 论文信息写在 `chapters/graduate/metadata.tex` 中：除题目、姓名、导师等外，还有学位类型 `degree-type`（`academic` 学术学位、`professional` 专业学位、`equivalent-academic` 同等学力学术型、`equivalent-professional` 同等学力专业型）、学科门类、一级学科或专业学位类别、二级学科或专业领域、研究方向、副导师或行业导师、联合培养单位、资助项目（英文封面为 `funding-en`）、密级、封面校标的图片（`logo`，不设置时用模板按示例排出的矢量校标：校徽、“同济大学”题字与英文校名），以及英文封面的各项。两位指导教师都写在 `advisor` 中。
- 论文依次为中文封面、英文封面、摘要、Abstract、目录、符号说明（可选）、正文、参考文献、附录、致谢、个人简历及在读期间发表的学术成果、原创性声明与版权使用授权书；符号说明、致谢与个人简历的示例在 `chapters/graduate/` 中。
- 自中文摘要起双面印刷：使用 `twoside` 时，两张封面之后各留一个空白页，各部分从奇数页开始；再加 `openany` 时各部分从下一页开始，空白页较少。
- 原创性声明与版权使用授权书由 `\MakeDeclarations` 生成，也可以用 `declarations-file` 插入签名后扫描的 PDF；本人的学术成果可以用 `\tjpublications` 从 `.bib` 中按参考文献的格式列出（`biblatex=true`），盲审版本自动隐去作者。
- 印刷本的书脊由 `spine.tex`（`doctype=spine`）生成。
- 构建：`make graduate` / `.\make.bat graduate`，书脊为 `make spine` / `.\make.bat spine`。在 Overleaf 中，在菜单的“主文档”中选择 `graduate.tex`。

详见编译后的模板使用指南（第 1 章“研究生学位论文”）。

### 英文论文

按授课语言用英文撰写的论文（如外语授课专业），以及参加国境外合作双学位项目、在国外完成论文的中国学生，可以用英文撰写；中文授课专业的国际学生须用中文撰写（撰写规范（一））。设置 `language=english`，模板按撰写规范（十四）“英文撰写毕业设计（论文）规范参考”排版：西文用 Times New Roman，目录、各级标题、摘要、图表题注与交叉引用为英文格式，参考文献以“Bibliography”为题、按著者-出版年制中英文混排；封面、信息说明页与中文摘要仍为中文。

`main-en.tex` 是一篇完整的英文论文示例（正文在 `chapters/en/`，参考文献在 `bib/note-en.bib`），构建：`make english` / `.\make.bat english`；在 Overleaf 中，在菜单的“主文档”中选择 `main-en.tex`。示例同时演示了大段引文环境 `tjquote` 与双学位论文须附的中文综述环境 `tjsummary`。需要顺序编码制的参考文献时设置 `bibstyle=numeric`。任务书等 3 份表格与书脊仍为中文；与 `degree=master|doctor` 同用时保留研究生学位论文的版式，只把名称换成英文。详见编译后的模板使用指南（第 1 章“英文论文”）。

### 字体选择

默认的 `fontset=auto` 依次选择已安装的、字形最接近 Word 模板所用中易字体（宋体 SimSun、黑体 SimHei、楷体 KaiTi、仿宋 FangSong）的字体集，并在编译日志中写明所选的字体集：

1. `windows`：中易字体本身（Windows 自带，或放在项目的 `fonts/` 文件夹中）；
2. `founder`：方正书宋、黑体、楷体、仿宋（可从方正官网免费下载，或放在 `fonts/` 中）；
3. `fandol`：Fandol 字体（旧版 TeX Live 与 Overleaf 自带；作者已撤回，TeX Live 将移除）；
4. `texlive`：TeX Live 自带的免费字体（LXGW Neo ZhiSong、LXGW Neo XiHei、AR PL KaitiM GB、LXGW Zhuque Fangsong）。

没有选中 `windows` 时，编译会给出警告。要使用与 Word 模板相同的字体：

- **本地编译**：运行 `make fonts`（Windows：`.\make.bat fonts`），把中易字体下载到项目的 `fonts/` 文件夹。`make fonts FONTSET=founder`（Windows：`.\make.bat fonts founder`）下载方正字体。字体来自 [cjk-fonts-for-ctex](https://github.com/TJ-CSCCG/cjk-fonts-for-ctex) 的发行版。
- **Overleaf**：从 [cjk-fonts-for-ctex 的最新发行版](https://github.com/TJ-CSCCG/cjk-fonts-for-ctex/releases/latest) 下载 `windows.zip`，解压后把其中的字体文件上传到项目中名为 `fonts` 的文件夹。

也可以直接指定字体集：`windows`、`founder`、`adobe`、`mac`（macOS 自带的宋体-简等）、`fandol`、`texlive`。字体文件所在的文件夹由 `fontdir` 选项指定（默认 `fonts/`）：`windows`、`founder`、`adobe`、`fandol` 的文件在其中时从这里加载，否则按字体名从系统加载；`mac` 与 `texlive` 总是使用系统或 TeX Live 中的字体。`fontset=auto` 只在一个字体集的四种字体都存在时才选择它。

中文字体没有斜体，模板以楷体代替。宋体与黑体没有真粗体的字体集（`windows`、`founder`、`adobe`、`texlive`）以描边模拟加粗，描边宽度与 Word 相同（字号的 1/35）。

> [!NOTE]
> 字体版权归其所有者，请按其许可使用。把字体安装到 Linux 系统后，请运行 `fc-cache -fv` 刷新字体缓存。

### 盲审版本

需要提交匿名论文（如学院组织的盲审）时，把 `blind=false` 改为 `blind=true` 重新编译，不必手工删改内容：

- 封面保留各栏目，但学生姓名、学号、指导教师留空；任务书、开题报告、中期报告上的学生姓名与学号同样留空；
- 不输出谢辞（`main.tex` 中的 `\tjblind{\input{chapters/ack}}{}`）；
- PDF 文档属性中不写作者。

正文中其他能识别身份的内容用 `\tjblind{<正式版内容>}{<盲审版内容>}` 标记，例如 `\tjblind{国家自然科学基金（12345678）}{某项目}`，本人已发表成果可写作“第一作者”等。本科毕业设计（论文）的查重上传与抽检要求提交正式版（同济本〔2021〕33号；上海市抽检要求提交归档原文），不要使用盲审版本。

研究生学位论文的盲审版本按《同济大学研究生学位论文送盲审印刷格式的统一要求》：中英文封面的姓名、学号、导师、副导师或行业导师与联合培养单位留空，不显示资助项目；致谢只保留标题；原创性声明与版权使用授权书不签名。书脊是单独的文档：在 `spine.tex` 中同样设置 `blind=true`，书脊即不写姓名。个人简历与学术成果用 `\tjblind` 写出盲审版（见 `chapters/graduate/resume.tex`）。研究生送查重的版本与送盲审的版本相同，即盲审版本。

### 代码高亮与算法排版

#### 代码高亮

1. **`listings`**（默认）：纯 LaTeX 实现，无外部依赖。适合大多数场景。
2. **`minted`**：基于 Python Pygments，语法高亮更丰富。在 `main.tex` 中设置 `minted=true` 即可启用。需要安装 Python 3.11–3.13 并确保 `pygments` 可用（`pip install pygments`）。若系统安装了多个 Python 版本，minted 使用 PATH 中排在最前的 `python`，请把装有 Pygments 的那一个放在最前，见[常见问题](docs/faq.md)。

#### 算法排版

1. **`algpseudocode`**（默认）：基于 `algorithm` + `algorithmicx` + `algpseudocode` 宏包，使用 `\State`、`\If`、`\For` 等命令编写伪代码。
2. **`algorithm2e`**：使用独立 `algorithm2e` 宏包，语法与默认方案不同。在 `main.tex` 中设置 `algo=algorithm2e` 即可切换。

## 贡献与项目历史

详见 [CONTRIBUTING.md](CONTRIBUTING.md)。面向 AI 编码代理的架构说明与开发约定见 [AGENTS.md](AGENTS.md)。

## 开源协议

该项目使用 [LPPL-1.3c 许可证](https://www.latex-project.org/lppl/lppl-1-3c/)。详见 [LICENSE](https://github.com/TJ-CSCCG/TongjiThesis/blob/master/LICENSE)。

## 联系方式

编译或使用中遇到问题，请先查看[常见问题](docs/faq.md)。

如有问题，请通过 [Discussions](https://github.com/TJ-CSCCG/TongjiThesis/discussions) 提问。

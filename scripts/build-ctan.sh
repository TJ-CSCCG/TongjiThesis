#!/usr/bin/env bash
# Build and validate the CTAN distribution package under ctan/tongjithesis/.
#
# Single source of truth for the CTAN file set, shared by two workflows so the
# two can never drift apart:
#   - .github/workflows/publish.yml  packages ctan/ into the release archives
#   - .github/workflows/ci.yml       runs this, then compiles the packaged
#                                    example to prove the package is usable
#
# Run from the repository root. Optional: CURRENT_YEAR, PACKAGE_AUTHOR
# (publish.yml exports PACKAGE_AUTHOR; the defaults below cover the rest), and
# DOC_PDF: the compiled sample thesis, whose chapter 1 is the user guide. When
# set, it ships as tongjithesis.pdf, which `texdoc tongjithesis` opens; Publish
# always sets it, CI's build-ctan job does not need it.
set -euo pipefail

CURRENT_YEAR="${CURRENT_YEAR:-$(date +%Y)}"
PACKAGE_AUTHOR="${PACKAGE_AUTHOR:-TJ-CSCCG}"
DOC_PDF="${DOC_PDF:-}"

# The class hard-errors (\ClassError) without tongji-circled.def, the
# tongji-cjk-font-*.def matching the requested fontset and, for a master's or
# doctoral thesis, tongji-graduate.def, so every .def under style/ is a
# required runtime file, not an optional extra.
for f in style/tongjithesis.cls style/tongjithesis.cfg \
         style/tongji-circled.def style/tongji-graduate.def \
         style/font/tongji-cjk-font-fandol.def \
         style/font/tongji-cjk-font-mac.def \
         style/font/tongji-cjk-font-windows.def \
         style/font/tongji-cjk-font-adobe.def \
         style/font/tongji-cjk-font-founder.def \
         style/font/tongji-cjk-font-texlive.def \
         figures/tongji.pdf figures/tongji-header.pdf figures/tongji-emblem.pdf; do
  [ -f "$f" ] || { echo "Error: $f not found"; exit 1; }
done
echo "All required source files present"

mkdir -p ctan/tongjithesis/example/figures ctan/tongjithesis/example/bib

# Copy class files. The .def files ship flat alongside the .cls: the class
# \input's them by bare filename, so kpathsea resolves them from the same
# texmf directory the user installs the class into.
cp style/tongjithesis.cls style/tongjithesis.cfg ctan/tongjithesis/
cp style/tongji-circled.def style/tongji-graduate.def style/font/tongji-cjk-font-*.def ctan/tongjithesis/
cp figures/tongji.pdf figures/tongji-header.pdf figures/tongji-emblem.pdf ctan/tongjithesis/example/figures/
# example.tex calls \tjbibresource{bib/note.bib} + \makereferences, so the
# bibliography database has to ship with it or the example cannot compile.
cp bib/note.bib ctan/tongjithesis/example/bib/
if [ -n "$DOC_PDF" ]; then
  [ -f "$DOC_PDF" ] || { echo "Error: DOC_PDF $DOC_PDF not found"; exit 1; }
  cp "$DOC_PDF" ctan/tongjithesis/tongjithesis.pdf
fi

# Generate LICENSE
cat > ctan/tongjithesis/LICENSE << HEREDOC
Copyright (C) 2022-${CURRENT_YEAR} TJ-CSCCG

This work may be distributed and/or modified under the
conditions of the LaTeX Project Public License, either version 1.3
of this license or (at your option) any later version.
The latest version of this license is in
  http://www.latex-project.org/lppl.txt
and version 1.3 or later is part of all distributions of LaTeX
version 2003/12/01 or later.

This work has the LPPL maintenance status "maintained".

The Current Maintainer of this work is ${PACKAGE_AUTHOR}.

This work consists of the files:
- tongjithesis.cls (main class file)
- tongjithesis.cfg (configuration file)
- tongji-circled.def (circled numeral support)
- tongji-graduate.def (master's and doctoral thesis format)
- tongji-cjk-font-*.def (per-fontset CJK font definitions)
- README.md (documentation)
- tongjithesis.pdf (user guide: the compiled sample thesis)
- example/ (example files)
HEREDOC

# Generate README
cat > ctan/tongjithesis/README.md << 'HEREDOC'
# Tongji University Thesis Template

## Overview

`tongjithesis` is a LaTeX class for bachelor's, master's and doctoral theses that comply with the official requirements of Tongji University, China. This template is designed to help students focus on content creation rather than formatting details.

## Features

- Compliant with Tongji University's official undergraduate thesis requirements
- Master's and doctoral theses (`degree=master|doctor`) after the graduate
  school's writing guide of October 2025: Chinese and English covers, academic,
  professional and equivalent-education degrees, the two declarations, the
  spine and a blind-review version
- Support for both one-sided and two-sided printing
- Comprehensive formatting for title page, abstract, table of contents, chapters, etc.
- Customized citation styles that comply with Chinese GB/T 7714-2025 standard
- Theses written in English (the `language=english` class option), with
  author-year citations, following the university's rules for English theses
- Support for code listings with syntax highlighting (minted or listings)
- Integration of mathematical formulas, figures, tables, and algorithms
- Standalone task book, opening report and mid-term report documents via the
  `doctype` class option

## Requirements

- A complete TeX distribution (TeX Live 2026+, MiKTeX, or MacTeX)
- XeLaTeX or LuaLaTeX engine (the template doesn't support pdfLaTeX)
- Python with Pygments installed (optional, for minted code highlighting)

## Installation

1. **Manual Installation**:
   - Copy `tongjithesis.cls`, `tongjithesis.cfg`, `tongji-circled.def`,
     `tongji-graduate.def` and the `tongji-cjk-font-*.def` files to your project
     directory, or
   - Install to your local texmf tree (recommended)

   All of these files are required: the class `\input`s `tongji-circled.def`, the
   `tongji-cjk-font-<fontset>.def` matching the `fontset` option and, for a master's
   or doctoral thesis, `tongji-graduate.def`, and errors out if one is missing. Keep
   them in the same directory as the class.

2. **Install to TEXMF tree**:
   - For TeX Live on Unix-like systems: `~/texmf/tex/latex/tongjithesis/`
   - For MiKTeX on Windows: `%USERPROFILE%\texmf\tex\latex\tongjithesis\`
   - For MacTeX: `~/Library/texmf/tex/latex/tongjithesis/`

## Basic Usage

```latex
\documentclass[oneside]{tongjithesis}  % Use 'twoside' for double-sided printing

\tjbibresource{bib/note.bib}

\tjsetup{
  school      = 计算机科学与技术学院,
  major       = 计算机科学与技术,
  student-id  = 1234567,
  author      = 张三,
  title       = 论文标题,
  subtitle    = ——副标题,
  title-en    = Thesis title,
  subtitle-en = --- Subtitle,
  advisor     = 李四 教授,
  date        = 2026-06-01,
}

\begin{document}
\MakeCover
\cleardoublepage

\frontmatter
\MakeAbstract{摘要内容}{关键词1，关键词2}
\MakeAbstractEng{Abstract content}{Keyword1, Keyword2}
\clearpage
\tableofcontents
\cleardoublepage

\mainmatter
\chapter{引言}
% ... your content ...

\makereferences
\end{document}
```

`\tjsetup` takes the thesis information as `key = value` pairs and may be
called more than once, in the preamble or the document. The commands of
v1.6.0 and earlier (`\school`, `\student`, `\thesistitle`, ...) still work and
warn with the key to use instead. A class option or key given a value it does
not have is an error that lists the valid values.

## Documentation

`tongjithesis.pdf` (`texdoc tongjithesis`) is the compiled sample thesis: its
first chapter is the user guide (class options, every `\tjsetup` key, document structure,
the task book, opening report and mid-term report forms, master's and doctoral
theses, fonts, blind review), and the other chapters demonstrate headings,
floats, mathematics, citations and the bibliography. The full template project,
with the graduate sample (graduate.tex) and Overleaf and local build
instructions, is on GitHub.

## License

This template is licensed under the LaTeX Project Public License (LPPL) version 1.3c or later.

## Links

- GitHub: https://github.com/TJ-CSCCG/TongjiThesis
- Open the latest release in Overleaf: https://www.overleaf.com/docs?engine=xelatex&main_document=main.tex&snip_uri=https://github.com/TJ-CSCCG/TongjiThesis/releases/latest/download/TongjiThesis-overleaf.zip
HEREDOC

# Generate MANIFEST
cat > ctan/tongjithesis/MANIFEST << 'HEREDOC'
README.md                     # Package description and usage information
tongjithesis.pdf              # User guide: the compiled sample thesis
LICENSE                       # License information
tongjithesis.cls              # Main LaTeX class file
tongjithesis.cfg              # Configuration file
tongji-circled.def            # Circled numeral glyph support
tongji-graduate.def           # Master's and doctoral thesis format (degree=master|doctor)
tongji-cjk-font-fandol.def    # CJK fonts: fandol  (fontset=fandol)
tongji-cjk-font-mac.def       # CJK fonts: macOS   (fontset=mac)
tongji-cjk-font-windows.def   # CJK fonts: Windows (fontset=windows)
tongji-cjk-font-adobe.def     # CJK fonts: Adobe   (fontset=adobe)
tongji-cjk-font-founder.def   # CJK fonts: Founder (fontset=founder)
tongji-cjk-font-texlive.def   # CJK fonts: free fonts shipped with TeX Live (fontset=texlive)
example/                      # Example directory
  example.tex                 # Example thesis document
  bib/                        # Bibliography directory
    note.bib                  # Example bibliography database
  figures/                    # Figures directory
    tongji.pdf               # Tongji University logo for cover
    tongji-header.pdf        # Tongji University logo for page header
    tongji-emblem.pdf        # Tongji University emblem for the graduate cover
HEREDOC

# Generate example
cat > ctan/tongjithesis/example/example.tex << 'HEREDOC'
%!TEX program = xelatex
%!TEX encoding = UTF-8

\documentclass[
  oneside,
  degree=bachelor,
  fullwidthstop=circle,
  fontset=auto,
  times=false,
  minted=false,
  biblatex=true,
]{tongjithesis}

\tjbibresource{bib/note.bib}

% Set thesis information
\tjsetup{
  school      = 计算机科学与技术学院,
  major       = 计算机科学与技术,
  student-id  = 1234567,
  author      = 张三,
  title       = 基于机器学习的图像分类研究,
  subtitle    = ——以交通标志识别为例,
  title-en    = Research on image classification based on machine learning,
  subtitle-en = ——Take traffic sign recognition as an example,
  advisor     = 李四 教授,
  date        = 2026-04-20,
}

% 信息说明页配置
\tjsetup{
  info-type      = thesis,
  info-abstract  = {本文研究了基于机器学习的图像分类技术，并以交通标志识别为应用场景进行了实验验证。},
  info-words     = 10000,
  info-materials = {\item 程序源代码},
}

\begin{document}

% Generate cover and info page
\MakeCover
\cleardoublepage
\MakeInfoPage
\cleardoublepage

% Front matter: abstract and table of contents
\frontmatter
\MakeAbstract{
    本文研究了基于机器学习的图像分类技术，并以交通标志识别为应用场景进行了实验验证。
    图像分类是计算机视觉中的基础任务，具有广泛的应用前景。本文首先综述了图像分类领域的经典算法和最新进展，
    然后提出了一种改进的卷积神经网络模型用于交通标志识别。实验结果表明，所提出的方法在准确率和计算效率方面
    均取得了良好的性能。
}{机器学习; 图像分类; 卷积神经网络; 交通标志识别}

% English Abstract
\MakeAbstractEng{
    This paper investigates image classification techniques based on machine learning,
    with traffic sign recognition as an application scenario for experimental validation.
    Image classification is a fundamental task in computer vision with extensive application prospects.
    This paper first reviews classic algorithms and recent advances in the field of image classification,
    then proposes an improved convolutional neural network model for traffic sign recognition.
    Experimental results demonstrate that the proposed method achieves good performance in terms of
    accuracy and computational efficiency.
}{Machine Learning; Image Classification; Convolutional Neural Network; Traffic Sign Recognition}

% Table of contents
\clearpage
\tableofcontents
\cleardoublepage

% Main matter: thesis chapters
\mainmatter

\chapter{引言}

图像分类是计算机视觉中的基础任务之一，其目标是将图像分配到预定义的类别中。
随着深度学习技术的发展，图像分类的性能得到了显著提升。
本文研究基于机器学习的图像分类技术，并以交通标志识别为例进行应用研究。

\section{研究背景}

交通标志识别是自动驾驶系统的重要组成部分，它能够帮助车辆理解道路环境，遵守交通规则。
准确、实时的交通标志识别对于提高自动驾驶安全性具有重要意义。

% 代码示例
\begin{listing}[!htb]
\begin{minted}{python}
import torch
import torch.nn as nn

class CNN(nn.Module):
    def __init__(self, num_classes=43):
        super(CNN, self).__init__()
        self.conv1 = nn.Conv2d(3, 32, kernel_size=3, padding=1)
        self.relu = nn.ReLU()
        self.pool = nn.MaxPool2d(kernel_size=2, stride=2)
        self.fc = nn.Linear(32 * 16 * 16, num_classes)

    def forward(self, x):
        x = self.pool(self.relu(self.conv1(x)))
        x = x.view(x.size(0), -1)
        x = self.fc(x)
        return x

# 创建模型实例
model = CNN()
print(model)
\end{minted}
\caption{用于交通标志识别的简化卷积神经网络模型}
\label{listing:cnn}
\end{listing}

\chapter{结论}

本文提出了一种高效的交通标志识别方法，在准确率和计算效率方面均表现出色。
未来工作将探索模型的进一步轻量化，以及在嵌入式设备上的部署方案。

\makereferences

\backmatter
\chapter*{谢辞}
\addcontentsline{toc}{chapter}{谢辞}
感谢指导老师的悉心指导。

\end{document}
HEREDOC

required_files=(
  "ctan/tongjithesis/tongjithesis.cls"
  "ctan/tongjithesis/tongjithesis.cfg"
  "ctan/tongjithesis/tongji-circled.def"
  "ctan/tongjithesis/tongji-cjk-font-fandol.def"
  "ctan/tongjithesis/tongji-cjk-font-mac.def"
  "ctan/tongjithesis/tongji-cjk-font-windows.def"
  "ctan/tongjithesis/tongji-cjk-font-adobe.def"
  "ctan/tongjithesis/tongji-cjk-font-founder.def"
  "ctan/tongjithesis/tongji-cjk-font-texlive.def"
  "ctan/tongjithesis/LICENSE"
  "ctan/tongjithesis/README.md"
  "ctan/tongjithesis/MANIFEST"
  "ctan/tongjithesis/example/example.tex"
  "ctan/tongjithesis/example/bib/note.bib"
  "ctan/tongjithesis/example/figures/tongji.pdf"
  "ctan/tongjithesis/example/figures/tongji-header.pdf"
  "ctan/tongjithesis/example/figures/tongji-emblem.pdf"
)
if [ -n "$DOC_PDF" ]; then
  required_files+=("ctan/tongjithesis/tongjithesis.pdf")
fi
for file in "${required_files[@]}"; do
  [ -f "$file" ] || { echo "Error: $file missing"; exit 1; }
done
echo "CTAN package structure:"
find ctan/tongjithesis -type f | sort

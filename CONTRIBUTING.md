# 贡献指南 | Contributing

## 仓库结构 | Repository Structure

- **源文件**（`style/`）：`tongjithesis.cls`、`tongjithesis.cfg`、`tongji-circled.def`、`tongji-graduate.def`（硕士、博士学位论文的版式，`degree=master|doctor` 时读入）、`style/font/*.def` 等定义模板本身的文件。
- **文档文件**（`chapters/`、`main.tex`、`main-en.tex`、`taskbook.tex`/`proposal.tex`/`midterm.tex`、`graduate.tex`/`spine.tex`）：展示模板用法的 `.tex` 文件。`main-en.tex` 是英文论文（`language=english`）的示例，正文在 `chapters/en/` 中。`graduate.tex` 是硕士、博士学位论文的示例（`degree=master`），`spine.tex` 是其书脊（`doctype=spine`），两者的信息与研究生论文特有的部分在 `chapters/graduate/` 中。`taskbook.tex`/`proposal.tex`/`midterm.tex` 分别是任务书、开题报告、中期报告的独立入口（`doctype=taskbook`/`proposal`/`midterm`），正文由 `chapters/taskbook_body.tex`/`proposal_body.tex`/`midterm_body.tex` 提供。`chapters/01_guide.tex`（模板使用指南）编译进最终 PDF，是权威的使用文档，`README` 不重复其内容。
- **参考文献与图片**（`bib/`、`figures/`）：示例文献库与封面/页眉等图片资源。
- **回归测试**（`test/`：`build.lua`、`config-crossref.lua`、`testfiles/`）：[l3build](https://ctan.org/pkg/l3build) 测试，每个 `test/testfiles/*.lvt` 固定类文件接口的一项约定（选项取值写错时报错、自定义字体集、旧的 `fullwidthstop=true|false`、`\tjsetup` 的键、17 个旧命令、PDF 文档属性、盲审版本、`fontset=auto` 与版本信息的日志行，以及研究生学位论文的封面、学位类型、密级、信息说明页与盲审版本），在 XeLaTeX 与 LuaLaTeX 下编译，并把日志与同名的 `.tlg` 比对；由 `ci.yml` 的 `l3build` 任务运行。
- **构建脚本**（`scripts/`）：`build-ctan.sh`（组装并校验 CTAN 包，`publish.yml` 与 `ci.yml` 都调用它）、`ci-proven-tree.sh`（`ci.yml` 的 `scope` 任务：若此前已有测试运行在只差 release-please 版本行的提交上通过，则跳过构建任务）、`fetch-fonts.sh`（从 TJ-CSCCG/cjk-fonts-for-ctex 的最新发行版把一套字体下载到 `fonts/`，供 `make fonts` 与 CI 使用）、`update.sh` 与 `update.ps1`（`make update` 与 `make.bat update`：下载并校验 Release 中的 `TongjiThesis-update.zip`，把写作中的论文的模板文件更新到该版本）、`template-files.txt`（模板自带、写作者无需修改的文件列表，Publish、`make update` 与 README 都读取它）与 `template-files.sha256`（这些文件的哈希值，工作流除外，由 `bash scripts/update.sh --manifest` 生成）、`test-make.sh`（测试 `Makefile` 与 `make.bat`：未安装 TeX 时的帮助与缺少工具的报错、`update` 从本地构建的 Release 更新，以及字数统计与 TeXcount 自身结果一致，由 `ci.yml` 的 `entry-points` 任务在三个系统上运行）、`update-preview.sh`（生成预览图并推送至 `TJ-CSCCG/TJCS-Images`）；版本号升级已由 release-please 自动化，见下方“版本发布”。
- **CI 工作流**（`.github/workflows/`，组织内各仓库统一命名）：`ci.yml`（CI）为构建矩阵，即本项目的测试套件，只在本仓库运行；`thesis.yml`（Thesis）是写作者在自己的仓库中使用的工作流，编译正文、三份表单与研究生学位论文及其书脊（入口文件存在时），`ci.yml` 每次调用它以确保写作者复制的文件可用；其余工作流也都只在本仓库运行，在写作者的仓库中自动跳过；`promote.yml`（Promote）把 `master` 快进到 `dev`，开始一次发布；`release-please.yml`（Release PR）维护 release PR，合并后创建标签与草稿 Release；`publish.yml`（Publish）在草稿 Release 发布后编译两份发布 PDF，构建 CTAN 包（以理工科 PDF 作为使用指南 `tongjithesis.pdf`）、供“在 Overleaf 中打开”使用的 `TongjiThesis-overleaf.zip`、供 `make update` 写作中途更新的 `TongjiThesis-update.zip` 与旧版 README 仍链接的 `TongjiThesis-style.zip`，并附加到该 Release，再通过 CTAN 的上传接口提交 CTAN 包（先校验后上传，CTAN 管理员人工审核后收录）；`sync-dev.yml`（Sync dev）在 `master` 更新后把 `dev` 快进回 `master`。CI、Thesis 与 Publish 安装的 TeX Live 包列表见 `.github/tl-packages.txt`，TJ-CSCCG/TongjiThesis-env 的镜像也从 `master` 读取它。
- **配置文件**：用于规范开发与使用的文件（如 `.gitignore`、`latexmkrc`、`.editorconfig`）。
- **AI 编码代理约定**：详见 [`AGENTS.md`](AGENTS.md)（架构说明、命令速查、行为规范）。

## 如何贡献 | How to Contribute

### 寻求帮助 | Asking for Help

我们通过 [Discussions](https://github.com/TJ-CSCCG/TongjiThesis/discussions) 提供技术支持，详见[此帖](https://github.com/TJ-CSCCG/TongjiThesis/discussions/6)。

**请勿通过即时通讯工具直接联系贡献者。**

### 反馈 Bug | Reporting a Bug

如确认存在 Bug，请通过 [Issue](https://github.com/TJ-CSCCG/TongjiThesis/issues) 模板提交反馈。

### 提交 Pull Request

1. Fork 本仓库。
2. 将 Fork 后的仓库克隆到本地。
3. 基于 `dev` 分支创建一个新分支进行修改（**不要**基于 `master`：`master` 仅在发布时由 `dev` 快进合并而来，不接受直接 PR）。
4. 提交更改到新分支。
5. 将分支推送到你的 Fork 仓库。
6. 从你的分支向本仓库发起 Pull Request，**并将 base 分支手动改为 `dev`**（GitHub 默认会建议 `master`，需手动切换）。

修改类文件的选项、`\tjsetup` 的键或提示信息时，同时增加或更新对应的测试：

- 在 `test/` 目录中运行（l3build 在 `build.lua` 所在的目录中工作，下面的路径都相对于 `test/`）：`l3build check` 运行全部测试（`l3build check <测试名>` 只运行一个；`testfiles/crossref/` 中要编译两遍的测试用 `l3build check -c config-crossref <测试名>`），不一致时差异写在 `build/test/<测试名>.<引擎>.diff`（`testfiles/crossref/` 的在 `build/test-config-crossref/`）；
- 确认差异是预期的变化后，`l3build save <测试名>` 更新 `testfiles/<测试名>.tlg`（仅 LuaLaTeX 不同时用 `l3build save -e luatex <测试名>`；`testfiles/crossref/` 中的测试用 `l3build save -c config-crossref <测试名>`）。

修改 `scripts/template-files.txt` 列出的文件（`style/` 中的类文件、`Makefile`、`make.bat` 等）时，运行 `bash scripts/update.sh --manifest` 并一同提交 `scripts/template-files.sha256`，否则 CI 的 `scope` 任务报错；`make update` 依据这些哈希值区分写作者自己的改动。`.github/workflows/` 中的工作流（`thesis.yml`）与 `version.txt` 例外：清单中不记录它们的哈希值，因为 Dependabot 每月更新工作流中的 Action 版本，而它的 PR 无法重新生成清单；发布提交则把 `version.txt` 改写为新的版本号，这一行没有可供哈希忽略的 `x-release-please-version` 标记。更新时总是替换它们，并备份原来的文件。新增一个写作者无需修改的模板文件时，把它加入 `scripts/template-files.txt`。

测试使用 TeX Live 2026 与 `.github/tl-packages.txt` 中的宏包（含 `l3build`）；本机没有完整的 TeX Live 时，可在 Pull Request 的 CI 中查看结果。

## 项目历史

| 日期    | 贡献者                                            | 贡献内容                                                                                                                                                                                                 |
| ------- | ------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| 2019.05 | [YukuanHU](https://github.com/YukuanHu)           | 项目起源，上传本科毕业设计论文                                                                                                                                                                           |
| 2021.05 | [ganler](https://github.com/ganler)               | 增强功能（项目结构与平台适配），开始维护新项目                                                                                                                                                           |
| 2022.05 | [skyleaworlder](https://github.com/skyleaworlder) | 开始贡献，整合进 [TJ-CSCCG](https://github.com/TJ-CSCCG)，持续更新改进                                                                                                                                   |
| 2023.04 | [RizhongLin](https://github.com/RizhongLin)       | 开始贡献，负责项目维护和更新                                                                                                                                                                             |
| 2025.04 | —                                                 | 实现基于键值对的类选项，支持更灵活的配置                                                                                                                                                                 |
| 2026    | —                                                 | 迁移至 `ctexbook` 基类，全面对齐 2026 版撰写规范；新增 `biblatex`/`bibtex` 双后端、理工/文科双编号体系（`field`）、信息说明页（`\MakeInfoPage`）、跨页代码环境（`longlisting`）；参考文献样式升级至 GB/T 7714-2025（新增 `@preprint` 预印本类型示例）；CI 升级至 TeX Live 2026；新增 `doctype` 选项与任务书/开题报告/中期报告 3 个独立文档（`taskbook.tex`/`proposal.tex`/`midterm.tex`），任务书起讫周数自动换算 |
| 2026.11 | —                                                 | 新增硕士、博士学位论文（`degree=master\|doctor`），依据研究生院《同济大学研究生学位论文写作参考指南》（2025 年 10 月）：中英文封面（学术学位、专业学位、同等学力）、版式、符号说明、致谢、个人简历及学术成果、原创性声明与版权使用授权书、书脊（`spine.tex`）与盲审版本；新增英文论文（`language=english`，依据本科撰写规范（十四））与著者-出版年制参考文献（`bibstyle`）；可选的 PDF/A-2b 输出（`pdfa`） |

我们非常感谢以上贡献者的付出。如果本项目对你的毕业设计（论文）有所帮助，希望你能在致谢中提及。

## 版本发布

- 提交信息遵循 [Conventional Commits](https://www.conventionalcommits.org/)（`feat:` / `fix:` / `docs:` 等）；[release-please](https://github.com/googleapis/release-please) 据此自动维护版本号与逐版本更新日志 `CHANGELOG.md`（首次自动发布后生成）。
- 发布流程：维护者运行 Promote 工作流（`promote.yml`），把 `master` 快进到 `dev` → release-please 随即生成“release PR”，维护者合并 → 自动创建带更新日志的**草稿 Release** → 核对后手动 **Publish**，随即触发 Publish 工作流构建 CTAN 包与发布 PDF、附加到该 Release 并提交到 CTAN。
- 版本号由 release-please 统一更新（`version.txt` 及各 `\Provides*` 行，配置在 `.github/release-please-config.json`），**无需手动修改**（原 `scripts/bump-version.sh` 已移除）。每次发布只升级修订号（`versioning: always-bump-patch`），与提交类型无关；要升级次版本号或主版本号，维护者在进入 `master` 的某个提交信息末尾写一行 `Release-As: X.Y.Z`，例如向 `dev` 合并 PR 时的 squash 提交。
- 发布的完整步骤、各项发布权限（GitHub App、CTAN 上传者、Overleaf 模板库）及其交接方式见[维护与交接](docs/maintaining.md)。| The full release steps, the release credentials and their handover: [Maintaining and Handover](docs/maintaining.md).

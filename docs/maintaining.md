# 维护与交接 | Maintaining and Handover

本页写给 TJ-CSCCG 的维护者：发布一个版本要做什么，各项发布权限在哪里，以及权限如何交给下一位维护者。每一步都至少要有两位维护者能够完成，这样任何一人离开都不会让模板停止发布。

This page is for TJ-CSCCG maintainers: what a release takes, where each release credential lives, and how it passes to the next maintainer. At least two maintainers must be able to do every step, so that no single departure stops the template from shipping. The English version follows the Chinese one: [English](#english).

## 中文

### 发布一个版本

1. 在 **Actions → Promote → Run workflow** 中运行 Promote，把 `master` 快进到 `dev`。
2. release-please 在 `master` 上开出 release PR（版本号与 `CHANGELOG.md`）。核对更新日志后合并它，release-please 随即创建标签与**草稿** Release。每次发布只升级修订号；要升级次版本号或主版本号，在 Promote 之前，让合并进 `dev` 的某个 PR 的 squash 提交信息以一行 `Release-As: X.Y.Z` 结尾。
3. 核对草稿 Release 后点击 **Publish release**。Publish 工作流编译两份发布 PDF，构建 CTAN 包、`TongjiThesis-overleaf.zip`、`TongjiThesis-update.zip`（`make update` 下载的模板文件与其哈希值）与 `TongjiThesis-style.zip`（旧版 README 仍链接它）并附加到该 Release，移动 `vX.Y` 标签，再把 CTAN 包提交到 CTAN（先校验后上传）。确认这次运行全部通过。
4. CTAN 管理员人工审核后会回信给上传者；TeX Live 随后在一两天内收录新版本。回信提出的问题在下一个版本中修正。
5. 更新 Overleaf 模板库：用 README 中的“在 Overleaf 中打开最新版本”链接打开新版本，从保存模板库条目的那个 Overleaf 项目重新提交（**Submit → Overleaf Gallery**），条目会更新而不是新增。Overleaf 人工审核后上线。

### 发布权限及其交接

| 权限 | 在哪里 | 交接方式 |
| --- | --- | --- |
| 组织所有者 | GitHub 组织的 **People** 页面中角色为 Owner 的成员 | 现任所有者邀请新维护者并设为 Owner；组织要求开启两步验证 |
| GitHub App 令牌 | 组织密钥 `APP_ID`、`APP_PRIVATE_KEY`（Promote 与 Release PR 使用） | 所有者在 App 设置中生成新的私钥并更新组织密钥，然后删除旧私钥 |
| CTAN 上传者 | 仓库变量 `CTAN_UPLOADER`（姓名）、`CTAN_UPDATE`（已收录后为 `true`）与仓库密钥 `CTAN_UPLOADER_EMAIL` | CTAN 只接受包登记的地址发来的更新：由现任上传者从该地址写信给 CTAN（ctan@ctan.org），说明新的上传者姓名与地址；CTAN 确认后，更新变量与密钥 |
| Overleaf 模板库条目 | 保存模板库条目的 Overleaf 项目所属的账户 | 现任持有者把该项目共享给新维护者，或由新维护者从自己的项目提交并请 Overleaf 替换旧条目 |
| Typst 模板（modern-tongji-thesis） | Typst Universe 的 `packages/preview/modern-tongji-thesis/`，由向 typst/packages 提交的 PR 更新 | 任何维护者都可以按 modern-tongji-thesis 的 CONTRIBUTING 提交 |
| 编译环境镜像与字体 | TongjiThesis-env 的 GHCR 镜像、cjk-fonts-for-ctex 的 Release，均由各自仓库的 Publish 工作流发布 | 随组织所有者权限一同交接 |

交接完成后，在组织的讨论区记下新的权限持有者，并检查上表每一项都至少有两人能够完成。

### 成为维护者

持续地审阅 Issue 与 PR、提交修正的贡献者，可以由现任所有者邀请成为维护者。新维护者先完成一次完整发布（在现任维护者的陪同下），再接手上表中的一项权限。

## English

### Releasing a version

1. Run Promote from **Actions → Promote → Run workflow**; it fast-forwards `master` to `dev`.
2. release-please opens its release PR on `master` (the version and `CHANGELOG.md`). Check the changelog and merge it; release-please then creates the tag and a **draft** release. Every release bumps the patch; to move the minor or major, end the squash commit message of a pull request merged into `dev` with a `Release-As: X.Y.Z` line before running Promote.
3. Check the draft and click **Publish release**. The Publish workflow compiles the two release PDFs, builds the CTAN package, `TongjiThesis-overleaf.zip`, `TongjiThesis-update.zip` (the template files and their hashes, which `make update` downloads) and `TongjiThesis-style.zip` (which the READMEs of older copies still link), attaches them to the release, moves the `vX.Y` tag and submits the CTAN package to CTAN (validate, then upload). Confirm that the run passed.
4. A CTAN maintainer reviews the upload and replies to the uploader; TeX Live picks up the new version a day or two later. Fix what the reply raises in the next version.
5. Update the Overleaf gallery: open the new version with the README's "Open the latest version in Overleaf" link and resubmit it from the Overleaf project that holds the gallery entry (**Submit → Overleaf Gallery**), so the entry is updated rather than duplicated. Overleaf reviews it before it goes live.

### Release credentials and their handover

| Credential | Where it lives | How it is handed over |
| --- | --- | --- |
| Organization owner | Members with the Owner role on the organization's **People** page | A current owner invites the new maintainer and makes them an Owner; the organization requires two-factor authentication |
| GitHub App token | Organization secrets `APP_ID` and `APP_PRIVATE_KEY` (used by Promote and Release PR) | An owner generates a new private key in the App's settings, updates the organization secret, then deletes the old key |
| CTAN uploader | Repository variables `CTAN_UPLOADER` (name) and `CTAN_UPDATE` (`true` once CTAN holds the package) and the repository secret `CTAN_UPLOADER_EMAIL` | CTAN accepts updates only from the address it has on record for the package: the current uploader writes to CTAN (ctan@ctan.org) from that address with the new uploader's name and address; once CTAN confirms, update the variables and the secret |
| Overleaf gallery entry | The account that owns the Overleaf project holding the gallery entry | The current holder shares that project with the new maintainer, or the new maintainer submits from their own project and asks Overleaf to replace the old entry |
| Typst template (modern-tongji-thesis) | Typst Universe's `packages/preview/modern-tongji-thesis/`, updated by a pull request to typst/packages | Any maintainer can submit, following modern-tongji-thesis's CONTRIBUTING |
| Build image and fonts | TongjiThesis-env's GHCR image and cjk-fonts-for-ctex's releases, each published by its own repository's Publish workflow | Handed over with organization ownership |

After a handover, record the new holder in the organization's discussions and check that at least two people can do every row above.

### Becoming a maintainer

A current owner can invite contributors who keep reviewing issues and pull requests and sending fixes. A new maintainer first runs one full release alongside a current maintainer, then takes over one of the credentials above.

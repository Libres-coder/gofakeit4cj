# gofakeit4cj

GitCode: <https://gitcode.com/Libres/gofakeit4cj> · AtomGit: <https://atomgit.com/Libres/gofakeit4cj> · GitHub: <https://github.com/Libres-coder/gofakeit4cj>

[![CI](https://github.com/Libres-coder/gofakeit4cj/actions/workflows/ci.yml/badge.svg)](https://github.com/Libres-coder/gofakeit4cj/actions/workflows/ci.yml)
[![release](https://img.shields.io/badge/release-v0.1.0-blue)](CHANGELOG.md)
[![cjc](https://img.shields.io/badge/cjc-1.0.0%2B-blue)](cjpm.toml)
[![cjcov](https://img.shields.io/badge/cjcov-line%20100%25-brightgreen)](docs/coverage-report.md)
[![state](https://img.shields.io/badge/state-%E5%AD%B5%E5%8C%96-orange)](https://gitcode.com/Cangjie-TPC/TPC-Resource)
[![domain](https://img.shields.io/badge/domain-DevTools-blueviolet)](https://gitcode.com/Cangjie-TPC/TPC-Resource)
[![license](https://img.shields.io/badge/license-MIT-green)](LICENSE)
[![points](https://img.shields.io/badge/points-%3F%2F100-lightgrey)](https://gitcode.com/Cangjie-TPC/TPC-Resource)

`gofakeit4cj` 是 Go 语言随机假数据生成库 [gofakeit](https://github.com/brianvoe/gofakeit) 的仓颉（Cangjie）语言移植，当前处于 **孵化阶段（v0.1.0）**：已对齐上游 **358 / 382** 个包级函数（**93.7%**），逐函数状态见 [docs/upstream-parity.md](docs/upstream-parity.md)。

项目仅依赖仓颉标准库（`std.*`），零第三方依赖，适用于单元测试夹具、接口 Mock、演示数据、数据库播种与教学示例。

## 介绍

### 项目特性

- **纯仓颉实现**：全部逻辑使用仓颉编写，仅使用 `std.random`、`std.convert.Parsable`、`std.collection`、`std.unittest` 等标准库。
- **可复现的独立随机源**：每个 `Faker` 实例持有独立的 `std.random.Random`；`Faker(seed)` 之后所有输出由种子唯一决定，多实例互不干扰。
- **覆盖广泛**：388 个公开方法、404 个公开签名、14 个公开类型（`Faker`、`ISBNOptions` 与 12 个 `*Info` 数据类），覆盖人物、地址、互联网、日期时间、Lorem、颜色、电话、金融、商业、Emoji、Minecraft、航空、动物、啤酒、书籍、汽车、名人、食物、Hacker、Hipster、语言、电影、音乐、学校、单词、错误、游戏、短语、文本模板等域。
- **模板引擎**：移植上游 `Generate` 的 `{token}` / `{token:a,b}` 模板引擎，支持 92 个 token。
- **数据驱动**：内嵌 233 个数组、21563 条字符串词条（含上游数据分类索引表），由脚本从上游 `data/*.go` 自动解析生成，避免手工抄写错误。
- **可验证的质量**：67 个 `@TestCase` 全部通过；全部文件行覆盖率 **100.0%**（3453/3453），逻辑代码行覆盖率 **100.0%**（1835/1835）；cjlint MANDATORY 为 0，SUGGESTIONS 全部进入可对账的豁免登记表。
- **开源合规**：MIT 许可证，保留上游 gofakeit 版权与许可声明（见 [LICENSE](LICENSE)、[NOTICE](NOTICE)、[README.OpenSource.md](README.OpenSource.md)）。

### 项目计划

- [x] **Phase 1（MVP）**：`Faker` 核心随机源与数值/字符串原语，人物、地址、互联网、日期时间、Lorem、颜色、电话、金融、商业基础域。
- [x] **Phase 2（数据词表）**：从上游 `data/*.go` 解析并生成 `src/upstream_data.cj`、`src/upstream_pick.cj` 及对应测试。
- [x] **Phase 3（核心逻辑）**：模板引擎、错误/Emoji/文本、支付/金融、结构与 `*Info` 数据类、泛型洗牌、随机 map 键、分类索引、队伍均分、ISBN 校验位等；上游对齐度达到 93.7%（358/382）。
- [ ] **Phase 4（高级生成器）**：`CSV`、`JSON`、`XML`、`SQL`、`FixedWidth`、`Regex`、`Map`、`Template`/`Markdown`/`EmailText`、函数查找注册表 `lookup`、`Struct`/`Slice` 自动填充、图像/SVG、加密货币地址等剩余 24 个上游函数。
- [x] **Phase 5（发布，进行中）**：已发布 v0.1.0 至 GitCode / AtomGit（`Libres/gofakeit4cj`）与 GitHub（`Libres-coder/gofakeit4cj`），GitHub Actions 双工具链 CI 首次运行通过（LTS 1.0.5 + STS 1.2.0）。
- [ ] **Phase 6（社区）**：申请加入 Cangjie-TPC、发布至仓颉中心仓并持续维护。

进度与门禁细节见 [docs/design.md](docs/design.md)、[docs/quality-gate.md](docs/quality-gate.md)、[docs/coverage-report.md](docs/coverage-report.md)。

## 项目架构

```text
gofakeit4cj/
├── cjpm.toml                  # 模块配置（static 库，Cangjie 1.0.0+）
├── README.md / CHANGELOG.md / LICENSE / NOTICE / README.OpenSource.md
├── docs/
│   ├── design.md              # 设计说明（架构、随机层、数据管线、模板引擎）
│   ├── quality-gate.md        # 质量门禁与 cjlint 豁免登记说明
│   ├── coverage-report.md     # 覆盖率报告与测试组织
│   ├── api.md                 # 公开 API 索引（自动生成）
│   └── upstream-parity.md     # 上游 gofakeit 逐函数对齐矩阵（自动生成）
├── examples/demo/             # 可运行示例工程（path 依赖本库）
├── scripts/
│   ├── quality_gate.sh        # 一键质量门禁（build + test + coverage + lint）
│   ├── coverage_summary.py    # 覆盖率解析与阈值判定
│   ├── lint_summary.py        # cjlint 结果与豁免登记表精确对账
│   ├── cjlint_exemptions.json # 建议项豁免登记（精确计数）
│   ├── gen_parity.py          # 生成上游对齐矩阵
│   ├── gen_api_doc.py         # 生成 API 索引
│   ├── parse_gofakeit_data.py # 解析上游 data/*.go 为 JSON 快照
│   ├── gen_cj_upstream.py     # 生成词表与 pick 方法
│   ├── gen_pick_tests.py      # 生成 pick 方法覆盖测试
│   ├── install_sdk.sh         # 下载并校验 Cangjie SDK（CI 用）
│   └── generated_methods.json # 生成的 pick 方法清单
└── src/
    ├── faker.cj               # Faker 核心类、随机源与数值原语
    ├── string.cj              # 字符串、模式替换、UUID
    ├── person.cj / address.cj / internet.cj / lorem.cj / color.cj / phone.cj
    ├── datetime.cj            # 自实现公历换算，不依赖平台时区
    ├── finance.cj / business.cj
    ├── data_*.cj              # 各领域基础词表
    ├── upstream_data.cj       # 上游词表（233 个数组，生成）
    ├── upstream_pick.cj       # 上游 pick 方法（156 个，生成）
    ├── upstream_more.cj       # 上游扩展方法（数值/平台/UA/游戏/语言/短语等）
    ├── upstream_template.cj   # 模板引擎与文本/错误/产品/支付/加权采样
    ├── upstream_structs.cj    # 12 个结构体数据类与工厂方法
    ├── upstream_extra.cj      # 泛型洗牌、随机 map 键、分类索引、队伍均分、ISBN-10/13
    ├── isbn_options.cj        # ISBNOptions 可选参数类
    └── *_test.cj              # 7 个测试文件，18 个测试类，67 个 @TestCase
```

### 接口说明

所有能力都是 `Faker` 类的公开方法（跨文件 `extend Faker` 分布）；使用时只需 `import gofakeit4cj.*`：

| 模块 | 代表方法 | 说明 |
|---|---|---|
| 核心（`faker.cj`） | `Faker()`、`Faker(seed)`、`bool()`、`number(min, max)`、`float64Range(min, max)`、`int64Below(max)` | 独立随机源与溢出安全数值原语 |
| 字符串（`string.cj`） | `letter()`、`randomString(length)`、`lexify`、`numerify`、`bothify`、`shuffleString`、`uuid()` | 模式替换、混淆与 UUID v4 |
| 人物 / 地址 / 互联网 | `name()`、`job()`、`address()`、`email()`、`url()`、`ipv4Address()`、`userAgent()`、`password(length:)` | 常见测试数据域 |
| 日期时间（`datetime.cj`） | `date()`、`dateRange(start, end)`、`dateTime()`、`unixTime()`、`timeZoneOffset()` | 公历换算与格式化 |
| Lorem / 颜色 / 电话 | `sentence(wordCount:)`、`paragraph(...)`、`quoteText()`、`hexColor()`、`rgbColorString()`、`phoneFormatted()`、`e164Phone()` | 文本与展示数据 |
| 金融 / 商业 | `creditCardNumber()`（Luhn 合法）、`creditCardCvv()`、`currencyShort()`、`company()`、`productName()`、`productPrice()` | 金融与商品数据 |
| 上游扩展 | `generate(template)`、`emoji()`、`errorObject()`、`hackerPhrase()`、`productDescription()`、`weighted<T>(options, weights)`、`uuid()` 等 358 个对齐函数 | 模板引擎及上游语言/平台/错误/短语等域 |
| 结构体 | `addressInfo()`、`person()`、`book()`、`car()`、`movie()`、`creditCard()`、`product()` 等；类型 `AddressInfo`、`PersonInfo` 等 12 个类 | 结构化返回 |
| 集合/时间/工具（`upstream_extra.cj`） | `shuffleAnySlice<T>(values)`、`randomMapKey<K, V>(map)`、`categories()`、`teams(people, teamNames)`、`productISBN(options:)`、`pastDate()`、`futureDate()` | 泛型洗牌、确定性 map 抽样、分类索引、队伍均分、ISBN-10/13、当前时间 ±1–12 小时（`std.time.DateTime`） |

- 完整公开签名索引：[docs/api.md](docs/api.md)（自动生成）
- 与上游的逐函数对应关系及命名差异：[docs/upstream-parity.md](docs/upstream-parity.md)

命名与语义约定（详见对齐矩阵）：

- 上游 `Address` / `Job` 返回结构体，本库对应 `addressInfo()` / `jobInfo()`；返回字符串的便利方法为 `address()` / `job()`。
- 上游 `CreditCardInfo.Type`、`CarInfo.Type` 因 `type` 是仓颉关键字，改名为 `cardType`、`carType`。
- 上游 `Weighted` 返回 `(any, error)`，本库 `weighted<T>()` 对非法输入抛出 `IllegalArgumentException`；`Generate` 直接返回 `String`。
- 上游 `ShuffleAnySlice(v any)` 依赖反射，本库为泛型 `shuffleAnySlice<T>(values: Array<T>): Array<T>`（原地打乱并返回）；`randomMapKey` 对空 map 返回 `None`；`teams`/`categories` 返回 `HashMap`，不修改入参；`ProductISBN` 的可选参数由 `productISBN(options!: ?ISBNOptions = None)` 与 `ISBNOptions` 承载，空分隔符与未知版本的回退行为与上游一致；`PastDate`/`FutureDate` 上游返回 Go `time.Time`，本库返回 `std.time.DateTime`（本地时区，`DateTime.now().addHours(∓number(1, 12))`）。

## 使用说明

### 环境要求

- 仓颉工具链：**Cangjie 1.0.0 及以上**（`cjc`、`cjpm`、`cjcov`、`cjlint`）
- 已在以下环境实测全部质量门禁通过：Windows x86_64 Cangjie 1.0.0；Linux x86_64（WSL Ubuntu 22.04）Cangjie 1.0.5 LTS 与 1.2.0 STS；同一 `Faker(42u64)` 示例输出跨平台逐行一致
- `.github/workflows/ci.yml` 在 `ubuntu-latest` 上对 1.0.5 / 1.2.0 两个矩阵执行同一门禁；公开仓库首次 GitHub Actions 运行已通过（`lts (Cangjie 1.0.5)` 与 `sts (Cangjie 1.2.0)` 两个 job 均 success）。

### 作为依赖使用

本库尚未发布到仓颉中心仓，当前通过路径依赖使用。在你自己模块的 `cjpm.toml` 中加入：

```toml
[dependencies]
  gofakeit4cj = { path = "/path/to/gofakeit4cj" }
```

### 示例代码

```cangjie
import gofakeit4cj.*

main() {
    let f = Faker(42u64)          // 固定种子可复现；Faker() 使用系统随机源

    println(f.name())             // Betty Lewis
    println(f.email())            // scott.4650@nwlhnusypuy.me
    println(f.address())          // 708 Franklin Way, Tucson, DE 13010
    println(f.phoneFormatted())   // (662) 363-4858
    println(f.dateTime())         // 1994-04-10 18:50:53
    println(f.sentence(wordCount: 8))
    println(f.hexColor())         // #1a7bc3
    println(f.creditCardNumber()) // 9403997770247352
    println(f.uuid())             // 64f6d7f3-2004-4c95-ac88-3d2a10a415cb
    println(f.generate("Hi {firstname} {lastname}, welcome to {company}!"))
}
```

完整示例见 [`examples/demo`](examples/demo/src/main.cj)：

```bash
cd examples/demo
cjpm run
```

### 实际输出样例（`Faker(42u64)`）

```text
name        : Betty Lewis
name(male)  : Timothy Walker
email       : scott.4650@nwlhnusypuy.me
safeEmail   : johnson.276@example.org
phone       : (662) 363-4858
address     : 708 Franklin Way, Tucson, DE 13010
city/state  : Phoenix, Montana (MS)
country     : Russia (SA)
company     : Ramirez Inc
job         : Principal Applications Assistant
product     : Licensed Bike / Music
url         : https://dzshjg.io/itwnhm
ipv4        : 140.16.185.93
ipv6        : bbea:7f37:3653:eebd:d4c5:24bf:9f1e:418e
mac         : 47:16:62:80:B1:24
uuid        : 64f6d7f3-2004-4c95-ac88-3d2a10a415cb
color       : turquoise #1a7bc3 rgb(127, 240, 9)
date        : 2037-06-28
datetime    : 1994-04-10 18:50:53
dateRange   : 2026-05-03
sentence    : Ex duis voluptate magna incididunt tempor sit duis.
question    : What is the meaning of life?
quote       : Programs must be written for people to read... - Harold Abelson
creditCard  : Visa 9403997770247352 exp 12/28 cvv 204
password    : v*c&W@$$PwU0ngz^
```

> `state()` 与 `stateAbbrev()`、`country()` 与 `countryCode()` 是相互独立的随机抽取，分别调用时可能不对应，这是刻意保留的“独立字段”语义。

### 开发与测试

```bash
# 激活仓颉 SDK 环境（cjc / cjpm / cjcov / cjlint 在 PATH 中）后：
cjpm build
cjpm test
bash scripts/quality_gate.sh     # 一键门禁：构建 + 测试 + 覆盖率 + cjlint 对账
python scripts/gen_parity.py <gofakeit-clone>   # 重新生成上游对齐矩阵
python scripts/gen_api_doc.py                   # 重新生成 API 索引
```

## 质量与验证

| 指标 | 当前值 | 说明 |
|---|---|---|
| 上游 API 对齐 | **358 / 382（93.7%）** | 剩余 24 个见 [docs/upstream-parity.md](docs/upstream-parity.md) |
| 公开方法 | 388 个（404 个公开签名） | 见 [docs/api.md](docs/api.md) |
| 单元测试 | **67 / 67 通过**，FAILED=0，ERROR=0 | 18 个测试类，7 个测试文件 |
| 行覆盖率（逻辑代码） | **1835 / 1835 = 100.0%** | 门禁阈值 ≥ 90%，`cjcov` |
| 行覆盖率（全部文件） | 3453 / 3453 = 100.0%（1.2.0 为 3435/3435） | 含数据表与测试 |
| 分支覆盖率（逻辑代码） | 1378 / 1940 = 71.0%（Windows 1.0.0；Linux 为 75.5%） | `cjcov` 实验性指标，持续改进 |
| cjlint | MANDATORY 0；SUGGESTIONS 172（全部登记对账） | 见 [docs/quality-gate.md](docs/quality-gate.md) |
| 多工具链验证 | Windows 1.0.0 / Linux 1.0.5 LTS / Linux 1.2.0 STS 全部 PASS | 详见 [docs/quality-gate.md](docs/quality-gate.md) |
| 质量门禁 | `RESULT: PASS (all gates green)` | `bash scripts/quality_gate.sh` |

> 诚实声明：本项目是**部分移植**，在 [docs/upstream-parity.md](docs/upstream-parity.md) 达到 100% 之前不会宣称“全量移植”。剩余 24 个上游函数主要是文档/格式生成器（CSV/JSON/XML/SQL/FixedWidth/Regex/Map/Template/Markdown/EmailText）、反射填充（Struct/Slice）、lookup 注册表、图像/SVG 与加密货币地址等需要额外子系统的能力。

## 约束与限制

- 部分移植：当前对齐上游 358 / 382 个包级函数（93.7%），剩余 24 个函数（文档/格式生成器、`Struct`/`Slice` 反射填充、`lookup` 注册表、图像/SVG、加密货币地址）尚未实现；依赖这些高级能力的场景请等待后续版本。
- 词表数据以生成时的上游快照（`a3469f4`，2026-12-27）为准；上游新增词条需重新运行 `scripts/parse_gofakeit_data.py` 与 `scripts/gen_cj_upstream.py`。
- 运行环境需要 Cangjie 1.0.0 及以上；已在 Windows x86_64（1.0.0）与 Linux x86_64（1.0.5 LTS、1.2.0 STS）验证，Cangjie 1.1.x 未单独实测。
- 不包含 CLI 与 HTTP Server；`Struct`/`Slice` 等依赖运行时反射的上游能力不在已移植范围内。

## 开源协议

本项目采用 [MIT](LICENSE) 许可证，上游 [brianvoe/gofakeit](https://github.com/brianvoe/gofakeit) 同为 MIT License（Copyright (c) 2015 Brian Voelker）；词表数据来源与版权声明见 [NOTICE](NOTICE) 与 [README.OpenSource.md](README.OpenSource.md)。

## 参与贡献

- **维护者**：Libres（GitCode / AtomGit：`Libres`，GitHub：`Libres-coder`）
- **Committer**：待 Cangjie-TPC 社区审核通过后补充
- **许可证**：[MIT](LICENSE)；上游 [brianvoe/gofakeit](https://github.com/brianvoe/gofakeit) 为 MIT License，Copyright (c) 2015 Brian Voelker，声明见 [NOTICE](NOTICE) 与 [README.OpenSource.md](README.OpenSource.md)

欢迎通过 Issue 与 Pull Request 参与贡献：

1. 提交 Issue 描述问题或需求（建议附最小复现与期望行为）；
2. Fork 并创建分支，修改 `src/` 并在 `src/*_test.cj` 中补齐单元测试；
3. 本地运行 `bash scripts/quality_gate.sh`，确保构建、测试、覆盖率（≥90%）、cjlint 四道门禁全部通过；如新增 cjlint 豁免，须同步更新 `scripts/cjlint_exemptions.json` 的精确计数并说明原因；
4. 若新增/修改公开 API，运行 `python scripts/gen_parity.py <gofakeit-clone>` 与 `python scripts/gen_api_doc.py` 更新文档；
5. 提交 PR，并在提交信息中添加 `Signed-off-by: 你的名字 <邮箱>`（DCO）。

## 相关文档

- [docs/upstream-parity.md](docs/upstream-parity.md) — 上游 gofakeit API 对齐矩阵（自动生成）
- [docs/api.md](docs/api.md) — 公开 API 索引（自动生成）
- [docs/design.md](docs/design.md) — 设计与实现说明
- [docs/quality-gate.md](docs/quality-gate.md) — 质量门禁与 cjlint 豁免登记
- [docs/coverage-report.md](docs/coverage-report.md) — 覆盖率与测试报告

## English Summary

`gofakeit4cj` is a pure-Cangjie port of the Go fake-data library [gofakeit](https://github.com/brianvoe/gofakeit), currently in incubation (v0.1.0). It exposes 388 public methods on a `Faker` class with an isolated, seedable random source, aligned with 358 of 382 upstream package-level functions (93.7%); the per-function matrix is in `docs/upstream-parity.md`. It depends only on the Cangjie standard library, ships with 67 passing `@TestCase` tests, 100% line coverage (3453/3453 total on 1.0.x, 3435/3435 on 1.2.0; 1835/1835 logic lines, cjcov) and a quality gate (`bash scripts/quality_gate.sh`) covering build, tests, coverage ≥ 90% and cjlint with reconciled suggestion exemptions. Verified with all gates green on Cangjie 1.0.0 (Windows x86_64) and, via WSL Ubuntu 22.04, Cangjie 1.0.5 (LTS) and 1.2.0 (STS) on Linux x86_64; the seeded demo output is identical across platforms. A GitHub Actions workflow runs the same gate on Ubuntu for 1.0.5 and 1.2.0; its first public run passed both matrix jobs. Repositories: GitCode/AtomGit `Libres/gofakeit4cj`, GitHub `Libres-coder/gofakeit4cj`. Licensed under MIT with upstream attribution in `NOTICE` and `README.OpenSource.md`.

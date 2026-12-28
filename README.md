# gofakeit4cj

GitCode：<https://gitcode.com/Libres/gofakeit4cj> ｜ AtomGit：<https://atomgit.com/Libres/gofakeit4cj> ｜ GitHub：<https://github.com/Libres-coder/gofakeit4cj>

[![CI](https://github.com/Libres-coder/gofakeit4cj/actions/workflows/ci.yml/badge.svg)](https://github.com/Libres-coder/gofakeit4cj/actions/workflows/ci.yml)
[![release](https://img.shields.io/badge/release-v0.1.0-blue)](CHANGELOG.md)
[![cjc](https://img.shields.io/badge/cjc-1.0.0%2B-blue)](cjpm.toml)
[![cjcov](https://img.shields.io/badge/cjcov-line%20100%25-brightgreen)](docs/coverage-report.md)
[![state](https://img.shields.io/badge/state-%E5%AD%B5%E5%8C%96-orange)](https://gitcode.com/Cangjie-TPC/TPC-Resource)
[![domain](https://img.shields.io/badge/domain-DevTools-blueviolet)](https://gitcode.com/Cangjie-TPC/TPC-Resource)
[![license](https://img.shields.io/badge/license-MIT-green)](LICENSE)
[![points](https://img.shields.io/badge/points-%3F%2F100-lightgrey)](https://gitcode.com/Cangjie-TPC/TPC-Resource)

gofakeit4cj 把 Go 的假数据生成库 [gofakeit](https://github.com/brianvoe/gofakeit) 搬到了仓颉上。它现在能覆盖上游 382 个包级函数里的 **367 个（96.1%）**，每个函数对不对得上、哪里有改名，都记在 [docs/upstream-parity.md](docs/upstream-parity.md) 里，没有含糊带过的“基本兼容”。

## 介绍

写单测、造演示数据、给数据库塞种子数据的时候，总得有人来编名字、地址、邮箱、日期这些看起来像真的东西。gofakeit 在 Go 里很常用，仓颉这边一直缺少一个功能对等的库，gofakeit4cj 就是补这个缺口。

它只依赖仓颉标准库，不引第三方包。所有方法挂在 `Faker` 类上，每个实例自带一个 `std.random.Random`，所以 `Faker(seed)` 之后结果可复现，各个实例之间也不会互相串随机数——这一点在并行测试里挺重要。

### 项目特性

- 纯仓颉实现，零第三方依赖，只用到 `std.random`、`std.collection`、`std.convert.Parsable`、`std.sort`、`std.time` 和测试用的 `std.unittest`。
- `Faker()` 用系统随机源，`Faker(seed)` 给定种子后同一串调用得到同一串结果；`examples/demo` 里 `Faker(42u64)` 的输出在 Windows 和 Linux 上逐行一样。
- 目前有 400 个公开方法、418 个公开签名、19 个公开类型（`Faker`、`ISBNOptions`、`SVGOptions`、`Param`、`MapParams`、`Info`、`Field` 和 12 个 `*Info` 数据类）。
- 搭好了 `lookup` 注册表：`newMapParams`、`addFuncLookup`、`getFuncLookup`、`removeFuncLookup`、`getRandomSimpleFunc`，以及 `Info`、`Param`、`MapParams`、`Field` 四个类型，后面做 CSV/JSON/XML/SQL 等生成器可以直接复用。
- 词表不是手抄的：`scripts/parse_gofakeit_data.py` 解析上游 `data/*.go`，`scripts/gen_cj_upstream.py` 生成 233 个数组、21563 条字符串，其中 156 个简单 `getRandValue` 方法直接由脚本生成，测试也一起生成。
- 对齐了上游的 `Generate` 模板引擎，支持 92 个 `{token}`，包括 `{number:1,10}` 这种带参数的形式，以及 `#`、`?` 的替换规则。
- 72 个 `@TestCase` 全过；`cjcov` 行覆盖率 100%（全部文件 3763/3763，逻辑代码 1976/1976）；`cjlint` 没有 mandatory 问题。
- 在三套工具链上跑过完整门禁：Windows x86_64 的 Cangjie 1.0.0，WSL Ubuntu 22.04 里的 Cangjie 1.0.5 LTS 和 1.2.0 STS；GitHub Actions 的 LTS/STS 双矩阵首次运行也通过了。
- MIT 许可，上游 gofakeit 的版权与许可声明保留在 [LICENSE](LICENSE)、[NOTICE](NOTICE) 和 [README.OpenSource.md](README.OpenSource.md) 中。

### 项目计划

- [x] **Phase 1（MVP）**：`Faker` 核心随机源和数值/字符串原语，人物、地址、互联网、日期时间、Lorem、颜色、电话、金融、商业这些基础域。
- [x] **Phase 2（数据词表）**：从上游 `data/*.go` 解析并生成 `src/upstream_data.cj`、`src/upstream_pick.cj`，配套测试由脚本生成。
- [x] **Phase 3（核心逻辑）**：模板引擎，错误、Emoji、文本、支付、金融、产品相关函数，12 个 `*Info` 数据类，以及泛型洗牌、随机 map 键、分类索引、队伍均分、ISBN 校验位、`PastDate`/`FutureDate`、`Svg` 和几个加密货币地址字符串。
- [ ] **Phase 4（剩余 15 个函数）**：`lookup` 注册表已经搭起来了；剩下 `CSV`、`JSON`、`XML`、`SQL`、`FixedWidth`、`Regex`、`Map`，`Template`/`Markdown`/`EmailText` 文档模板，`Struct`/`Slice` 反射填充，以及 `Image`/`ImageJpeg`/`ImagePng` 图像编码。
- [x] **Phase 5（发布）**：v0.1.0 已推到 GitCode / AtomGit（`Libres/gofakeit4cj`）和 GitHub（`Libres-coder/gofakeit4cj`），仓库带 `v0.1.0` tag，GitHub Actions 双工具链 CI 已跑通。
- [ ] **Phase 6（社区）**：等 Phase 4 收尾、项目再成熟一些，再去申请 Cangjie-TPC 和仓颉中心仓。现在先不急着提交申请。

## 项目架构

核心就是一个 `Faker` 类（`src/faker.cj`），其余能力用 `extend Faker` 按领域拆在不同文件里。数据词表和模板引擎分开放，生成脚本也留在 `scripts/` 里，改上游数据后可以重跑，不用手工改几千行数组。

### 源码目录

```text
gofakeit4cj/
├── cjpm.toml                  # 模块配置（static 库，Cangjie 1.0.0+）
├── README.md / CHANGELOG.md / LICENSE / NOTICE / README.OpenSource.md
├── docs/
│   ├── design.md              # 架构、随机层、数据管线、模板引擎等说明
│   ├── quality-gate.md        # 质量门禁与 cjlint 豁免登记说明
│   ├── coverage-report.md     # 覆盖率数字和测试分布
│   ├── api.md                 # 公开 API 索引（自动生成）
│   └── upstream-parity.md     # 上游逐函数对齐矩阵（自动生成）
├── examples/demo/             # 可运行示例（path 依赖本库）
├── scripts/
│   ├── quality_gate.sh        # 一键门禁：build + test + coverage + lint
│   ├── coverage_summary.py    # 解析 cjcov HTML 报告并执行 90% 阈值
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
    ├── datetime.cj            # 自己写的公历换算，不依赖平台时区
    ├── finance.cj / business.cj
    ├── data_*.cj              # 各领域基础词表
    ├── upstream_data.cj       # 上游词表（233 个数组，脚本生成）
    ├── upstream_pick.cj       # 上游 pick 方法（156 个，脚本生成）
    ├── upstream_more.cj       # 数值/平台/UA/游戏/语言/短语等扩展
    ├── upstream_template.cj   # 模板引擎与错误/Emoji/文本/产品/支付/加权采样
    ├── upstream_structs.cj    # 12 个 *Info 数据类与对应方法
    ├── upstream_extra.cj      # 洗牌、随机 map 键、分类索引、队伍分配、ISBN、时间、Svg、支付字符串
    ├── isbn_options.cj        # ISBNOptions
    ├── svg_options.cj         # SVGOptions
    ├── lookup.cj              # lookup 注册表与 Info/Param/MapParams/Field
    └── *_test.cj              # 8 个测试文件，19 个测试类，72 个 @TestCase
```

### 接口说明

所有方法都在 `Faker` 上，`import gofakeit4cj.*` 之后直接用。这里列几类常用的，完整签名看 [docs/api.md](docs/api.md)：

| 范围 | 方法举例 |
|---|---|
| 核心 | `Faker()`、`Faker(seed)`、`bool()`、`number(min, max)`、`float64Range(min, max)`、`int64Below(max)` |
| 字符串 | `letter()`、`randomString(length)`、`lexify`、`numerify`、`bothify`、`shuffleString`、`uuid()` |
| 人物 / 地址 / 互联网 | `name()`、`job()`、`address()`、`email()`、`url()`、`ipv4Address()`、`userAgent()`、`password(length:)` |
| 日期时间 | `date()`、`dateRange(start, end)`、`dateTime()`、`unixTime()`、`timeZoneOffset()`、`pastDate()`、`futureDate()` |
| 文本 / 颜色 / 电话 | `sentence(wordCount:)`、`paragraph(...)`、`quoteText()`、`hexColor()`、`rgbColorString()`、`phoneFormatted()`、`e164Phone()` |
| 金融 / 商业 | `creditCardNumber()`（Luhn 合法）、`creditCardCvv()`、`currencyShort()`、`company()`、`productName()`、`productPrice()` |
| 模板与生成器 | `generate(template)`、`emoji()`、`errorObject()`、`hackerPhrase()`、`productDescription()`、`weighted<T>(options, weights)` |
| 集合 / 工具 | `shuffleAnySlice<T>(values)`、`randomMapKey(map)`、`categories()`、`teams(people, teamNames)`、`productISBN(options:)`、`svg(options:)` |
| 函数查找 | 顶层函数 `newMapParams()`、`addFuncLookup(name, info)`、`getFuncLookup(name)`、`removeFuncLookup(name)`、`getRandomSimpleFunc(f)`；类型 `Info`、`Param`、`MapParams`、`Field` |
| 结构体 | `addressInfo()`、`person()`、`book()`、`car()`、`movie()`、`creditCard()`、`product()` 等，类型是 `AddressInfo`、`PersonInfo` 等 12 个类 |

和上游有几处不得不做的调整，都记在对齐矩阵里：

- 上游 `Address` / `Job` 返回结构体，这边对应 `addressInfo()` / `jobInfo()`；另外保留了返回字符串的 `address()` / `job()`。
- `CreditCardInfo.Type`、`CarInfo.Type`、`SVGOptions.Type` 里的 `type` 是仓颉关键字，分别改成了 `cardType`、`carType`、`svgType`。
- `Weighted` 上游返回 `(any, error)`，这里 `weighted<T>()` 遇到非法输入直接抛 `IllegalArgumentException`；`Generate` 这里返回 `String`。
- `PastDate` / `FutureDate` 上游返回 Go 的 `time.Time`，这里返回 `std.time.DateTime`，同样是当前本地时间往前或往后 1–12 小时。
- `ShuffleAnySlice(v any)` 靠反射，这里写成泛型 `shuffleAnySlice<T>(values: Array<T>)`，原地打乱后把同一个数组返回。

## 使用说明

### 环境要求

- 仓颉工具链 1.0.0 及以上，需要 `cjc`、`cjpm`、`cjcov`、`cjlint`。
- 实际跑通过的组合：Windows x86_64 + Cangjie 1.0.0；WSL Ubuntu 22.04 + Cangjie 1.0.5 LTS 和 1.2.0 STS。
- `.github/workflows/ci.yml` 在 `ubuntu-latest` 上对 LTS/STS 两个版本跑同一套门禁，公开仓库的首次运行已经通过（`lts (Cangjie 1.0.5)` 和 `sts (Cangjie 1.2.0)` 两个 job 都是 success）。

### 作为依赖使用

还没发到仓颉中心仓，现在先用路径依赖：

```toml
[dependencies]
  gofakeit4cj = { path = "/path/to/gofakeit4cj" }
```

### 示例代码

```cangjie
import gofakeit4cj.*

main() {
    let f = Faker(42u64)          // 固定种子可复现；Faker() 用系统随机源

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

[`examples/demo`](examples/demo/src/main.cj) 是一个能直接跑的工程：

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

`state()` 和 `stateAbbrev()`、`country()` 和 `countryCode()` 是各自独立抽的，分开调用时可能对不上，上游也是这个行为。

### 开发与测试

```bash
# 先激活仓颉 SDK（cjc / cjpm / cjcov / cjlint 在 PATH 里）
cjpm build
cjpm test
bash scripts/quality_gate.sh     # 构建 + 测试 + 覆盖率 + cjlint 对账
python scripts/gen_parity.py <gofakeit-clone>   # 重新生成对齐矩阵
python scripts/gen_api_doc.py                   # 重新生成 API 索引
```

验证环境时可以直接用 `bash scripts/install_sdk.sh lts` 或 `bash scripts/install_sdk.sh sts` 下载 SDK（sha256 固定），或者参考 `docs/quality-gate.md` 里写的激活方式。

## 质量与验证

| 项目 | 现状 |
|---|---|
| 上游函数对齐 | 367 / 382（96.1%），还剩 15 个，见 [docs/upstream-parity.md](docs/upstream-parity.md) |
| 公开方法 / 签名 / 类型 | 400 / 418 / 19 |
| 测试 | 72 个 `@TestCase` 全过（19 个测试类，8 个测试文件） |
| 行覆盖率 | 逻辑代码 1976/1976 = 100.0%；全部文件 3763/3763 = 100.0%（1.2.0 是 3744/3744） |
| 分支覆盖率 | `cjcov` 的实验性指标：Windows 1.0.0 上 LOGIC 71.2%、ALL 62.6%；Linux 上是 76.0% / 72.3% |
| cjlint | mandatory 0；建议项 185 条（Cangjie 1.0.x），1.2.0 自带 cjlint 只报 160 条，按工具链精确对账 |
| 三工具链门禁 | Windows 1.0.0、Linux 1.0.5 LTS、Linux 1.2.0 STS 全部 PASS |
| GitHub Actions | 双矩阵首次运行通过（run 52187487215） |

分支覆盖率是实验性数字，不同平台统计口径不一样，所以门禁只看行覆盖率（阈值 90%），不拿分支数卡人。覆盖率细节和各文件数字在 [docs/coverage-report.md](docs/coverage-report.md)，门禁怎么跑的写在 [docs/quality-gate.md](docs/quality-gate.md)。

还差 15 个函数没搬：`CSV`、`JSON`、`XML`、`SQL`、`FixedWidth`、`Regex`、`Map`，`Template`/`Markdown`/`EmailText`，`Struct`/`Slice`，还有 `Image`/`ImageJpeg`/`ImagePng`。`lookup` 注册表这层已经先搭好了，接下来做那些按字段生成文档的生成器会省事不少；在补齐之前，这个库不能算“全量移植”。

## 约束与限制

- 当前只对齐了 367 / 382 个上游函数；要用到上面那 15 个函数的场景暂时还不行。
- 词表是上游快照（`a3469f4`，2026-12-27）生成的，上游以后新增词条需要重跑 `scripts/parse_gofakeit_data.py` 和 `scripts/gen_cj_upstream.py`。
- 需要 Cangjie 1.0.0 及以上；1.1.x 没单独测过。
- 没有 CLI 和 HTTP Server，也没有 `Struct`/`Slice` 那种靠反射按 tag 自动填字段的能力。

## 开源协议

[MIT](LICENSE)。上游 [brianvoe/gofakeit](https://github.com/brianvoe/gofakeit) 也是 MIT License（Copyright (c) 2015 Brian Voelker），词表来源和声明在 [NOTICE](NOTICE) 与 [README.OpenSource.md](README.OpenSource.md)。

## 参与贡献

- **维护者**：Libres（GitCode / AtomGit：`Libres`，GitHub：`Libres-coder`）
- **许可证**：[MIT](LICENSE)，上游声明见 [NOTICE](NOTICE) 与 [README.OpenSource.md](README.OpenSource.md)

Issue 和 PR 都欢迎。提 PR 前先在本地跑一遍 `bash scripts/quality_gate.sh`，四道门禁都得绿；如果确实新增了 cjlint 豁免，记得同步改 `scripts/cjlint_exemptions.json` 里的计数并写清楚原因。改了公开 API 的话，顺手跑一下 `python scripts/gen_parity.py` 和 `python scripts/gen_api_doc.py` 更新文档。提交信息请带上 `Signed-off-by: 你的名字 <邮箱>`。

## 相关文档

- [docs/upstream-parity.md](docs/upstream-parity.md)：上游 gofakeit 逐函数对齐矩阵（脚本生成）
- [docs/api.md](docs/api.md)：公开 API 索引（脚本生成）
- [docs/design.md](docs/design.md)：设计说明
- [docs/quality-gate.md](docs/quality-gate.md)：质量门禁与 cjlint 豁免登记
- [docs/coverage-report.md](docs/coverage-report.md)：覆盖率和测试分布

## English Summary

`gofakeit4cj` is a Cangjie port of the Go fake-data library [gofakeit](https://github.com/brianvoe/gofakeit), currently at v0.1.0. It aligns with 367 of the 382 upstream package-level functions (96.1%); the per-function matrix lives in `docs/upstream-parity.md`. Everything is exposed as methods on a `Faker` class with its own seedable `std.random.Random` (400 public methods, 418 signatures, 19 public types, including the new lookup registry types `Info`, `Param`, `MapParams` and `Field`). The library has no third-party dependencies and ships with 72 passing `@TestCase` tests, 100% line coverage (3763/3763 total, 1976/1976 logic lines on Cangjie 1.0.x; 3744/3744 on 1.2.0), and a quality gate (`bash scripts/quality_gate.sh`) that checks build, tests, coverage ≥ 90% and cjlint with reconciled suggestion exemptions. It has been verified on Cangjie 1.0.0 (Windows x86_64), 1.0.5 LTS and 1.2.0 STS (Linux x86_64 via WSL Ubuntu 22.04), and the GitHub Actions matrix passed its first run. Repositories: GitCode/AtomGit `Libres/gofakeit4cj`, GitHub `Libres-coder/gofakeit4cj`. Licensed under MIT with upstream attribution in `NOTICE` and `README.OpenSource.md`.

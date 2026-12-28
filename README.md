# gofakeit4cj

GitCode：<https://gitcode.com/Libres/gofakeit4cj>  ｜ GitHub：<https://github.com/Libres-coder/gofakeit4cj>

[![CI](https://github.com/Libres-coder/gofakeit4cj/actions/workflows/ci.yml/badge.svg)](https://github.com/Libres-coder/gofakeit4cj/actions/workflows/ci.yml)
[![release](https://img.shields.io/badge/release-v0.1.0-blue)](CHANGELOG.md)
[![cjc](https://img.shields.io/badge/cjc-1.0.0%2B-blue)](cjpm.toml)
[![cjcov](https://img.shields.io/badge/cjcov-line%20100%25-brightgreen)](docs/coverage-report.md)
[![state](https://img.shields.io/badge/state-%E5%AD%B5%E5%8C%96-orange)](https://gitcode.com/Cangjie-TPC/TPC-Resource)
[![domain](https://img.shields.io/badge/domain-DevTools-blueviolet)](https://gitcode.com/Cangjie-TPC/TPC-Resource)
[![license](https://img.shields.io/badge/license-MIT-green)](LICENSE)
[![points](https://img.shields.io/badge/points-%3F%2F100-lightgrey)](https://gitcode.com/Cangjie-TPC/TPC-Resource)

gofakeit4cj 把 Go 的假数据生成库 [gofakeit](https://github.com/brianvoe/gofakeit) 搬到了仓颉上。它现在能覆盖上游 382 个包级函数里的 **377 个（98.7%）**，每个函数对不对得上、哪里有改名，都记在 [docs/upstream-parity.md](docs/upstream-parity.md) 里，没有含糊带过的“基本兼容”。

## 介绍

写单测、造演示数据、给数据库塞种子数据的时候，总得有人来编名字、地址、邮箱、日期这些看起来像真的东西。gofakeit 在 Go 里很常用，仓颉这边一直缺少一个功能对等的库，gofakeit4cj 就是补这个缺口。

它只依赖仓颉标准库，不引第三方包。所有方法挂在 `Faker` 类上，每个实例自带一个 `std.random.Random`，所以 `Faker(seed)` 之后结果可复现，各个实例之间也不会互相串随机数——这一点在并行测试里挺重要。

### 项目特性

- 纯仓颉实现，零第三方依赖，只用到 `std.random`、`std.collection`、`std.convert.Parsable`、`std.sort`、`std.time` 和测试用的 `std.unittest`。
- `Faker()` 用系统随机源，`Faker(seed)` 给定种子后同一串调用得到同一串结果；`examples/demo` 里 `Faker(42u64)` 的输出在 Windows 和 Linux 上逐行一样。
- 目前有 422 个公开方法、451 个公开签名、27 个公开类型（`Faker`、`ISBNOptions`、`SVGOptions`、`CSVOptions`、`JSONOptions`、`XMLOptions`、`SQLOptions`、`FixedWidthOptions`、`TemplateOptions`、`MarkdownOptions`、`EmailOptions`、`Param`、`MapParams`、`Info`、`Field` 和 12 个 `*Info` 数据类）。
- `lookup` 注册表不是空架子：`scripts/gen_lookup_builtin.py` 从上游 `AddFuncLookup` 定义生成并注册了 362 条内置函数元数据（显示名、分类、说明、示例、选项类型、参数表、别名、关键词、内容类型和生成回调），`Info` 上带 `getField`/`getString`/`getInt` 等参数读取器，`password`、`number`、`dice`、`svg`、`teams`、`regex`、`map`、`template`、`markdown`、`email_text` 等带参数或校验的复杂条目（共 39 个）也接上了回调；还有 7 条（日期格式化、图像编码和带完整选项的 `creditcardnumber`）暂时没注册，原因在 [docs/design.md](docs/design.md) 第 8 节写明。
- 数据格式生成器：`csv`、`json`、`xml`、`sql`、`fixedWidth` 五个都按 `Field` 列表逐行生成，支持 `autoincrement`、嵌套 JSON 字段、随机选项、缩进/分隔符/表头等配置。
- 正则与 Map：`regex(pattern)` 按 RE2/Perl 语法生成匹配串，支持字面量、转义、字符类（含 Perl/POSIX/Unicode 类）、分组、标志、量词、锚点和分支，非法模式返回 `"Could not parse regex string"`；`map()` 生成 3–10 项的 `HashMap<String, Any>`，值包含字符串、整数、`Float32`、字符串数组和单键嵌套 map。`generate` 模板也支持 `{regex:...}` 占位符（保留模式里的 `#`/`?`）、嵌套花括号，以及未在静态表里登记的 lookup 名称回退。
- 文档模板：`template(text, options:)` 实现了 Go `text/template` 的子集（动作、空白裁剪、变量、`if`/`range`/`with`、管道、括号、内建比较/打印函数和上游 `templateFuncMap` 的辅助函数），`TemplateOptions` 用 `funcs: HashMap<String, TemplateFunc>` 传自定义函数、用 `data` 传 `.Data`；366 个零参 Faker 模板入口由脚本生成，带参数入口覆盖 `Dice`/`Weighted`/`Password`/`Paragraph`/`Regex` 等常用方法。`markdown()` 和 `emailText()` 分别用同一套求值器渲染上游 `templateMarkdown` 和 `templateEmail`，`EmailOptions` 与上游一样是空类。
- 词表不是手抄的：`scripts/parse_gofakeit_data.py` 解析上游 `data/*.go`，`scripts/gen_cj_upstream.py` 生成 233 个数组、21563 条字符串，其中 156 个简单 `getRandValue` 方法直接由脚本生成，测试也一起生成。
- 对齐了上游的 `Generate` 模板引擎，支持 92 个 `{token}`，包括 `{number:1,10}` 这种带参数的形式，以及 `#`、`?` 的替换规则。
- 151 个 `@TestCase` 全过；`cjcov` 行覆盖率 100%（全部文件 10739/10739，逻辑代码 6550/6550，1.2.0 上是 10715/10715）；`cjlint` 没有 mandatory 问题，408 条（1.0.0）/ 397 条（1.0.5）/ 374 条（1.2.0）建议项都在豁免表里按工具链登记了精确数量。
- 在三套工具链上跑过完整门禁：Windows x86_64 的 Cangjie 1.0.0，WSL Ubuntu 22.04 里的 Cangjie 1.0.5 LTS 和 1.2.0 STS；GitHub Actions 的 LTS/STS 双矩阵首次运行也通过了。
- MIT 许可，上游 gofakeit 的版权与许可声明保留在 [LICENSE](LICENSE)、[NOTICE](NOTICE) 和 [README.OpenSource.md](README.OpenSource.md) 中。

### 项目计划

- [x] **Phase 1（MVP）**：`Faker` 核心随机源和数值/字符串原语，人物、地址、互联网、日期时间、Lorem、颜色、电话、金融、商业这些基础域。
- [x] **Phase 2（数据词表）**：从上游 `data/*.go` 解析并生成 `src/upstream_data.cj`、`src/upstream_pick.cj`，配套测试由脚本生成。
- [x] **Phase 3（核心逻辑）**：模板引擎，错误、Emoji、文本、支付、金融、产品相关函数，12 个 `*Info` 数据类，以及泛型洗牌、随机 map 键、分类索引、队伍均分、ISBN 校验位、`PastDate`/`FutureDate`、`Svg` 和几个加密货币地址字符串。
- [x] **Phase 4a（lookup）**：`lookup` 注册表、`Info`/`Param`/`MapParams`/`Field`、参数读取器，以及脚本生成的 357 条内置函数元数据和 34 个复杂生成回调（Phase 4c/4d/4e 补上 Regex/Map/Template/Markdown/EmailText 后是 362 条和 39 个）。
- [x] **Phase 4b（数据格式生成器）**：`CSV`、`JSON`、`XML`、`SQL`、`FixedWidth` 五个生成器及选项类，共用内部的 JSON 树解析/序列化和字段解析。
- [x] **Phase 4c（Regex / Map）**：`regex(pattern)` 的 RE2 语法解析与生成、`map()`、对应的 lookup 条目，以及 `generate` 对 `{regex:...}`/嵌套花括号/动态 lookup 的支持。
- [x] **Phase 4d（Template / Markdown）**：Go `text/template` 子集解析器/求值器、`TemplateOptions`/`MarkdownOptions`、366 个零参和带参数 Faker 模板入口、`markdown()` 以及 `template`/`markdown` 两条 lookup 回调。
- [x] **Phase 4e（EmailText）**：内嵌上游 `templateEmail` 的 `emailText()`、`EmailOptions`、模板入口 `{{EmailText}}` 和 `email_text` lookup 回调。
- [ ] **Phase 4f（剩余 5 个函数）**：`Struct`/`Slice` 反射填充，以及 `Image`/`ImageJpeg`/`ImagePng` 图像编码。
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
│   ├── gen_lookup_builtin.py  # 从上游 AddFuncLookup 生成 lookup 元数据
│   ├── gen_template_funcs.py  # 生成零参 Faker 的 Go 模板分派与覆盖测试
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
    ├── format_options.cj      # CSVOptions / JSONOptions / XMLOptions / SQLOptions / FixedWidthOptions
    ├── lookup.cj              # lookup 注册表与 Info/Param/MapParams/Field
    ├── lookup_builtin.cj      # 脚本生成的 362 条内置 lookup 元数据
    ├── lookup_getters.cj      # Info 的 Get* 参数读取器
    ├── lookup_generators.cj   # 复杂内置 lookup 的 Generate 回调
    ├── json_value.cj          # 内部 JSON 解析/序列化与任意值到 JSON 的转换
    ├── format_common.cj       # 格式生成器共用的字段 JSON 解析与 lookup 调用
    ├── csv.cj / json.cj / xml.cj / sql.cj / fixed_width.cj   # 五个数据格式生成器
    ├── regex.cj               # RE2 语法解析与正则生成
    ├── map.cj                 # 随机 Map 生成
    ├── template_options.cj    # TemplateOptions / MarkdownOptions / TemplateFunc
    ├── template_parser.cj     # Go text/template 子集扫描与语法解析
    ├── template_engine.cj     # 模板作用域、求值与 Faker.template
    ├── template_helpers.cj    # 模板值格式化、类型转换与参数检查
    ├── template_funcs.cj      # ToUpper/ToLower/ToInt/ToFloat/ToString/ToDate/Slice*/IntRange
    ├── template_builtins.cj   # Go 模板内建函数与函数分派
    ├── template_faker_params.cj  # 带参数 Faker 方法的模板入口
    ├── template_faker_funcs.cj   # 脚本生成的 366 个零参 Faker 模板入口
    ├── markdown.cj            # 内嵌上游 templateMarkdown 与 Faker.markdown
    ├── email_text.cj          # 内嵌上游 templateEmail 与 Faker.emailText
    └── *_test.cj              # 测试文件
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
| 正则 / Map | `regex(pattern)`（非法模式返回 `"Could not parse regex string"`）、`map()`（返回 `HashMap<String, Any>`） |
| 文档模板 | `template(text, options:)`（Go `text/template` 子集，选项 `TemplateOptions(funcs:, data:)` 和 `TemplateFunc`）、`markdown(options:)`（`MarkdownOptions`）、`emailText(options:)`（`EmailOptions`） |
| 数据格式 | `csv(options:)`、`json(options:)`、`xml(options:)`、`sql(SQLOptions)`、`fixedWidth(options:)`；选项类是 `CSVOptions`、`JSONOptions`、`XMLOptions`、`SQLOptions`、`FixedWidthOptions` |
| 集合 / 工具 | `shuffleAnySlice<T>(values)`、`randomMapKey(map)`、`categories()`、`teams(people, teamNames)`、`productISBN(options:)`、`svg(options:)` |
| 函数查找 | 顶层函数 `newMapParams()`、`addFuncLookup(name, info)`、`getFuncLookup(name)`、`removeFuncLookup(name)`、`getRandomSimpleFunc(f)`；类型 `Info`、`Param`、`MapParams`、`Field`，`Info` 上有 `getField`/`getString`/`getStringArray`/`getBool`/`getInt`/`getUint`/`getFloat64`/`getFloat32`/`getIntArray`/`getUintArray`/`getFloat32Array` |
| 结构体 | `addressInfo()`、`person()`、`book()`、`car()`、`movie()`、`creditCard()`、`product()` 等，类型是 `AddressInfo`、`PersonInfo` 等 12 个类 |

和上游有几处不得不做的调整，都记在对齐矩阵里：

- 上游 `Address` / `Job` 返回结构体，这边对应 `addressInfo()` / `jobInfo()`；另外保留了返回字符串的 `address()` / `job()`。
- `CreditCardInfo.Type`、`CarInfo.Type`、`SVGOptions.Type`、`JSONOptions.Type`、`XMLOptions.Type` 里的 `type` 是仓颉关键字，分别改成了 `cardType`、`carType`、`svgType`、`jsonType`、`xmlType`。
- `Weighted` 上游返回 `(any, error)`，这里 `weighted<T>()` 遇到非法输入直接抛 `IllegalArgumentException`；`Generate` 这里返回 `String`。
- `CSV`/`JSON`/`XML`/`SQL`/`FixedWidth` 上游返回 `([]byte|string, error)`，这里统一返回 `String`，参数不合法时抛 `IllegalArgumentException`；`FixedWidth` 方法名按小驼峰叫 `fixedWidth`，五个生成器都接受 `*Options` 对象，除 `SQL` 外传 `None` 时随机组合列和行数。
- `Regex` 用自写的 RE2/Perl 子集解析器实现，非法模式与上游一样返回 `"Could not parse regex string"`；`\p{...}` Unicode 类用一组保证能匹配的示例字符集生成（常见类别和文字都能覆盖，不追求枚举全部 Unicode 区段）。`Map` 上游返回 `map[string]any`，这里返回 `HashMap<String, Any>`，值类型是 `String`、`Int64`、`Float32`、`Array<String>` 或单键嵌套 `HashMap<String, Any>`。
- `Template` 用自写的 Go `text/template` 子集求值器实现，`TemplateOptions.funcs` 的类型是 `HashMap<String, (Array<Any>) -> Any>`（`TemplateFunc`），`data` 是 `Any`；`define`/`template`/`block`、`slice` 和 `html`/`js`/`urlquery` 暂不支持，`ToUpper`/`ToLower` 只处理 ASCII 字母，`ToDate` 返回 `YYYY-MM-DD` 字符串（非法输入返回本地当天日期）而不是 Go `time.Time`。`MarkdownOptions`、`EmailOptions` 和上游一样是空类；`markdown()`、`emailText()` 内嵌上游模板原文，输出结构一致。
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

### 生成 JSON / CSV / XML / SQL / FixedWidth

几个格式生成器都按 `Field` 列表逐行生成：`function` 填已注册的函数名（比如 `"firstname"`、`"email"`、`"number"`）或 `"autoincrement"`，需要传参时用 `newMapParams()` 塞参数；不带参数时也可以直接传 `None` 让库随机挑列。

```cangjie
import gofakeit4cj.*

main() {
    let f = Faker(42u64)
    let ageParams = newMapParams()
    ageParams.add("min", "18")
    ageParams.add("max", "65")
    let fields = [
        Field(name: "id", function: "autoincrement"),
        Field(name: "name", function: "firstname"),
        Field(name: "age", function: "number", params: ageParams)
    ]
    println(f.json(options: JSONOptions(jsonType: "array", rowCount: 2, indent: true, fields: fields)))
    println(f.csv(options: CSVOptions(delimiter: ";", rowCount: 2, fields: fields)))
    println(f.xml(options: XMLOptions(xmlType: "array", rowCount: 2, fields: fields)))
    println(f.sql(SQLOptions(table: "people", count: 1, fields: fields)))
    println(f.fixedWidth(options: FixedWidthOptions(rowCount: 2, fields: fields)))
}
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
python scripts/gen_lookup_builtin.py <gofakeit-clone>  # 重新生成内置 lookup 元数据
```

验证环境时可以直接用 `bash scripts/install_sdk.sh lts` 或 `bash scripts/install_sdk.sh sts` 下载 SDK（sha256 固定），或者参考 `docs/quality-gate.md` 里写的激活方式。

## 质量与验证

| 项目 | 现状 |
|---|---|
| 上游函数对齐 | 377 / 382（98.7%），还剩 5 个，见 [docs/upstream-parity.md](docs/upstream-parity.md) |
| 公开方法 / 签名 / 类型 | 422 / 451 / 27 |
| 测试 | 151 个 `@TestCase` 全过（24 个测试类，13 个测试文件） |
| 行覆盖率 | 逻辑代码 6550/6550 = 100.0%；全部文件 10739/10739 = 100.0%（1.2.0 是 10715/10715） |
| 分支覆盖率 | `cjcov` 的实验性指标：Windows 1.0.0 上 LOGIC 71.4%、ALL 66.2%；Linux 上是 80.4% / 75.2–75.3% |
| cjlint | mandatory 0；建议项 408 条（1.0.0）/ 397 条（1.0.5）/ 374 条（1.2.0）（其中 `G_VAR_02` 分别是 169/158/135），按工具链精确对账 |
| 三工具链门禁 | Windows 1.0.0、Linux 1.0.5 LTS、Linux 1.2.0 STS 全部 PASS |
| GitHub Actions | 双矩阵首次运行通过（run 52187487215） |

分支覆盖率是实验性数字，不同平台统计口径不一样，所以门禁只看行覆盖率（阈值 90%），不拿分支数卡人。覆盖率细节和各文件数字在 [docs/coverage-report.md](docs/coverage-report.md)，门禁怎么跑的写在 [docs/quality-gate.md](docs/quality-gate.md)。

还差 5 个函数没搬：`Struct`/`Slice`，还有 `Image`/`ImageJpeg`/`ImagePng`。lookup 注册表、数据格式生成器、Regex/Map、Template/Markdown 和 EmailText 都已经就位，剩下这些要么依赖反射，要么要先接图像编码；在补齐之前，这个库不能算“全量移植”。

## 约束与限制

- 当前只对齐了 377 / 382 个上游函数；要用到上面那 5 个函数的场景暂时还不行。
- lookup 注册表里还有 7 条上游条目没有回调（`date`、`daterange`、`time`、`timerange`、`imagejpeg`、`imagepng`、`creditcardnumber`），`getFuncLookup` 查不到它们；具体原因见 [docs/design.md](docs/design.md) 第 8 节。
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

`gofakeit4cj` is a Cangjie port of the Go fake-data library [gofakeit](https://github.com/brianvoe/gofakeit), currently at v0.1.0 with Phase 4 work on main. It aligns with 377 of the 382 upstream package-level functions (98.7%); the per-function matrix lives in `docs/upstream-parity.md`. Everything is exposed as methods on a `Faker` class with its own seedable `std.random.Random` (422 public methods, 451 signatures, 27 public types), including the lookup registry (`Info`, `Param`, `MapParams`, `Field`, 362 generated built-in metadata entries and `Info` parameter getters), the `CSV`/`JSON`/`XML`/`SQL`/`FixedWidth` generators with their option classes, the RE2-subset `regex(pattern)` generator, `map()`, the Go `text/template`-subset `template()`, `markdown()` and `emailText()` document generators (`TemplateOptions`/`MarkdownOptions`/`EmailOptions`/`TemplateFunc`), and 12 `*Info` data classes. The library has no third-party dependencies and ships with 151 passing `@TestCase` tests, 100% line coverage (10739/10739 total, 6550/6550 logic lines on Cangjie 1.0.x; 10715/10715 on 1.2.0), and a quality gate (`bash scripts/quality_gate.sh`) that checks build, tests, coverage ≥ 90% and cjlint with reconciled suggestion exemptions. It has been verified on Cangjie 1.0.0 (Windows x86_64), 1.0.5 LTS and 1.2.0 STS (Linux x86_64 via WSL Ubuntu 22.04), and the GitHub Actions matrix has passed. Repositories: GitCode/AtomGit `Libres/gofakeit4cj`, GitHub `Libres-coder/gofakeit4cj`. Licensed under MIT with upstream attribution in `NOTICE` and `README.OpenSource.md`.

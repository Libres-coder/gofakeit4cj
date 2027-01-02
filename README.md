# gofakeit4cj

仓颉（Cangjie）随机测试数据生成库，移植自 Go 项目 [gofakeit](https://github.com/brianvoe/gofakeit)。

[![CI](https://github.com/Libres-coder/gofakeit4cj/actions/workflows/ci.yml/badge.svg)](https://github.com/Libres-coder/gofakeit4cj/actions/workflows/ci.yml)
[![release](https://img.shields.io/badge/release-v0.2.0-blue)](CHANGELOG.md)
[![cjc](https://img.shields.io/badge/cjc-1.0.0%2B-blue)](cjpm.toml)
[![cjcov](https://img.shields.io/badge/cjcov-line%20100%25-brightgreen)](docs/coverage-report.md)
[![license](https://img.shields.io/badge/license-MIT-green)](LICENSE)

仓库地址：[GitCode](https://gitcode.com/Libres/gofakeit4cj) ｜ [GitHub](https://github.com/Libres-coder/gofakeit4cj)

当前版本 v0.2.0 已实现上游 382 个包级函数（382/382）。逐函数的对应关系、命名和类型差异记录在 [docs/upstream-parity.md](docs/upstream-parity.md)。

## 简介

gofakeit4cj 用于生成单元测试、演示数据和数据库种子数据所需的随机内容，包括人物、地址、互联网、日期时间、文本、颜色、电话、金融、商业等常用类别，也提供数据格式生成器、正则生成、模板渲染、图像生成和结构填充等能力。

- 所有能力通过 `Faker` 类提供，每个实例持有独立的 `std.random.Random`。
- 仅依赖仓颉标准库，无第三方运行时依赖。
- `Faker(seed)` 在相同调用序列下生成相同结果，便于编写可复现的测试；`Faker()` 使用系统随机源。
- 数据表、模板入口和 lookup 元数据由 `scripts/` 中的脚本从上游快照生成。

## 功能概览

- **上游函数对齐**：382 / 382 个上游包级函数已实现，逐项说明见 [docs/upstream-parity.md](docs/upstream-parity.md)。
- **公开 API**：455 个公开函数/方法、499 个公开签名、34 个公开类型，完整索引见 [docs/api.md](docs/api.md)。
- **lookup 注册表**：支持内置函数元数据的注册、查询和随机选择；上游 369 条内置条目已全部注册，其中 46 条带参数校验或生成回调（43 个回调函数加 3 个内联 lambda），含 `date`、`daterange`、`time`、`timerange` 和 `creditcardnumber`。
- **数据格式生成器**：`csv`、`json`、`xml`、`sql`、`fixedWidth`，支持 `Field` 字段列表、`autoincrement`、嵌套 JSON 字段、随机选项、缩进、分隔符和表头配置。
- **正则与 Map**：`regex(pattern)` 按 RE2/Perl 子集语法生成匹配字符串，非法模式返回 `"Could not parse regex string"`；`map()` 生成 `HashMap<String, Any>`。
- **文档模板**：`template(text, options:)` 实现 Go `text/template` 子集，支持 `define`/`template`/`block` 具名模板、`range` 内的 `break`/`continue`、`slice` 及 `html`/`js`/`urlquery` 转义和 Unicode 大小写转换；`printf` 按 Go `fmt` 语义支持标志、宽度、精度（含 `*`）、常用动词、转义与 `%!` 错误标记；`markdown()` 和 `emailText()` 分别渲染上游 `templateMarkdown`、`templateEmail`；另有 366 个零参 Faker 模板入口及常用带参数入口。
- **图像生成**：`image()` 返回 `RGBAImage`；`imageJpeg()` 和 `imagePng()` 返回 `Array<Byte>`。JPEG 编码器移植自 Go 标准库 `image/jpeg`，PNG 编码器输出 8 位真彩色 PNG。
- **结构填充**：通过 `@FakeFill` 派生宏和 `@FakeField`、`@FakeSize`、`@FakeFormat` 注解实现 `structFill()`，支持 `std.time.DateTime` 字段的时间解析，并提供 `sliceFill()` 和 `recursiveDepth`。
- **词表数据**：从上游 `data/*.go` 生成 233 个数组、21563 条字符串，以及 156 个直接生成的简单 `getRandValue` 方法。
- **Generate 模板引擎**：`generate()` 通过 lookup 注册表解析 `{token}`，覆盖上游模板数据里的 92 个 token 及 `{number:1,10}` 等带参数形式，支持 `[a,b]` 列表参数，保留上游的 `#`、`?` 替换规则。

## 环境要求

- 仓颉工具链 1.0.0 及以上，需要 `cjc`、`cjpm`。
- 开发和运行质量门禁还需要 `cjcov`、`cjlint` 和 Python 3。
- 已验证环境：Windows x86_64 + Cangjie 1.0.0；Linux x86_64（WSL Ubuntu 22.04）+ Cangjie 1.0.5 LTS、1.2.0 STS。1.1.x 未单独测试。

## 安装

暂未发布到仓颉中心仓，当前通过路径依赖引用：

```toml
[dependencies]
  gofakeit4cj = { path = "/path/to/gofakeit4cj" }
```

## 快速开始

```cangjie
import gofakeit4cj.*

main() {
    let f = Faker(42u64)          // 固定种子，结果可复现；Faker() 使用系统随机源

    println(f.name())
    println(f.email())
    println(f.address())
    println(f.phoneFormatted())
    println(f.dateTime())
    println(f.sentence(wordCount: 8))
    println(f.hexColor())
    println(f.creditCardNumber())
    println(f.uuid())
    println(f.generate("Hi {firstname} {lastname}, welcome to {company}!"))
}
```

仓库内提供了一个可运行示例 [`examples/demo`](examples/demo/src/main.cj)：

```bash
cd examples/demo
cjpm run
```

`Faker(42u64)` 的示例输出：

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
quote       : Programs must be written for people to read, and only incidentally for machines to execute. - Harold Abelson
creditCard  : Hiper 6011399777024738 cvv 322
password    : -v*c&W@$$PwU0ngz
userAgent   : Mozilla/5.0 (Macintosh; Intel Mac OS X 14_5) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.5 Safari/605.1.15
```

`state()` 与 `stateAbbrev()`、`country()` 与 `countryCode()` 分别独立抽取，分开调用时可能不一致；这一行为与上游相同。

## 使用示例

### 数据格式生成器

五个格式生成器都基于 `Field` 列表生成数据。`function` 可以是已注册的函数名（如 `"firstname"`、`"email"`、`"number"`）或 `"autoincrement"`；需要参数时通过 `newMapParams()` 传入。除 `SQL` 外，传入 `None` 时由库随机选择列和行数。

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

### 图像生成

```cangjie
import gofakeit4cj.*

main() {
    let f = Faker(42u64)

    let img = f.image(32, 24)
    let (r, g, b, a) = img.rgbaAt(0, 0)
    println("${img.width}x${img.height} ${r},${g},${b},${a}")

    let jpeg = f.imageJpeg(64, 64)   // Array<Byte>
    let png = f.imagePng(64, 64)     // Array<Byte>
    println("${jpeg.size} ${png.size}")
}
```

`RGBAImage` 提供 `width`、`height`、`stride`、`pixels` 字段，以及 `rgbaAt(x, y)`、`setRGBA(x, y, r, g, b, a)` 方法；`toString()` 输出格式与 Go `fmt.Sprint(*image.RGBA)` 一致。`imageJpeg` 使用质量 75、4:2:0 基线和整数 DCT，固定像素下与 Go `jpeg.Encode(..., nil)` 逐字节一致；`imagePng` 输出 8 位真彩色 PNG，解码后的像素与 `RGBAImage` 一致。

`imagejpeg`、`imagepng` 两条 lookup 会校验宽高在 10–999 范围内；模板入口 `{{Image}}`、`{{ImageJpeg}}`、`{{ImagePng}}` 也可用。

### 结构填充

仓颉没有 Go 的字段反射和结构标签，结构填充通过编译期派生宏 `@FakeFill` 实现。标注类后，`structFill()` 会填充其 `public var` 字段。

```cangjie
import gofakeit4cj.*
import gofakeit4cj.macros.*
import std.time.DateTime

@FakeFill
public class Profile {
    @FakeField["{firstname}"] public var name: String = ""
    @FakeField["{number:1,10}"] public var level: Int64 = 0
    @FakeSize["3"] public var tags: Array<String> = []
    @FakeField["{number:2000,2025}-01-15"] @FakeFormat["yyyy-MM-dd"] public var joined: DateTime = DateTime.now()
    public init() {}
}

main() {
    let f = Faker(42u64)
    let profile = f.structFill(Profile())
    println("${profile.name} ${profile.level} ${profile.tags.size} ${profile.joined}")

    let nums = f.sliceFill(Array<Int64>())
    println(nums.size)
}
```

支持的字段类型包括 `String`、各宽度整数/无符号整数/浮点数、`Bool`、`DateTime`、`Array`、`ArrayList`、`HashMap`（含嵌套）、嵌套类、`Option` 类型、自定义 `Fakeable` 以及 lookup 标签字段。注解规则：

- `@FakeField["{firstname}"]`：按 Generate 模板或 lookup 名称生成字段值。
- `@FakeField["skip"]` 或 `@FakeField["-"]`：跳过该字段。
- `@FakeSize["3"]` 或 `@FakeSize["2,6"]`：指定数组、列表或 map 的长度或范围。
- `@FakeFormat["2006-01-02"]` 或 `@FakeFormat["yyyy-MM-dd"]`：设置 `DateTime` 字段解析文本时使用的 Go layout 或 Java 时间模式，对应上游的 `format` 标签；未设置时 `{date}` 按 RFC3339 解析，其他标签按 Go `time.Time.String()` 布局解析。`@FakeField` 与 `@FakeFormat` 会传给数组、列表和可空 `?DateTime` 字段；map 的 `DateTime` 值元素默认无标签生成，整个 map 带 `@FakeField` 时按 lookup 填充。

递归填充深度由 `Faker.recursiveDepth` 控制，默认值为 10。`sliceFill(values)` 提供 13 种内置元素类型的数组重载（包含 `DateTime`）；类或自定义元素可使用 `sliceFill(values, factory)`。

### 模板、正则与 Map

```cangjie
import gofakeit4cj.*

main() {
    let f = Faker(42u64)

    println(f.template("{{FirstName}} {{LastName}}"))
    println(f.regex("[a-z]{5}"))
    let m = f.map()
    println(m.size)
    println(f.markdown())
    println(f.emailText())
}
```

模板引擎支持动作、空白裁剪、变量、`if`/`range`/`with`、`define`/`template`/`block`、管道、括号、`slice`、`html`/`js`/`urlquery` 转义、Unicode 大小写、内建比较/打印函数和上游 `templateFuncMap` 辅助函数；`TemplateOptions` 可通过 `funcs: HashMap<String, TemplateFunc>` 注册自定义函数，通过 `data` 传入 `.Data`。

## 与上游 gofakeit 的对应关系

公开接口以 `Faker` 方法为主，`import gofakeit4cj.*` 后直接使用。逐函数映射和命名差异见 [docs/upstream-parity.md](docs/upstream-parity.md)，完整签名见 [docs/api.md](docs/api.md)。

| 类别 | 常用方法与类型 |
|---|---|
| 核心 | `Faker()`、`Faker(seed)`、`bool()`、`number(min, max)`、`float64Range(min, max)`、`int64Below(max)` |
| 字符串 | `letter()`、`randomString(length)`、`lexify`、`numerify`、`bothify`、`shuffleString`、`uuid()` |
| 人物 / 地址 / 互联网 | `name()`、`job()`、`address()`、`email()`、`url()`、`ipv4Address()`、`userAgent()`、`password(length:)` |
| 日期时间 | `date()`、`dateRange(start, end)`、`dateTime()`、`unixTime()`、`timeZoneOffset()`、`pastDate()`、`futureDate()` |
| 文本 / 颜色 / 电话 | `sentence(wordCount:)`、`paragraph(...)`、`quoteText()`、`hexColor()`、`rgbColorString()`、`phoneFormatted()`、`e164Phone()` |
| 金融 / 商业 | `creditCardNumber()`、`creditCardNumber(options: CreditCardOptions)`、`creditCardCvv()`、`currencyShort()`、`company()`、`productName()`、`productPrice()` |
| 模板与生成器 | `generate(template)`、`emoji()`、`errorObject()`、`hackerPhrase()`、`productDescription()`、`weighted<T>(options, weights)` |
| 正则 / Map | `regex(pattern)`、`map()` |
| 文档模板 | `template(text, options:)`、`markdown(options:)`、`emailText(options:)` |
| 图像 | `image(width, height)`、`imageJpeg(width, height)`、`imagePng(width, height)` |
| 结构填充 | `structFill(target)`、`sliceFill(values)`、`sliceFill(values, factory)`、`recursiveDepth` |
| 数据格式 | `csv(options:)`、`json(options:)`、`xml(options:)`、`sql(SQLOptions)`、`fixedWidth(options:)` |
| 集合 / 工具 | `shuffleAnySlice<T>(values)`、`randomMapKey(map)`、`categories()`、`teams(people, teamNames)`、`productISBN(options:)`、`svg(options:)` |
| 函数查找 | `newMapParams()`、`addFuncLookup(name, info)`、`getFuncLookup(name)`、`removeFuncLookup(name)`、`getRandomSimpleFunc(f)`，以及 `Info`、`Param`、`MapParams`、`Field` |
| 结构体 | `addressInfo()`、`person()`、`book()`、`car()`、`movie()`、`creditCard()`、`product()` 等，返回 `AddressInfo`、`PersonInfo` 等 12 个 `*Info` 类 |

### 接口差异

以下接口因仓颉语言特性或标准库差异，在命名、类型或错误处理上与上游不同：

- 上游 `Address`、`Job` 返回结构体，这里对应 `addressInfo()`、`jobInfo()`，同时保留返回字符串的 `address()`、`job()`。
- `CreditCardInfo.Type`、`CarInfo.Type`、`SVGOptions.Type`、`JSONOptions.Type`、`XMLOptions.Type` 中的 `type` 是仓颉关键字，分别改为 `cardType`、`carType`、`svgType`、`jsonType`、`xmlType`。
- `Weighted` 上游返回 `(any, error)`，这里 `weighted<T>()` 在输入非法时抛出 `IllegalArgumentException`；`Generate` 返回 `String`。
- `CSV`、`JSON`、`XML`、`SQL`、`FixedWidth` 上游返回 `([]byte|string, error)`，这里统一返回 `String`，参数非法时抛出 `IllegalArgumentException`。`FixedWidth` 按小驼峰命名为 `fixedWidth`；五个生成器都接受对应的 `*Options` 对象，除 `SQL` 外传入 `None` 时随机选择列和行数。SQL 字段的 lookup 回调返回 `Option<Any>.None` 时写为 `NULL`，`Some(v)` 解包后按 `v` 格式化（对应上游 lookup 返回 nil 的行为）。
- `Regex` 使用自写的 RE2/Perl 子集解析器；非法模式返回 `"Could not parse regex string"`。`\p{...}` Unicode 类从保证匹配的示例字符集生成，覆盖常见类别和文字，不枚举全部 Unicode 区段。
- `Map` 上游返回 `map[string]any`，这里返回 `HashMap<String, Any>`，值类型为 `String`、`Int64`、`Float32`、`Array<String>` 或单键嵌套 `HashMap<String, Any>`。
- `Template` 使用自写的 Go `text/template` 子集求值器。`TemplateOptions.funcs` 的类型为 `HashMap<String, (Array<Any>) -> Any>`（`TemplateFunc`），`data` 为 `Any`；支持 `define`/`template`/`block` 具名模板（调用模板使用独立 `$`/变量作用域）、`slice` 内建函数、`html`/`js`/`urlquery` 转义以及基于 Unicode 简单映射的 `ToUpper`/`ToLower`。模板递归调用上限为 1000（Go 为 100000）；`ToDate` 返回 `YYYY-MM-DD` 字符串（非法输入返回本地当天日期），而非 Go `time.Time`；`slice` 对字符串按字节切分，若切在 UTF-8 字符中间会抛 `IllegalArgumentException`（Go 允许产生非法字节串）；`js` 的非打印 Unicode 判断使用常见控制/格式/私有区范围近似 Go 的 `unicode.IsPrint`。`MarkdownOptions`、`EmailOptions` 与上游一致为空类；`markdown()`、`emailText()` 内嵌上游模板原文。
- `Date`、`DateRange` 上游返回 Go `time.Time`；本库的 `date()` 和 `dateRange(start, end)` 使用 `YYYY-MM-DD` 字符串。`date` 和 `daterange` 两条 lookup 按上游参数格式输出字符串，支持 Go time layout 和 Java 时间模式（如 `yyyy-MM-dd`、`hh:mm a`、`ZZ`）。
- `PastDate`、`FutureDate` 上游返回 Go `time.Time`，这里返回 `std.time.DateTime`，时间范围为当前本地时间往前或往后 1–12 小时。
- `CreditCardNumber` 上游接受 `*CreditCardOptions`；本库提供 `creditCardNumber(options: CreditCardOptions)` 实现 `Types`/`Bins`/`Gaps`（字段名 `types`/`bins`/`gaps`），无参 `creditCardNumber()` 委托给默认选项（等价于上游传 `nil`）。`types` 同时接受卡组织键（如 `american-express`）和 `creditCardType()` 返回的显示名（如 `American Express`）。`creditCardType()` 返回 11 种卡组织的显示名，`creditCard()` 按所选卡组织生成对应长度卡号和安全码，`creditCardExp()` 使用当前年份 +1 到 +10 年。
- `Image` 返回 `RGBAImage`，而非 Go `*image.RGBA`；`imageJpeg`、`imagePng` 返回 `Array<Byte>`。JPEG 在固定像素下与 Go 输出逐字节一致；PNG 解码像素一致，压缩字节流与 Go 不同。负尺寸、超大尺寸、65536 像素边长上限和零尺寸回退行为与上游一致。
- `Struct`、`Slice` 使用 `@FakeFill` 派生宏和 `@FakeField`、`@FakeSize`、`@FakeFormat` 注解代替 Go 结构标签：目标必须为类且字段为 `public var`，嵌套类需要公开无参构造函数，不支持泛型类、`encoding/json.RawMessage`、`json.Number`。`DateTime` 字段按上游 `rTime` 语义处理：无标签生成 1970–2037 的随机 UTC 时间，`{date}` 按 RFC3339 解析，带 `@FakeFormat` 时按 Java 时间模式或 Go layout 解析，否则按 Go `time.Time.String()` 布局解析，并兼容单/双位数字段和多余尾部文本。解析结果保留时区偏移，但不保留 Go `time.Time` 的 Location 名称（使用固定偏移时区）；`?DateTime` 对应上游 `*time.Time`。`structFill` 返回填充后的对象，`sliceFill` 返回新数组，出错时抛出 `IllegalArgumentException`。
- `ShuffleAnySlice(v any)` 在上游基于反射；这里提供泛型 `shuffleAnySlice<T>(values: Array<T>)`，原地打乱并返回同一数组。

## 项目结构

```text
gofakeit4cj/
├── cjpm.toml                  # 模块配置（static 库，Cangjie 1.0.0+）
├── README.md / CHANGELOG.md / LICENSE / NOTICE / README.OpenSource.md
├── docs/
│   ├── design.md              # 架构、随机层、数据管线、模板引擎等设计说明
│   ├── quality-gate.md        # 质量门禁与 cjlint 豁免登记说明
│   ├── coverage-report.md     # 覆盖率数据和测试分布
│   ├── api.md                 # 公开 API 索引（脚本生成）
│   └── upstream-parity.md     # 上游逐函数对齐矩阵（脚本生成）
├── examples/demo/             # 可运行示例
├── scripts/                   # 质量门禁、数据/元数据生成和文档生成脚本
└── src/
    ├── faker.cj               # Faker 核心类、随机源与数值原语
    ├── upstream_data.cj       # 上游词表（233 个数组，脚本生成）
    ├── upstream_pick.cj       # 上游 pick 方法（156 个，脚本生成）
    ├── lookup*.cj             # lookup 注册表、读取器、生成回调、日期 layout 与内置元数据
    ├── credit_card_options.cj / credit_card_data.cj  # CreditCardOptions、卡组织数据与 Luhn 校验
    ├── csv.cj / json.cj / xml.cj / sql.cj / fixed_width.cj
    ├── regex.cj / map.cj      # 正则生成与 Map 生成
    ├── template_*.cj          # Go text/template 子集实现与 Faker 模板入口
    ├── markdown.cj / email_text.cj
    ├── rgba_image.cj          # RGBAImage 与 Faker.image / imageJpeg / imagePng
    ├── jpeg_encoder.cj        # JPEG 编码器（质量 75、4:2:0、整数 DCT）
    ├── png_encoder.cj         # 8 位真彩色 PNG 编码器
    ├── struct_fake.cj         # 结构填充运行时与注解类型
    ├── macros/struct_fake.cj  # @FakeFill 派生宏（gofakeit4cj.macros）
    └── test/                  # 测试包 gofakeit4cj.test
        ├── *_test.cj          # 测试文件（16 个）
        └── shared_test.cj     # 共享测试辅助与 fixture
```

更完整的模块说明见 [docs/design.md](docs/design.md)。

## 测试与质量

| 项目 | 结果 |
|---|---|
| 上游函数对齐 | 382 / 382（100%），见 [docs/upstream-parity.md](docs/upstream-parity.md) |
| 公开 API | 455 个公开函数/方法，499 个公开签名，34 个公开类型 |
| 测试 | 181 个 `@TestCase` 全部通过（27 个测试类，17 个测试文件：16 个用例文件加 `shared_test.cj`；统一位于 `src/test/`，包名 `gofakeit4cj.test`） |
| 行覆盖率 | 逻辑代码 9170/9170 = 100.0%；全部文件 14711/14711 = 100.0%（Cangjie 1.0.5 为 14663/14663、9159/9159；1.2.0 为 15261/15261、9159/9159）；编译期宏包 `src/macros` 按门禁口径排除在运行时覆盖率统计之外 |
| 分支覆盖率 | `cjcov` 实验性指标：Windows 1.0.0 上逻辑代码 71.1%、全部文件 65.7%；Linux 1.0.5/1.2.0 上 78.1% / 73.5% |
| cjlint | mandatory 0；建议项 566 条（1.0.0）/ 555 条（1.0.5）/ 560 条（1.2.0），其中 `G_VAR_02` 分别为 242 / 231 / 219 条，均在豁免表中按工具链登记（1.2.0 对 `src/test` 测试包路径额外报 17 条 `G_NAM_01`，已按工具链登记） |
| 质量门禁 | `scripts/quality_gate.sh` 在 Windows Cangjie 1.0.0、Linux Cangjie 1.0.5 LTS 和 1.2.0 STS 上全部通过 |

分支覆盖率是 `cjcov` 的实验性指标，不同平台统计结果不同，因此质量门禁仅对行覆盖率设置 90% 阈值。各文件覆盖率和测试分布见 [docs/coverage-report.md](docs/coverage-report.md)，门禁流程与豁免说明见 [docs/quality-gate.md](docs/quality-gate.md)。

GitHub Actions 在 `ubuntu-latest` 上对 Cangjie 1.0.5 LTS 和 1.2.0 STS 两个版本运行同一套质量门禁，并额外校验 `docs/api.md` 生成结果与 README 中的 `examples/demo` 固定种子输出，工作流定义见 [.github/workflows/ci.yml](.github/workflows/ci.yml)。

### 开发命令

```bash
# 先激活仓颉 SDK，使 cjc / cjpm / cjcov / cjlint 位于 PATH 中
cjpm build
cjpm test
bash scripts/quality_gate.sh     # 构建 + 测试 + 覆盖率 + cjlint 对账
python scripts/gen_parity.py <gofakeit-clone>            # 重新生成对齐矩阵
python scripts/gen_api_doc.py                            # 重新生成 API 索引
python scripts/check_demo.py                             # 校验 examples/demo 输出与 README 一致
python scripts/gen_lookup_builtin.py <gofakeit-clone>    # 重新生成内置 lookup 元数据
```

`bash scripts/install_sdk.sh lts` 或 `bash scripts/install_sdk.sh sts` 可下载并校验 CI 使用的 Cangjie SDK（sha256 固定）。

## 已知限制

- `Struct`、`Slice` 依赖 `@FakeFill` 编译期宏，只支持类和 `public var` 字段；嵌套类需要公开无参构造函数，不支持泛型类、`encoding/json.RawMessage`、`json.Number`；`DateTime` 解析保留时区偏移，但不保留 Go `time.Time` 的 Location 名称。
- `imagePng` 使用行过滤 0 和 stored deflate 块输出 PNG，像素和尺寸与 Go 一致，但压缩后的字节流与 Go 不同；`imageJpeg` 在固定像素下与 Go 逐字节一致。
- 模板引擎实现 Go `text/template` 的常用子集（含 `define`/`template`/`block`、`range` 内的 `break`/`continue`、`slice`、`html`/`js`/`urlquery`），模板递归调用上限 1000（Go 为 100000）；`printf` 支持 `%v/%s/%q/%d/%b/%o/%O/%x/%X/%c/%U/%f/%F/%e/%E/%g/%G/%t/%T/%%`、标志/宽度/精度（含 `*` 和 Go `[n]` 参数索引）与 `%!` 错误标记（含 `BADINDEX`），但不支持浮点 `%b/%x/%X`，复合值仅实现 `%v`/`%T`（`%#v` 回退到 `%v` 表示），字节数组仅支持 `%v`/`%x`/`%X`；类型名按仓颉类型近似映射（`int`/`int8`…/`float64` 等）；`printf` 无参数时抛异常（Go `text/template` 同样报错）；`ToUpper`/`ToLower` 使用仓颉标准库 Unicode 简单映射，部分非 ASCII 字符的映射与 Go 的 Unicode 版本可能有差异；`ToDate` 返回 `YYYY-MM-DD` 字符串。
- 词表基于上游快照 `e257d5d`（2026-12-31）生成，上游更新词表后需要重新运行 `scripts/parse_gofakeit_data.py` 和 `scripts/gen_cj_upstream.py`。
- 需要 Cangjie 1.0.0 及以上；1.1.x 未单独测试。
- 不包含 CLI 和 HTTP Server。
- `@FakeFill` 宏包 `gofakeit4cj.macros` 是编译期代码，`cjcov` 统计覆盖率时通过 `-e "src/macros"` 排除，宏生成的代码由测试端到端覆盖。
- 尚未向 Cangjie-TPC 或仓颉中心仓提交收录申请，也尚未发布到仓颉中心仓。

## 参与贡献

- **维护者**：Libres（GitCode：`Libres`，GitHub：`Libres-coder`）
- **贡献指南**：[CONTRIBUTING.md](CONTRIBUTING.md)，包含开发环境、测试与文档生成命令、提交规范。
- **行为准则**：参与项目即表示同意遵守 [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md)。
- **Issue 与 PR**：均可提交，请使用仓库的 Issue 模板并按 PR 模板填写。提交 PR 前请在本地运行 `bash scripts/quality_gate.sh` 并确保全部检查通过。
- **安全问题**：请按 [SECURITY.md](SECURITY.md) 私下报告，不要公开提交 Issue。
- **cjlint 豁免**：如新增豁免，请同步更新 `scripts/cjlint_exemptions.json` 中的计数并填写原因。
- **测试位置**：测试统一写在 `src/test/*_test.cj`，包名 `gofakeit4cj.test`，通过 `import gofakeit4cj.*` 访问主包及子包可见的 internal 辅助函数；共享辅助放在 `src/test/shared_test.cj`。
- **文档更新**：修改公开 API 后，请重新运行 `python scripts/gen_parity.py <gofakeit-snapshot>` 和 `python scripts/gen_api_doc.py`。
- **提交信息**：请附带 `Signed-off-by: 姓名 <邮箱>`。

## 开源协议与声明

本项目使用 [MIT](LICENSE) 许可证。

上游 [brianvoe/gofakeit](https://github.com/brianvoe/gofakeit) 使用 MIT License（Copyright (c) 2015 Brian Voelker）。词表来源和版权声明见 [NOTICE](NOTICE) 与 [README.OpenSource.md](README.OpenSource.md)。JPEG 编码器移植自 Go 标准库 `image/jpeg`（BSD-3-Clause），并包含 Independent JPEG Group（IJG）`jfdctint.c` 的声明，相关声明收录在 [NOTICE](NOTICE) 中。

## 相关文档

- [docs/upstream-parity.md](docs/upstream-parity.md)：上游 gofakeit 逐函数对齐矩阵
- [docs/api.md](docs/api.md)：公开 API 索引
- [docs/design.md](docs/design.md)：设计与实现说明
- [docs/quality-gate.md](docs/quality-gate.md)：质量门禁与 cjlint 豁免登记
- [docs/coverage-report.md](docs/coverage-report.md)：覆盖率与测试分布
- [CHANGELOG.md](CHANGELOG.md)：版本变更记录
- [CONTRIBUTING.md](CONTRIBUTING.md)：贡献流程与开发约定
- [SECURITY.md](SECURITY.md)：安全问题报告方式
- [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md)：社区行为准则

## English Summary

`gofakeit4cj` is a Cangjie port of the Go random test data library [gofakeit](https://github.com/brianvoe/gofakeit). Version v0.2.0 implements all 382 upstream package-level functions; the per-function mapping and interface differences are documented in `docs/upstream-parity.md`.

The library has no third-party runtime dependencies and provides data generators, CSV/JSON/XML/SQL/FixedWidth generators, a lookup registry (all 369 upstream built-in entries registered, including date/time layout formatting and credit card options), RE2-subset regex generation (including full `{n,m}` ranges and non-ASCII classes), `map()`, a Go `text/template` subset (including named templates, `break`/`continue`, `slice`, `html`/`js`/`urlquery`, and Go `fmt`-style `printf` flags/width/precision/verbs) with `markdown()` and `emailText()`, `image()`/`imageJpeg()`/`imagePng()`, and `structFill()`/`sliceFill()` with the `@FakeFill` derive macro (including `DateTime` fields with `@FakeFormat`).

It ships with 181 passing test cases and 100% line coverage (14711/14711 total lines and 9170/9170 logic lines on Cangjie 1.0.0; 14663/14663 and 9159/9159 on 1.0.5; 15261/15261 and 9159/9159 on 1.2.0; the compile-time macro package `src/macros` is excluded from runtime coverage). The quality gate (`bash scripts/quality_gate.sh`) has been verified on Cangjie 1.0.0 (Windows x86_64), 1.0.5 LTS and 1.2.0 STS (Linux x86_64).

Licensed under MIT. Upstream attributions and the Go BSD-3-Clause / Independent JPEG Group notices are included in `NOTICE` and `README.OpenSource.md`.

# gofakeit4cj

[gofakeit](https://github.com/brianvoe/gofakeit)（Go 语言随机假数据生成库）的**仓颉（Cangjie）语言移植版本**。

提供姓名、地址、互联网、日期时间、Lorem、颜色、电话、金融、商业等 110+ 个假数据生成方法，适用于单元测试夹具、演示数据、接口 Mock、数据库播种与教学样例。

- 纯仓颉实现，仅依赖 `std.*` 标准库，零第三方依赖
- 每个 `Faker` 实例持有**独立随机源**：传入种子即可完全复现输出，多个实例互不干扰
- 自带 20 个单元测试（`cjpm test` 全部通过）
- MIT 许可，数据词表改编自 gofakeit（MIT）

## 环境要求

- 仓颉编译器 / cjpm：**1.0.0**（开发与验证环境：Windows x86_64 cjnative）
- 预期兼容 1.1.x / 1.2.x 标准库（未逐一实测，如有差异请提 Issue）

## 快速开始

### 1. 作为本地/路径依赖使用

在你自己模块的 `cjpm.toml` 中加入：

```toml
[dependencies]
  gofakeit4cj = { path = "/path/to/gofakeit4cj" }
```

### 2. 示例代码

```cangjie
import gofakeit4cj.*

main() {
    let f = Faker(42u64)          // 42u64 为种子；Faker() 使用系统随机源

    println(f.name())             // Betty Lewis
    println(f.email())            // scott.4650@nwlhnusypuy.me
    println(f.address())          // 708 Franklin Way, Tucson, DE 13010
    println(f.phoneFormatted())   // (662) 363-4858
    println(f.dateTime())         // 1994-04-10 18:50:53
    println(f.sentence(wordCount: 8))
    println(f.hexColor())         // #1a7bc3
    println(f.creditCardNumber()) // 9403997770247352
    println(f.uuid())             // 64f6d7f3-2004-4c95-ac88-3d2a10a415cb
}
```

完整示例见 [`examples/demo`](examples/demo/src/main.cj)，运行：

```bash
cd examples/demo
cjpm run
```

### 3. 实际输出样例（`Faker(42u64)`）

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
creditCard  : Visa 9403997770247352 exp 12/28 cvv 204
password    : v*c&W@$$PwU0ngz^
userAgent   : Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/126.0.0.0 Safari/537.36 Edg/126.0.0.0
```

> 说明：`state()` 与 `stateAbbrev()`、`country()` 与 `countryCode()` 是相互独立的随机抽取，因此分别调用时可能不对应，这是刻意保留的“独立字段”语义。

## API 一览

所有方法都挂在 `Faker` 类上（核心文件 `src/faker.cj`，其余按领域拆分在 `src/*.cj`）。

### 核心与数值（`faker.cj`）

| 方法 | 说明 |
|---|---|
| `Faker()` / `Faker(seed: UInt64)` | 构造实例；带种子时输出可复现 |
| `seedValue(): UInt64` | 返回构造时的种子 |
| `bool()` / `int64()` / `uint64()` | 随机布尔 / 全范围整数 |
| `number(min, max)` / `numberOrMin(min, max)` | 闭区间 `[min, max]` 整数 |
| `int64Below(max)` | `[0, max)` 整数 |
| `float64()` / `float64Range(min, max)` / `float64Below(max)` | 浮点数 |
| `nextIndex(size)` | （包内）内部索引辅助 |

### 字符串与模式（`string.cj`）

| 方法 | 说明 |
|---|---|
| `letter()` / `letterN(n)` / `letterCase(upper)` | 随机字母 |
| `randomString(length)` / `randomString(list)` / `randomStringFrom(chars, length)` | 随机字符串 / 从词表抽取 / 按字符集生成 |
| `lexify(pattern)` | 把 `?` 替换为随机小写字母 |
| `numerify(pattern)` | 把 `#` 替换为随机数字 |
| `bothify(pattern)` | 同时替换 `#` 与 `?` |
| `shuffleString(value)` | 打乱字符串（支持 UTF-8） |
| `hexDigit()` / `uuid()` | 十六进制位 / UUID v4 |
| `capitalize(value)` | 首字符大写 |

### 人物（`person.cj`）

`firstName()`、`firstNameMale()`、`firstNameFemale()`、`lastName()`、`name()`、`nameMale()`、`nameFemale()`、`namePrefix()`、`nameSuffix()`、`job()`、`jobDescriptor()`、`jobLevel()`、`jobTitle()`、`hobby()`

### 地址（`address.cj`）

`city()`、`state()`、`stateAbbrev()`、`street()`、`streetName()`、`streetNumber()`、`streetPrefix()`、`streetSuffix()`、`zip()`、`country()`、`countryCode()`、`address()`、`latitude()`、`longitude()`、`timezone()`

### 互联网（`internet.cj`）

`domainName()`、`domainSuffix()`、`username()`、`email()`、`safeEmail()`、`freeEmail()`、`url()`、`ipv4Address()`、`ipv6Address()`、`macAddress()`、`password(length!: Int64 = 14)`、`userAgent()`、`httpStatusCode()`、`httpMethod()`、`imageUrl(width!: Int64 = 640, height!: Int64 = 480)`

### 日期与时间（`datetime.cj`）

`date()`、`dateRange(start, end)`、`dateTime()`、`timeString()`、`year()`、`month()`、`monthString()`、`day()`、`weekday()`、`hour()`、`minute()`、`second()`、`unixTime()`、`nanosecond()`

### 文本（`lorem.cj`）

`word()`、`sentence(wordCount!: Int64 = 8)`、`paragraph(paragraphCount!: Int64 = 3, sentenceCount!: Int64 = 4, wordCount!: Int64 = 8)`、`question()`、`quoteText()`

### 颜色（`color.cj`）

`color()`、`safeColor()`、`hexColor()`、`rgbColor()`、`rgbColorString()`

### 电话（`phone.cj`）

`areaCode()`、`exchangeCode()`、`lineNumber()`、`phone()`、`phoneFormatted()`、`tollFreePhone()`、`e164Phone()`

### 金融与商业（`finance.cj`、`business.cj`）

`currencyShort()`、`currencyLong()`、`creditCardType()`、`creditCardNumber()`（Luhn 校验合法）、`creditCardCvv()`、`creditCardExp()`、`barcode()`、`company()`、`companySuffix()`、`productName()`、`productAdjective()`、`productNoun()`、`productCategory()`、`productPrice()`

## 可复现性与设计说明

- **种子确定性**：`Faker(seed)` 内部使用 `std.random.Random(seed)`；相同的调用序列在相同种子下产生相同结果（见测试 `testSeedIsDeterministic`）。
- **实例隔离**：随机源是 `Faker` 的成员而非全局变量，不引入全局可变状态，多个测试可以并行构造各自的 `Faker` 而不串数据。
- **与 gofakeit 的差异**：
  - gofakeit 以包级函数暴露 API；本移植采用面向对象的 `Faker` 实例方法（更符合仓颉的命名与依赖管理习惯），方法名尽量保持一一对应；
  - 数据词表为精选子集（每个类别 20–40 条），足够日常测试与演示使用；
  - 暂未支持 gofakeit 的结构体标签填充（依赖反射/宏）、CLI 与 HTTP Server；计划在后续版本迭代。
- **依赖**：仅 `std.random`、`std.collection`、`std.convert`。

## 目录结构

```text
gofakeit4cj/
├── cjpm.toml            # 模块配置（static 库）
├── src/
│   ├── faker.cj         # Faker 核心类与数值方法
│   ├── string.cj        # 字符串/模式/UUID
│   ├── person.cj        # 人物
│   ├── address.cj       # 地址
│   ├── internet.cj      # 互联网
│   ├── datetime.cj      # 日期时间（自实现公历换算，不依赖平台时区）
│   ├── lorem.cj         # Lorem / 名言 / 问题
│   ├── color.cj         # 颜色
│   ├── phone.cj         # 电话
│   ├── finance.cj       # 货币、信用卡（Luhn）
│   ├── business.cj      # 公司、商品
│   ├── data_*.cj        # 各领域词表
│   └── gofakeit4cj_test.cj  # 20 个单元测试
└── examples/demo/       # 可运行示例
```

## 开发与测试

```bash
# 设置仓颉环境后（cjc / cjpm 在 PATH 中）
cjpm build
cjpm test
```

本仓库开发时使用的编译器为 Cangjie 1.0.0（Windows x86_64 cjnative），`cjpm test` 输出：

```text
Summary: TOTAL: 20
    PASSED: 20, SKIPPED: 0, ERROR: 0
    FAILED: 0
```

## Roadmap

- [ ] 更多领域词表：食物、车辆、动物、影视、音乐、学校、运动、游戏等
- [ ] `zh_CN` 本地化数据（中文姓名、地址、公司、身份证格式校验等）
- [ ] 通过宏/反射实现结构体自动填充（对应 gofakeit 的 `Struct`）
- [ ] CLI 与 HTTP 服务模式
- [ ] 发布至仓颉中心仓 `pkg.cangjie-lang.cn`，并申请加入 Cangjie-TPC

## 许可证

[MIT](LICENSE)。词表数据改编自 [brianvoe/gofakeit](https://github.com/brianvoe/gofakeit)（MIT License，Copyright (c) 2015 Brian Voelker）。

## English Summary

`gofakeit4cj` is a pure-Cangjie port of the Go library [gofakeit](https://github.com/brianvoe/gofakeit). It exposes 110+ fake-data generators (person, address, internet, datetime, lorem, color, phone, finance, business) as methods on a `Faker` class with an isolated, seedable random source. It depends only on the Cangjie standard library and ships with 20 unit tests. Build with `cjpm build`, test with `cjpm test` (Cangjie 1.0.0+). Licensed under MIT.

# gofakeit4cj 设计说明

## 1. 目标与边界

gofakeit4cj 是 Go 库 [brianvoe/gofakeit](https://github.com/brianvoe/gofakeit) 的仓颉（Cangjie）语言移植，目标是为仓颉生态提供**可复现、结构化、无第三方依赖**的假数据生成能力，用于单元测试夹具、接口 Mock、演示数据与数据库播种。

设计原则：

1. **行为可复现**：每个 `Faker` 实例自带独立的 `std.random.Random` 随机源；`Faker(seed)` 之后的所有输出由种子唯一决定，不同实例之间互不干扰（不存在隐式全局状态）。
2. **API 与上游同构**：方法名、参数和返回语义尽量与上游 `gofakeit` 的 `*Faker` 方法一一对应；命名冲突（如仓颉关键字 `type`）或 Go 特有类型在 [upstream-parity.md](upstream-parity.md) 中逐项说明。
3. **零第三方依赖**：只使用 `std.*` 标准库（`std.random`、`std.convert.Parsable`、`std.collection`、`std.unittest` 等）。
4. **数据驱动**：上游 `data/*.go` 词表由脚本解析并生成仓颉数组，避免手工抄写错误；词表与逻辑代码分离。
5. **质量可度量**：所有逻辑代码有测试，行覆盖率、cjlint 结果由 `scripts/quality_gate.sh` 统一门禁。

## 2. 模块架构

```text
gofakeit4cj (package gofakeit4cj)
├── Faker                     核心随机源与基础数值/字符串能力 (src/faker.cj, string.cj)
├── 领域模块                   person / address / internet / lorem / color / phone / datetime / finance / business
├── 上游数据词表               src/upstream_data.cj (233 个数组, 21563 条字符串词条，含分类索引表)
├── 上游 pick 方法             src/upstream_pick.cj (156 个词表随机选取方法, 脚本生成)
├── 上游扩展方法               src/upstream_more.cj (数值/平台/UA/游戏/语言等批处理实现)
├── 模板与文本生成             src/upstream_template.cj (92 token 模板引擎 + 错误/Emoji/句子/产品/支付等)
├── 结构体与 *Info             src/upstream_structs.cj (12 个数据类 + 对应 Faker 方法) + src/isbn_options.cj (ISBNOptions)
└── 补充上游函数               src/upstream_extra.cj (ShuffleAnySlice/RandomMapKey/Categories/Teams/ProductISBN)
```

所有公开方法都通过 `extend Faker` 分布在多个文件里：`Faker` 类本身只持有 `rng`、`initialSeed` 以及基础随机/数值原语（`src/faker.cj`），其他能力以扩展方法形式提供，使用者只需要 `import gofakeit4cj.*` 即可调用 `f.name()`、`f.uuid()` 等全部方法。

### 2.1 核心随机层（`src/faker.cj`）

- `Faker()` 使用系统随机源；`Faker(seed: UInt64)` 使用固定种子。
- `number(min, max)` 对 `Int64` 全范围做了溢出安全处理：快速路径在 `min >= 0 || max <= Int64.Max + min` 且距离小于 `Int64.Max` 时直接 `rng.nextInt64(distance + 1) + min`，否则走拒绝采样循环。
- `float64Range(min, max)` 对 `NaN`/反向区间返回 `min`，保证不产生非法区间。
- 所有随机下标都通过 `nextIndex(size)` 获取，空集合在调用方提前防御。

### 2.2 数据词表层

`src/upstream_data.cj` 由 `scripts/parse_gofakeit_data.py` 与 `scripts/gen_cj_upstream.py` 自动生成：

```text
上游 data/*.go ──parse_gofakeit_data.py──▶ gofakeit_data.json
                                              │
                        gen_cj_upstream.py ◀──┘
                              │
                ┌─────────────┴──────────────┐
                ▼                            ▼
        src/upstream_data.cj       src/upstream_pick.cj + generated_methods.json
        (233 个数组)                 (156 个简单 pick 方法)
```

- 非 ASCII 字符统一转义为 `\u{XXXX}`，避免编译器解析告警；
- 对 `getRandValue(f, []string{"cat", "key"})` 这类简单上游实现，脚本会生成对应的 `Faker` 方法（例如 `minecraftBiome()`、`wordNoun()`），由 `scripts/gen_pick_tests.py` 生成覆盖全部方法的测试。

### 2.3 模板引擎（`src/upstream_template.cj`）

`generate(dataVal)` 模拟上游 `generate` 的行为：

1. 先替换 `#` 为随机数字、`?` 为随机字母；
2. 再扫描 `{token}` 与 `{token:a,b}` 形式的占位符，交给 `tokenValue(name, params)` 处理；
3. 未知 token 原样保留为 `{inner}`，与上游对未知占位符的宽容行为一致；
4. 模板引擎共支持 92 个 token（含 `number:a,b` 参数、带空格的 `productaudience` 等复合 token）。

`generateFuncsOnly(dataVal)` 只处理 `{...}` 部分，用于不需要 `#`/`?` 替换的场景。

### 2.4 结构体层（`src/upstream_structs.cj`）

提供 12 个结构体数据类 `AddressInfo`、`JobInfo`、`CreditCardInfo`、`ContactInfo`、`PersonInfo`、`BookInfo`、`CarInfo`、`MovieInfo`、`SongInfo`、`AlbumInfo`、`CurrencyInfo`、`ProductInfo` 及 `Faker` 的工厂方法（`addressInfo()`、`person()` 等），另有 `ISBNOptions`（`src/isbn_options.cj`）承载 `productISBN` 的可选参数。

由于 `type` 是仓颉关键字，上游 `CreditCardInfo.Type`、`CarInfo.Type` 在本库中改名为 `cardType`、`carType`，已在 [upstream-parity.md](upstream-parity.md) 的“已知语义差异与命名调整”中记录。

### 2.5 日期时间（`src/datetime.cj`）

不依赖平台时区数据库，内置纯算法民用历转换：

- `daysFromCivil` / `civilFromDays`：Howard Hinnant 风格的格里高利历天序数与年月日互转；
- `isLeapYear` / `daysInMonthOf` / `parseDateToDays` / `formatDays`：支持 `dateRange` 的日期闭区间采样；
- 所有日期字符串使用 `YYYY-MM-DD`，时间字符串使用 `HH:MM:SS`，`dateTime()` 使用 `YYYY-MM-DD HH:MM:SS`。

### 2.6 补充上游函数（`src/upstream_extra.cj`）

- `shuffleAnySlice<T>(values): Array<T>`：Fisher-Yates 原地洗牌，对应上游基于反射的 `ShuffleAnySlice`。
- `randomMapKey<K, V>(map): ?K`：对 `HashMap` 键排序后抽样，空 map 返回 `None`，保证同种子可复现。
- `categories(): HashMap<String, Array<String>>`：由 `D_CATEGORY_NAMES` / `D_CATEGORY_SUBKEYS` 生成 34 个上游数据分类及其子键（防御性拷贝）。
- `teams(people, teamNames): HashMap<String, Array<String>>`：按人数尽可能均分（前 `len(people) % len(teams)` 个队伍多 1 人），不修改入参数组。
- `productISBN(options!: ?ISBNOptions = None): String`：ISBN-13（默认，前缀 978）与 ISBN-10（校验位 0–9/X），支持自定义分隔符与未知版本回退。
- `pastDate()` / `futureDate(): std.time.DateTime`：当前本地时间 ±1–12 小时，对应上游返回 Go `time.Time` 的 `PastDate` / `FutureDate`（使用标准库 `std.time`，不引入第三方依赖）。

## 3. 扩展方式

- 需要新增上游能力时，优先确认上游实现是否属于 `getRandValue` 简单 pick；如果是，只需把数据加入解析流程并重新运行 `gen_cj_upstream.py`。
- 手写实现放在 `upstream_more.cj`（数值/平台/文本小工具）、`upstream_template.cj`（需要 token 引擎/多步逻辑的能力）或 `upstream_extra.cj`（泛型/集合/ISBN 等补充能力）。
- 所有新增公开函数必须在 `docs/upstream-parity.md` 中反映；`scripts/gen_parity.py` 会自动扫描 `public func` 并校验映射目标真实存在。

## 4. 已知限制

- 当前对齐上游 358 / 382 个包级函数（93.7%），剩余 24 个函数见 [upstream-parity.md](upstream-parity.md)，主要是文档/格式生成器、反射填充与加密货币地址等。
- 上游 Go 的 `Struct`/`Slice` 依赖运行时反射与自定义标签，仓颉语言没有同等反射能力，需要宏或显式构建器方案，列为后续阶段。
- 词表以 `data/*.go` 生成结果为准；若上游词表更新，需要重新运行解析与生成脚本。
- 本机验证环境为 Cangjie 1.0.0 Windows x86_64 cjnative；Linux 与 1.1.x/1.2.x 通过 CI 验证（见 [quality-gate.md](quality-gate.md)）。

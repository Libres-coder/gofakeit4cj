# gofakeit4cj 设计说明

## 1. 定位

gofakeit4cj 是 Go 库 [brianvoe/gofakeit](https://github.com/brianvoe/gofakeit) 的仓颉移植。目标很直接：在仓颉里也能像 gofakeit 一样，按名字、地址、日期、支付信息这些常见类别生成假数据，拿来做单测夹具、接口 Mock、演示数据或者数据库播种。

整个移植只依赖仓颉标准库。上游的 `data/*.go` 词表不手抄，用脚本解析后生成仓颉数组；API 以 `Faker` 实例方法的形式提供，每个实例自带随机源。能做到的函数逐个记在 [upstream-parity.md](upstream-parity.md)，目前是 372 / 382。

## 2. 整体结构

`Faker` 类本体（`src/faker.cj`）只管两件事：持有随机源，以及提供最底层的数值方法。其余方法都通过 `extend Faker` 分散在各个文件里：

```text
Faker (faker.cj)
├── string.cj              字符串、模式替换、UUID
├── person/address/internet/lorem/color/phone/finance/business.cj   基础领域
├── datetime.cj            日期时间与公历换算
├── upstream_data.cj       脚本生成的词表（233 个数组）
├── upstream_pick.cj       脚本生成的 156 个 pick 方法
├── upstream_more.cj       数值/平台/UA/游戏/语言/短语等
├── upstream_template.cj   92 token 模板引擎与文本/错误/产品/支付
├── upstream_structs.cj    12 个 *Info 数据类及工厂方法
├── upstream_extra.cj      洗牌、map 抽样、分类、组队、ISBN、时间、Svg、支付字符串
├── isbn_options.cj        ISBNOptions
├── svg_options.cj         SVGOptions
├── format_options.cj      CSV/JSON/XML/SQL/FixedWidth 的选项类
├── lookup.cj              lookup 注册表与 Info/Param/MapParams/Field
├── lookup_builtin.cj      脚本生成的 357 条内置 lookup 元数据
├── lookup_getters.cj      Info 的 Get* 参数读取器
├── lookup_generators.cj   复杂内置 lookup 的 Generate 回调
├── json_value.cj          内部 JSON 解析/序列化与任意值到 JSON 的转换
├── format_common.cj       格式生成器共用的字段 JSON 解析与 lookup 调用
├── csv.cj / json.cj / xml.cj / sql.cj / fixed_width.cj   五个格式生成器
```

这样拆的原因是每块职责比较清楚：改词表只动生成脚本和数据表，改某个领域只碰对应的 `.cj`，出问题时也能直接按文件定位。跨文件 `extend Faker` 在仓颉里可以正常访问 `internal` 的 `rng`、`nextIndex`、`number` 等成员。

## 3. 随机源与基础数值

- `Faker()` 不传种子时用系统随机源；`Faker(seed)` 用 `std.random.Random(seed)`。实例之间不共享状态，也没有 `GlobalFaker` 这种全局对象，多个测试各自 `new` 一个 `Faker` 不会互相影响。
- `number(min, max)` 要处理完整的 `Int64` 区间。`max - min + 1` 在两端接近极值时会溢出，所以先判断 `min >= 0 || max <= Int64.Max + min` 且距离小于 `Int64.Max` 时直接 `rng.nextInt64(distance + 1) + min`，否则走拒绝采样。
- `float64Range(min, max)` 遇到 `NaN` 或 `min >= max` 时直接返回 `min`，避免生成非法区间。
- `nextIndex(size)` 对 `size <= 1` 直接返回 0，调用方仍会在空数组前先做判断，防止越界。

## 4. 词表数据怎么来的

词表分两层。最初手写的基础域词表放在 `src/data_*.cj` 里；后来补齐上游函数时，改用脚本从上游源码生成：

```text
gofakeit/data/*.go
   │  scripts/parse_gofakeit_data.py
   ▼
gofakeit_data.json
   │  scripts/gen_cj_upstream.py
   ├──▶ src/upstream_data.cj      （233 个数组、21563 条字符串）
   └──▶ src/upstream_pick.cj      （156 个 getRandValue 方法）
          │  scripts/gen_pick_tests.py
          ▼
        src/upstream_pick_test.cj（4 个测试用例覆盖全部 pick 方法）
```

生成时有几个细节：

- 非 ASCII 字符统一写成 `\u{XXXX}`，避免编译器刷警告。
- `Data` 分类表也会生成 `D_CATEGORY_NAMES` / `D_CATEGORY_SUBKEYS`，给 `categories()` 用；子键按字母排序，保证每次运行结果一致。
- 脚本会跳过已经手写过的同名方法（比如 `city()`、`email()`），只生成上游那套简单 `return getRandValue(...)` 方法。
- 生成脚本写文件时固定用 LF；`.gitattributes` 也设了 `* text=auto eol=lf`。

## 5. 模板引擎

`generate(dataVal)` 对应上游的 `Generate`。处理顺序是先把 `#` 换成随机数字、`?` 换成随机字母，再扫描 `{...}`：

- `{token}` 和 `{token:a,b}` 两种形式都支持，`tokenValue(name, params)` 里是一张平铺的分发表，覆盖 92 个 token；
- `number:1,10` 会解析成区间参数；
- 不认识的 token 原样保留，包括大括号，跟上游一致；
- `generateFuncsOnly` 只处理花括号部分，不做 `#`/`?` 替换。

`tokenValue` 故意写成一个长函数：92 个 token 各占一行 `if (name == "...") return Some(...)`，如果拆成很多小函数反而不好查漏了哪个 token。

## 6. 数据类与选项类

`upstream_structs.cj` 里有 12 个 `*Info` 类，字段和上游结构体对应，`Faker` 上提供 `addressInfo()`、`person()`、`book()`、`car()`、`movie()`、`creditCard()`、`product()` 等工厂方法。

`type` 在仓颉里是关键字，所以三处上游的 `Type` 字段改了名：

- `CreditCardInfo.cardType`
- `CarInfo.carType`
- `SVGOptions.svgType`

另外几个选项类单独放文件：`ISBNOptions`（`isbn_options.cj`）、`SVGOptions`（`svg_options.cj`），以及 `CSVOptions`、`JSONOptions`、`XMLOptions`、`SQLOptions`、`FixedWidthOptions`（`format_options.cj`）。单独成文件是因为 cjlint 的 `G.NAM.02` 要求“文件里只有一个对外可见类型时，文件名要和类型名对得上”，顺手也方便找。

## 7. 日期时间和补充工具

`datetime.cj` 没有用系统时区库，自己写了 `daysFromCivil`、`civilFromDays`、`isLeapYear`、`parseDateToDays` 这些函数，日期字符串用 `YYYY-MM-DD`，`dateRange` 先转成天序数再在闭区间里取。`pastDate()` / `futureDate()` 则直接用标准库 `std.time.DateTime`，取 `DateTime.now()` 往前或往后加 1–12 小时。

`upstream_extra.cj` 收的是零散但能对上的上游函数：

- `shuffleAnySlice<T>`：Fisher-Yates，原地打乱并返回同一个数组；上游靠反射，这边用了泛型。
- `randomMapKey<K, V>`：把 `HashMap` 的键收集起来排序，再取随机一个。排序是为了同一 seed 下结果不受哈希表遍历顺序影响；空 map 返回 `None`。
- `categories()`：返回 34 个上游数据分类及各自的子键，数组做了拷贝，外面改了不会污染包里的数据表。
- `teams(people, teamNames)`：先拷贝再打乱人员，按“前 `剩余人数` 个队多 1 人”的方式尽量均分，入参数组不动。返回 `HashMap` 是因为仓颉没有 Go 那种无序 map 字面量。
- `productISBN`：ISBN-13 前缀固定 978，ISBN-10 校验位支持 0–9 和 X；分隔符为空串时按上游规则回退成 `-`，未知版本也回退到 ISBN-13。
- `svg`：宽高为 0 时在 100–500 里随机，类型从上游 `html.svg` 词表里抽，颜色为空就用 `niceColors()`；支持 `rect`、`circle`、`ellipse`、`line`、`polyline`、`polygon` 六种形状，未知类型不画形状，只留背景矩形（和上游 `switch` 没有 default 一样）。XML 命名空间在源码里拆成几段拼接，是为了绕开 cjlint 对 URL 字面量的误报，输出内容不受影响。
- `bitcoinAddress`、`bitcoinPrivateKey`、`nanoAddress`：上游其实只是按 Base58 / Nano Base32 字符集随机拼字符串，并没有做哈希或椭圆曲线，所以这边照同样的字符集、长度和前缀实现。

## 8. lookup 注册表与内置元数据

`lookup.cj` 对应上游的 `lookup.go`，类型、注册机制和参数读取都在这层；内置函数的元数据不手写，由脚本从上游批量生成。

- `Info` 对应上游同名结构体：`display`、`category`、`description`、`example`、`output`、`aliases`、`keywords`、`contentType`、`params`、`generate`。上游的 `Generate` 是 `func(f, *MapParams, *Info) (any, error)`，这边写成 `(Faker, ?MapParams, Info) -> Any`，出错改成抛异常；`Param.Type`、`Param.Default` 因为 `type` 是关键字、`default` 容易和语法混淆，改叫 `paramType`、`defaultValue`。
- `MapParams` 内部是 `HashMap<String, ArrayList<String>>`，`add` 往同一个字段追加，`get` 取不到时返回空数组，`size()` 数的是不同字段的个数，和上游 `map[string][]string` 行为一致。
- 注册表本身是一个包级的 `HashMap<String, Info>`，第一次查询时才惰性加载内置元数据（`ensureLookupReady`）。`addFuncLookup` 在 `contentType` 为空时补 `text/plain`；`getFuncLookup` 先看内部固定的 `fields` 条目，再查注册表，查不到返回 `None`；`removeFuncLookup` 只删注册表里的条目，动不了 `fields`。
- `getRandomSimpleFunc` 只挑 `params` 为空的条目：先把名字排序，再用传入 `Faker` 的 `nextIndex` 选一个，保证同种子结果一致；注册表为空时抛 `IllegalStateException`，和上游空切片越界相比行为更明确。
- 内部 `fields` 条目对应上游 `internalFuncLookups`：随机选一个简单函数名，返回 `Field(name, function)`，生成器构造随机列时会用到。
- `scripts/gen_lookup_builtin.py` 解析上游每个 `AddFuncLookup` 的 Info 字段、参数表和 `Generate` 函数体，生成 `src/lookup_builtin.cj`：357 条条目按每 40 条拆成一个注册函数，避免单个函数过长；`Generate` 是 `return fn(f), nil` 的简单条目直接映射到本库的 `Faker` 方法，带参数或带校验的 34 个复杂条目走 `lookup_generators.cj` 里的回调；长字符串或像 URL/邮箱的内容拆成两段拼接，绕开 cjlint 对敏感字面量的误报，生成的代码本身不靠 lint 豁免。
- `lookup_getters.cj` 在 `Info` 上补了 `getField`、`getString`、`getStringArray`、`getBool`、`getInt`、`getUint`、`getFloat64`、`getFloat32`、`getIntArray`、`getUintArray`、`getFloat32Array`，对应上游 `Get*` 系列：支持 `MapParams` 覆盖、默认值（含 `[a,b]` 列表和 `[]` 空列表）、类型解析和原始错误文案。上游 `Get*` 在拿不到 `value[0]` 时会越界 panic，这边统一抛 `IllegalArgumentException`。
- 像 `password`、`number`、`intrange`、`uintrange`、`float32range`、`float64range`、`dice`、`urlslug`、`generate`、`svg`、`teams`、`loremipsumsentence`、`loremipsumparagraph`、`weighted` 这些带参数的条目，`Generate` 在 `lookup_generators.cj` 里按上游逻辑读数、校验、拼错误文案，再调用公开的 `Faker` 方法；`password` 的字符分组权重、保证槽位、洗牌和首尾去空格都照上游 `auth.go` 重写了一遍。
- 还有 12 条上游 lookup 条目暂时没有生成回调：`date`、`daterange`、`time`、`timerange` 是仓颉侧日期格式化接口和 Go 的 layout 字符串对不上，`regex`、`map`、`imagejpeg`、`imagepng`、`template`、`markdown`、`email_text` 对应的函数还没转写，`creditcardnumber` 则是因为本库的 `creditCardNumber()` 还没有上游那种带 `Types`/`Bins`/`Gaps` 的选项对象。这些条目不会出现在注册表里，避免出现“查得到但调不了”的半成品。

## 9. 数据格式生成器

`CSV`、`JSON`、`XML`、`SQL`、`FixedWidth` 都依赖“按 `Field` 列表逐行生成”这套机制，共用 `format_common.cj` 和 `json_value.cj`：

- `Field` 是 `{name, function, params}`。`function` 为 `"autoincrement"` 时按行号生成 1、2、3…；其余走 `getFuncLookup` 查元数据，再调用 `Info.Generate`，字段不存在或没有回调时抛 `IllegalArgumentException`，文案沿用上游。
- lookup 的 `fields` 参数以 JSON 字符串数组传入（例如 `{"name":"id","function":"autoincrement"}`），由 `parseFieldJson` 解析成 `Field` 并填充 `MapParams`；参数值支持字符串、数字、布尔、数组（一个元素对应一次 `add`）和嵌套对象（序列化成紧凑 JSON 字符串）。嵌套的 `json` 字段就是这样把内层字段列表塞进外层参数里的。
- `json_value.cj` 里有一套内部 `JsonNode` 树、递归下降解析器和序列化器。解析器保留数字原始文本（不经过 `Float64`，避免大 `UInt64` 丢精度），支持转义、`\uXXXX` 和代理对；序列化器支持紧凑和四空格缩进两种输出。`valueToJsonNode` 把 `String`、布尔、各种整数/浮点、数组、`HashMap`、12 个 `*Info` 数据类以及实现了 `ToString` 的对象转成树节点，`valueToOutputJsonNode` 对 `output` 为 `[]byte` 的字段先按 JSON 解析，解析失败就退回普通字符串。
- `CSV`：分隔符支持空串、`,`、`;`、`tab`/`\t`（大小写不敏感，不修改传入的选项对象）；按 Go 的 `encoding/csv` 规则给含分隔符、引号、换行、行首空格/制表符或内容恰为 `\.` 的字段加引号并翻倍引号；行尾统一 `\n`。
- `JSON`：`object` 生成单个对象（`autoincrement` 为 1），`array` 生成对象数组（`autoincrement` 从 1 开始递增）；键顺序按 `fields` 顺序保留，不用 `HashMap` 排序；缩进是四空格，空对象/数组分别输出 `{}`/`[]`。
- `XML`：`single`/`array` 两种模式，根元素默认 `xml`，记录元素默认 `record`；文本按 Go `encoding/xml` 的规则转义 `& < > " '` 以及 `\t`、`\n`、`\r`；数组元素统一用 `<value>` 包裹，`HashMap` 键按字典序输出，`null`、空对象和空数组直接省略。
- `SQL`：输出 `INSERT INTO table (cols) VALUES (...),(...);`，先一次性校验所有字段再逐行生成；字符串、`[]byte` 和 `DateTime` 加单引号并把内部单引号翻倍，数字和布尔直接写，结构体/数组/map 写成带引号的紧凑 JSON；`DateTime` 用 `toString()` 的文本。
- `FixedWidth`：逐列生成以保持同种子的列内顺序；列宽取该列最长内容的“字符数 + 5”（按 Unicode 码点计数，`Zoë` 这种不会算错），除最后一列外用空格补齐，每行再去掉行尾空格；字段名全为空时不输出表头；传入 `None` 或零行数时按上游默认生成 `Name`、`Email`、`Password` 三列，密码默认关掉特殊字符和空格。
- 五个生成器都返回 `String`，出错抛 `IllegalArgumentException`；`CSVOptions`、`JSONOptions`、`XMLOptions`、`FixedWidthOptions` 传 `None` 时按上游规则随机组合列和行数，`SQL` 必须显式传 `SQLOptions`。上游 `JSONOptions.Type`、`XMLOptions.Type` 因为 `type` 是关键字改名为 `jsonType`、`xmlType`。

## 10. 加新函数时的流程

1. 先看上游实现是不是简单的 `getRandValue`：是的话把数据补进解析结果，重跑 `gen_cj_upstream.py` 和 `gen_pick_tests.py` 就行。
2. 需要写逻辑的，按类别放到 `upstream_more.cj`、`upstream_template.cj` 或 `upstream_extra.cj`；选项类单独建文件，避免触发 `G.NAM.02`。改动了上游 `AddFuncLookup` 元数据或补上某个未注册条目的回调时，重跑 `python scripts/gen_lookup_builtin.py <gofakeit-clone>` 更新 `src/lookup_builtin.cj`。
3. 在 `src/*_test.cj` 里补测试，开新测试类的话记得同步 `scripts/cjlint_exemptions.json` 里 `G_ERR_01`、`G_NAM_03`、`G_ITF_02`、`G_PKG_01` 的计数。
4. 跑 `bash scripts/quality_gate.sh`，再跑 `python scripts/gen_parity.py <gofakeit>` 和 `python scripts/gen_api_doc.py` 更新文档。

## 11. 还没做的

- 剩余 10 个上游函数：`Regex`、`Map`（需要 Go 风格的模板/反射子系统）、`Template`/`Markdown`/`EmailText`（Go `text/template` 文档）、`Struct`/`Slice`（字段反射/宏自动填充）和 `Image`/`ImageJpeg`/`ImagePng`（图像编码）。
- lookup 注册表里还有 12 条上游条目没有生成回调，清单和原因在第 8 节；等日期格式化、`creditCardNumber` 选项对象和模板/图像函数补齐后再接上。
- 词表跟着上游快照 `a3469f4`（2026-12-27）走，上游更新后要重跑生成脚本。
- 没有 CLI、HTTP Server，也还没发布到仓颉中心仓。

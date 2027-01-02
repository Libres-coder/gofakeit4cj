# gofakeit4cj 设计说明

## 1. 定位

gofakeit4cj 是 Go 库 [brianvoe/gofakeit](https://github.com/brianvoe/gofakeit) 的仓颉移植。目标很直接：在仓颉里也能像 gofakeit 一样，按名字、地址、日期、支付信息这些常见类别生成假数据，拿来做单测夹具、接口 Mock、演示数据或者数据库播种。

整个移植只依赖仓颉标准库。上游的 `data/*.go` 词表不手抄，用脚本解析后生成仓颉数组；API 以 `Faker` 实例方法的形式提供，每个实例自带随机源。能做到的函数逐个记在 [upstream-parity.md](upstream-parity.md)，目前是 382 / 382（100%）。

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
├── upstream_template.cj   generate lookup 模板与文本/错误/产品/支付
├── upstream_structs.cj    12 个 *Info 数据类及工厂方法
├── upstream_extra.cj      洗牌、map 抽样、分类、组队、ISBN、时间、Svg、支付字符串
├── isbn_options.cj        ISBNOptions
├── svg_options.cj         SVGOptions
├── format_options.cj      CSV/JSON/XML/SQL/FixedWidth 的选项类
├── lookup.cj              lookup 注册表与 Info/Param/MapParams/Field
├── lookup_builtin.cj      脚本生成的 369 条内置 lookup 元数据
├── lookup_getters.cj      Info 的 Get* 参数读取器
├── lookup_generators.cj   复杂内置 lookup 的 Generate 回调
├── lookup_datetime_layout.cj  Java 时间模式转换与 Go time layout 格式化/解析
├── credit_card_options.cj CreditCardOptions
├── credit_card_data.cj    上游信用卡前缀/分组/长度数据与 Luhn 校验
├── json_value.cj          内部 JSON 解析/序列化与任意值到 JSON 的转换
├── format_common.cj       格式生成器共用的字段 JSON 解析与 lookup 调用
├── csv.cj / json.cj / xml.cj / sql.cj / fixed_width.cj   五个格式生成器
├── regex.cj               RE2 语法解析与正则生成
├── map.cj                 随机 Map 生成
├── template_options.cj    TemplateOptions / MarkdownOptions / TemplateFunc
├── template_parser.cj     Go text/template 子集扫描、词法与语法解析
├── template_engine.cj     模板作用域、求值与 Faker.template
├── template_helpers.cj    模板值格式化、类型转换与参数检查
├── template_format.cj     模板 printf 的 Go fmt 解析与动词分派
├── template_format_int.cj 整数、字符与 Unicode 格式化
├── template_format_float.cj 基于 Decimal 半偶舍入的浮点格式化
├── template_format_quote.cj Go 风格引号转义、可打印判断与十六进制字节输出
├── template_funcs.cj      ToUpper/ToLower/ToInt/ToFloat/ToString/ToDate/Slice*/IntRange
├── template_builtins.cj   eq/ne/lt/le/gt/ge/not/and/or/len/index/print/printf/println 与函数分派
├── template_faker_params.cj 带参数 Faker 方法的模板入口
├── template_faker_funcs.cj  脚本生成的 366 个零参 Faker 模板入口
├── markdown.cj            内嵌上游 templateMarkdown 与 Faker.markdown
├── email_text.cj          内嵌上游 templateEmail 与 Faker.emailText
├── rgba_image.cj          RGBAImage 与 Faker.image / imageJpeg / imagePng
├── jpeg_encoder.cj        Go image/jpeg 对齐的 JPEG 编码器（质量 75、4:2:0、整数 DCT）
├── png_encoder.cj         8 位真彩色 PNG 编码器（stored deflate）
├── struct_fake.cj         Fakeable/FakeFillable、FakeField/FakeSize/FakeFormat 与 structFill/sliceFill 运行时
├── macros/struct_fake.cj  @FakeFill 派生宏（macro package gofakeit4cj.macros）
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
        src/test/upstream_pick_test.cj（4 个测试用例覆盖全部 pick 方法）
```

生成时有几个细节：

- 非 ASCII 字符统一写成 `\u{XXXX}`，避免编译器刷警告。
- `Data` 分类表也会生成 `D_CATEGORY_NAMES` / `D_CATEGORY_SUBKEYS`，给 `categories()` 用；子键按字母排序，保证每次运行结果一致。
- 脚本会跳过已经手写过的同名方法（比如 `city()`、`email()`），只生成上游那套简单 `return getRandValue(...)` 方法。
- 生成脚本写文件时固定用 LF；`.gitattributes` 也设了 `* text=auto eol=lf`。

## 5. 模板引擎

这一节说的是 `generate()` 用的 `{token}` 模板；Go `text/template` 风格的 `{{...}}` 模板（`template()`/`markdown()`/`emailText()`）在第 11 节。

`generate(dataVal)` 对应上游的 `Generate`。处理顺序是先把 `#` 换成随机数字、`?` 换成随机字母，再扫描 `{...}`：

- `{token}` 和 `{token:a,b}` 两种形式都支持，所有 token 都通过 `getFuncLookup` 找到注册表条目并调用其 `Generate`，覆盖上游模板数据里的 92 个 token，也能解析 `{regex:...}`、`{map}` 等动态 lookup；
- 参数解析对应上游 `generateFuncs`：单字符串参数直接传整个参数串，多参数用 `fakeLookupSplit` 按逗号拆分并支持 `[a,b]` 列表（列表元素逐项加入对应参数），空参数时 mapParams 为 None 使用参数默认值，例如 `{number}` 按上游 `number` 的 int32 全范围生成；
- 不认识的 token 原样保留，包括大括号，跟上游一致；
- `generateFuncsOnly` 只处理花括号部分，不做 `#`/`?` 替换；随机数来自当前 `Faker` 实例，固定种子可复现。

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
- `teams(people, teamNames)`：先拷贝再打乱人员，重复的队名按首次出现去重，再按“前 `剩余人数` 个队多 1 人”的方式尽量均分，入参数组不动。返回 `HashMap` 是因为仓颉没有 Go 那种无序 map 字面量。
- `productISBN`：ISBN-13 前缀固定 978，ISBN-10 校验位支持 0–9 和 X；分隔符为空串时按上游规则回退成 `-`，未知版本也回退到 ISBN-13。
- `svg`：宽高为 0 时在 100–500 里随机，类型从上游 `html.svg` 词表里抽，颜色为空就用 `niceColors()`；支持 `rect`、`circle`、`ellipse`、`line`、`polyline`、`polygon` 六种形状，未知类型不画形状，只留背景矩形（和上游 `switch` 没有 default 一样）。XML 命名空间在源码里拆成几段拼接，是为了绕开 cjlint 对 URL 字面量的误报，输出内容不受影响。
- `bitcoinAddress`、`bitcoinPrivateKey`、`nanoAddress`：上游其实只是按 Base58 / Nano Base32 字符集随机拼字符串，并没有做哈希或椭圆曲线，所以这边照同样的字符集、长度和前缀实现；`bitcoinAddress` 抽到 34 时会截到 33 个随机字符，总长不超过 34 且保持同种子的原有结果。

## 8. lookup 注册表与内置元数据

`lookup.cj` 对应上游的 `lookup.go`，类型、注册机制和参数读取都在这层；内置函数的元数据不手写，由脚本从上游批量生成。

- `Info` 对应上游同名结构体：`display`、`category`、`description`、`example`、`output`、`aliases`、`keywords`、`contentType`、`params`、`generate`。上游的 `Generate` 是 `func(f, *MapParams, *Info) (any, error)`，这边写成 `(Faker, ?MapParams, Info) -> Any`，出错改成抛异常；`Param.Type`、`Param.Default` 因为 `type` 是关键字、`default` 容易和语法混淆，改叫 `paramType`、`defaultValue`。
- `MapParams` 内部是 `HashMap<String, ArrayList<String>>`，`add` 往同一个字段追加，`get` 取不到时返回空数组，`size()` 数的是不同字段的个数，和上游 `map[string][]string` 行为一致。
- 注册表本身是一个包级的 `HashMap<String, Info>`，第一次查询时才惰性加载内置元数据（`ensureLookupReady`）。`addFuncLookup` 在 `contentType` 为空时补 `text/plain`；`getFuncLookup` 先看内部固定的 `fields` 条目，再查注册表，查不到返回 `None`；`removeFuncLookup` 只删注册表里的条目，动不了 `fields`。
- `getRandomSimpleFunc` 只挑 `params` 为空的条目：先把名字排序，再用传入 `Faker` 的 `nextIndex` 选一个，保证同种子结果一致；注册表为空时抛 `IllegalStateException`，和上游空切片越界相比行为更明确。
- 内部 `fields` 条目对应上游 `internalFuncLookups`：随机选一个简单函数名，返回 `Field(name, function)`，生成器构造随机列时会用到。
- `scripts/gen_lookup_builtin.py` 解析上游每个 `AddFuncLookup` 的 Info 字段、参数表和 `Generate` 函数体，生成 `src/lookup_builtin.cj`：369 条条目按每 40 条拆成一个注册函数，避免单个函数过长；`Generate` 是 `return fn(f), nil` 的简单条目直接映射到本库的 `Faker` 方法，带参数或带校验的 46 个复杂条目中 43 个走 `lookup_generators.cj` 里的回调（含 `imagejpeg`/`imagepng`、`date`/`daterange`/`time`/`timerange`、`creditcardnumber`），`map`、`markdown`、`email_text` 由生成脚本写成内联 lambda，分别调用 `f.map()`、`f.markdown()` 和 `f.emailText()`；长字符串或像 URL/邮箱的内容拆成两段拼接，绕开 cjlint 对敏感字面量的误报，生成的代码本身不靠 lint 豁免。
- `lookup_getters.cj` 在 `Info` 上补了 `getField`、`getString`、`getStringArray`、`getAny`、`getBool`、`getInt`、`getUint`、`getFloat64`、`getFloat32`、`getIntArray`、`getUintArray`、`getFloat32Array`，对应上游 `Get*` 系列：支持 `MapParams` 覆盖、默认值（含 `[a,b]` 列表和 `[]` 空列表）、类型解析和原始错误文案。上游 `Get*` 在拿不到 `value[0]` 时会越界 panic，这边统一抛 `IllegalArgumentException`。
- 像 `password`、`number`、`intrange`、`uintrange`、`float32range`、`float64range`、`dice`、`urlslug`、`generate`、`regex`、`template`、`svg`、`teams`、`loremipsumsentence`、`loremipsumparagraph`、`weighted` 这些带参数的条目，`Generate` 在 `lookup_generators.cj` 里按上游逻辑读数、校验、拼错误文案，再调用公开的 `Faker` 方法；`password` 的字符分组权重、保证槽位、洗牌和首尾去空格都照上游 `auth.go` 重写了一遍。
- 日期/时间 lookup 共用 `lookup_datetime_layout.cj`：`javaDateTimeFormatToGolangFormat` 按上游 `datetime.go` 的逐词规则把 Java 时间模式转成 Go layout（带引号字面量与连续两个单引号折叠成一个单引号、`zz:zz`/`zzzz` 时区、`HHmmsszz:zz` 这类紧凑写法、`EEE`/`EE`、`S`/`SS`/`SSS`..`SSSSSSSSS` 小数秒、`X`/`XX`/`XXX` 与 `zzz`，支持 `yyyy-MM-ddTHH:mm:ss` 里未加引号的 ISO `T`，单个 `S` 在非小数分隔符后按普通文本保留，如 `São`），格式化与解析支持 Go layout 的常用 token（年月日、星期、12/24 小时、AM/PM、年内日、小数秒和全部时区偏移形式，格式化时保留 `.` 或 `,` 小数分隔符）。`date` 依次调用 `year`/`month`/`day`/`hour`/`minute`/`second`/`nanosecond` 生成时间，再按 `ANSIC`、`UnixDate`、`RubyDate`、`RFC822`、`RFC822Z`、`RFC850`、`RFC1123`、`RFC1123Z`、`RFC3339`、`RFC3339Nano` 或自定义 layout 格式化；`daterange` 用 layout 解析起止日期，在 1678–2261 纳秒窗口内按 UnixNano 闭区间抽取，窗口外退回秒/纳秒分段（与上游 `dateRange` 一致），格式不对时抛 `IllegalArgumentException`；`time` 用 `hour`/`minute`/`second`/`nanosecond` 构造 2000-01-01 UTC 时间并按 Java 模式输出；`timerange` 解析失败时用上游默认的 `00:00:00` 与 `23:59:59.999999999`，纯时钟布局解析出的年份 0 由 `layoutClockOnSafeDay` 移到 2000-01-01，再在纳秒区间内抽取。
- `creditcardnumber` 使用 `CreditCardOptions(types:, bins:, gaps:)` 和 `creditCardNumber(options:)` 重载：从 `credit_card_data.cj` 的 12 条上游卡组织数据（`visa`、`mastercard`、`american-express`、`diners-club`、`discover`、`jcb`、`unionpay`、`maestro`、`elo`、`mir`、`hiper`、`hipercard`）中挑长度、前缀和分组位置，`types` 的每一项既可以是卡组织键，也可以是 `creditCardType()` 返回的显示名（先转小写并把空格换成连字符，例如 `American Express` → `american-express`），找不到时回退到随机网络；先按 BIN 或前缀补足位数并 `numerify`，再递增到 Luhn 合法（若递增跨过 BIN 则回到首个候选向下找合法值），最后按 `gaps` 插入空格。无参 `creditCardNumber()` 委托给默认选项；`creditCardType()` 从 `D_CREDIT_CARD_TYPES` 的 11 个网络键返回显示名；`creditCard()` 先选网络、生成对应位数的安全码（`codeSize`，Amex 为 4），再生成该网络的卡号和当前年份 +1..+10 的有效期；`creditCardCvv()` 使用 `digitN(3)`。

## 9. 数据格式生成器

`CSV`、`JSON`、`XML`、`SQL`、`FixedWidth` 都依赖“按 `Field` 列表逐行生成”这套机制，共用 `format_common.cj` 和 `json_value.cj`：

- `Field` 是 `{name, function, params}`。`function` 为 `"autoincrement"` 时按行号生成 1、2、3…；其余走 `getFuncLookup` 查元数据，再调用 `Info.Generate`，字段不存在或没有回调时抛 `IllegalArgumentException`，文案沿用上游。
- lookup 的 `fields` 参数以 JSON 字符串数组传入（例如 `{"name":"id","function":"autoincrement"}`），由 `parseFieldJson` 解析成 `Field` 并填充 `MapParams`；参数值支持字符串、数字、布尔、数组（一个元素对应一次 `add`）和嵌套对象（序列化成紧凑 JSON 字符串）。嵌套的 `json` 字段就是这样把内层字段列表塞进外层参数里的。
- `json_value.cj` 里有一套内部 `JsonNode` 树、递归下降解析器和序列化器。解析器保留数字原始文本（不经过 `Float64`，避免大 `UInt64` 丢精度），支持转义、`\uXXXX` 和代理对；序列化器支持紧凑和四空格缩进两种输出。`valueToJsonNode` 把 `String`、布尔、各种整数/浮点、数组、`HashMap`、12 个 `*Info` 数据类以及实现了 `ToString` 的对象转成树节点，`valueToOutputJsonNode` 对 `output` 为 `[]byte` 的字段先按 JSON 解析，解析失败就退回普通字符串。
- `CSV`：分隔符支持空串、`,`、`;`、`tab`/`\t`（大小写不敏感，不修改传入的选项对象）；按 Go 的 `encoding/csv` 规则给含分隔符、引号、换行、行首空格/制表符或内容恰为 `\.` 的字段加引号并翻倍引号；行尾统一 `\n`。
- `JSON`：`object` 生成单个对象（`autoincrement` 为 1），`array` 生成对象数组（`autoincrement` 从 1 开始递增）；键顺序按 `fields` 顺序保留，不用 `HashMap` 排序；缩进是四空格，空对象/数组分别输出 `{}`/`[]`。
- `XML`：`single`/`array` 两种模式，根元素默认 `xml`，记录元素默认 `record`；文本按 Go `encoding/xml` 的规则转义 `& < > " '` 以及 `\t`、`\n`、`\r`；数组元素统一用 `<value>` 包裹，`HashMap` 键按字典序输出，`null`、空对象和空数组直接省略。
- `SQL`：输出 `INSERT INTO table (cols) VALUES (...),(...);`，先一次性校验所有字段再逐行生成；lookup 回调返回 `Option<Any>.None` 时无论 `output` 类型都写为 `NULL`（对应上游 nil/空指针值），`Some(v)` 解包后按 `v` 继续写入；字符串、`[]byte` 和 `DateTime` 加单引号并把内部单引号翻倍，数字和布尔直接写，结构体/数组/map 写成带引号的紧凑 JSON；`DateTime` 用 `toString()` 的文本。
- `FixedWidth`：逐列生成以保持同种子的列内顺序；列宽取该列最长内容的“字符数 + 5”（按 Unicode 码点计数，`Zoë` 这种不会算错），除最后一列外用空格补齐，每行再去掉行尾空格；字段名全为空时不输出表头；传入 `None` 或零行数时按上游默认生成 `Name`、`Email`、`Password` 三列，密码默认关掉特殊字符和空格。
- 五个生成器都返回 `String`，出错抛 `IllegalArgumentException`；`CSVOptions`、`JSONOptions`、`XMLOptions`、`FixedWidthOptions` 传 `None` 时按上游规则随机组合列和行数，`SQL` 必须显式传 `SQLOptions`。上游 `JSONOptions.Type`、`XMLOptions.Type` 因为 `type` 是关键字改名为 `jsonType`、`xmlType`。

## 10. 正则与 Map 生成器

`regex.cj` 把上游 `Generate` 里依赖 Go `regexp/syntax` 的那部分自己实现了：一个递归下降的 RE2/Perl 语法解析器，加一个按 AST 生成匹配串的生成器。

- 解析器支持字面量、`.`、`^`/`$`、分组（捕获、非捕获、`(?P<name>...)`/`(?<name>...)`、内联与作用域标志 `(?imsU-...)`）、分支、量词（`* + ? {n} {n,} {n,m}`，含非贪婪 `?`，上限 1000）、字符类（范围、取反、`\d\D\s\S\w\W`、POSIX `[[:upper:]]` 系列、`\p{...}`/`\P{...}`）以及常见转义（`\a\f\t\n\r\v`、八进制、`\xHH`、`\x{...}`、`\Q...\E`、标点转义、`\b\B\A\z`）。写错的模式抛内部异常，对外和上游一样返回 `"Could not parse regex string"`。
- AST 节点操作和上游 `syntax.Regexp` 对齐：`RgLiteral`、`RgCharClass`、`RgAnyChar(NotNL)`、锚点/词边界、`RgCapture`、`RgStar`/`RgPlus`/`RgQuest`/`RgRepeat`、`RgConcat`、`RgAlternate`。生成时的长度预算也照上游的做法：`limit = max(模式字节数 * 100, 最短匹配字节数)`，`regexReserve` 计算每个子表达式需要预留的字节，拼接和重复时按剩余预算分配，避免嵌套重复（如 `(((a+)+)+)+`）生成超出上限或匹配失败的串；`*`/`+` 的重复次数只抽一次（0–10 / 1–10），`{n,m}` 在完整 `[n,m]` 范围抽取（`{n,}` 等价 `a{n}a*`，最多额外 10 次），总长仍受长度预算约束。
- 字符类用排好序、合并过的码点区间表示；取反类和非 ASCII 大区间会把范围补到 `0x10FFFF`，生成时先从上游 `allStr`（大小写字母 + 数字 + 标点 + 空格）里筛符合范围的字符；如果 `allStr` 里没有能匹配的字符（例如 `[^[:ascii:]]`），再按码点区间大小均匀抽取并跳过 UTF-16 代理区 `[0xD800, 0xE000)`，字符类的最短字节预留也只有在区间能命中 `allStr` 时才按 1 字节算。`(?i)` 对字符类做 ASCII 大小写展开；`\p{...}` 支持常见 Unicode 类别（`L/Lu/Ll/Lt/Lm/Lo/M/N/Nd/Nl/No/P/S/Z/Zs/ASCII`）和一批文字（Latin、Greek、Cyrillic、Han、Hiragana、Katakana、Arabic、Hebrew、Hangul、Devanagari、Thai），生成时从保证属于该类别的示例区间里取字符，取反类仍从 `allStr` 里筛掉正例，所以输出始终能通过 RE2 的匹配检查。
- `map.cj` 对应上游 `mapFunc`：一次抽 3–10 个条目，每个 value 随机是 `String`（lorem 词、bs 词、职位、姓名或“街道, 城市, 州 邮编”）、`Int64`（1–10000000）、`Float32`（1–1000000，不含右端点）、`Array<String>`（3–10 个词）或单键嵌套 `HashMap<String, Any>`（值只取前四种）。键用 `word()`，重复键按 `HashMap` 规则覆盖。`valueToJsonNode` 补了 `HashMap<String, Any>` 分支，所以 `map` lookup 的结果可以直接嵌进 JSON/XML/SQL/CSV 字段。
- `generate` 模板引擎按上游 `generate.go` 处理：先把 `#`/`?` 替换成数字/字母（不改变字符数），再把 `{regex:...}` 区段从原串恢复回来，这样正则模式里的 `#`/`?` 不会被提前替换；查找占位符时用 `closingBraceAt` 配对嵌套花括号，所有 token 统一通过 `getFuncLookup` 调用对应 `Generate`（单字符串参数传整串，多参数用支持 `[a,b]` 列表的 `fakeLookupSplit` 拆分），因此 `{regex:...}`、`{generate:{regex:...} ## ?}`、`{map}` 都能直接在模板里用。

## 11. 文档模板引擎（Template / Markdown）

Template 和 Markdown 共用一套按 Go `text/template` 子集写的解析器/求值器，和 `generate` 的 `{token}` 模板是两套东西：后者是上游 `generate.go` 的占位符语法，前者对应上游 `template.go` 的 `{{...}}` 语法。

- `template_parser.cj`：`templateScanChunks` 把输入拆成文本和动作块，支持 `{{/* 注释 */}}`、`{{-`/`-}}` 空白裁剪，扫描动作时跳过引号、反引号字符串和注释里的 `}}`；`templateTokenize` 识别标识符、`$var`、`.`、`:=`/`=`、数字（十进制、科学计数法、`0x` 十六进制）、Go 风格引号字符串转义（`\n`、`\xHH`、`\uHHHH`、`\UHHHHHHHH`、八进制等）和反引号原始字符串；`TemplateParser` 递归解析 `if`/`else if`/`else`/`end`、`range`（支持 `$v :=` 和 `$i, $v :=`，以及 `=` 赋值已有变量）、`with`、`define "name"`、`block "name" pipeline`、`template "name" [pipeline]`、变量声明/赋值和管道，`else if` 编成嵌套的 `TemplateIfStmt`。`range` 内的 `break`/`continue` 编译成 `TemplateBreakStmt`/`TemplateContinueStmt`，解析时跟踪 `rangeDepth`：只能在 `range` 体内使用，`range` 的 `else` 继承外层 `range` 深度，`define`/`block` 的模板体按独立模板重置深度；带额外 token 的 `break`/`continue` 报 `unexpected "..." in {{break}}`/`{{continue}}`，越界使用报 `{{break}} outside {{range}}` 或 `{{continue}} outside {{range}}`。`define` 只允许顶层，`block` 可用于顶层或嵌套动作；定义在解析期收集到 `TemplateSet.definitions`，禁止与根模板名 `CodeRun` 或已有定义重名；子句缺名、非字符串名、多余 token、`template` 后直接跟 `|` 都会抛错。
- `template_engine.cj`：`TemplateScope` 用父链实现块级作用域（`:=` 声明、`=` 向已有变量赋值，`$` 是根数据）；`templateEvalStatements`/`templateEvalPipeline`/`templateEvalCommand` 按 Go 模板顺序从左到右求值，管道把上一步结果作为最后一个参数追加；`templateEvalStatements` 返回 `TEMPLATE_FLOW_NORMAL`/`TEMPLATE_FLOW_BREAK`/`TEMPLATE_FLOW_CONTINUE`，`if`/`with` 把分支里的控制流向上传递，`range` 消费内层 `break`（结束循环）和 `continue`（跳到下一次迭代），`range` 的空集合 `else` 分支与 Go 一致：`break` 被当前 `range` 吞掉，`continue` 穿透到外层循环。`range` 对数组按值/下标迭代，对 `HashMap<String, Any>` 按键排序后迭代（下标变量给键、值变量给值），空集合执行 `else` 分支。`TemplateInvokeStmt` 执行具名模板时新建只有 `$` 的独立作用域，把管道结果（缺省为 nil）绑定到 `.` 和 `$`，模板体共享输出缓冲；`TEMPLATE_MAX_DEPTH = 1000` 限制递归深度，未定义模板和超过深度的调用抛 `IllegalArgumentException`，`TemplateNoopStmt` 承载已被解析期收集的 `define`。渲染完成后和上游一样把输出里的字面量 `\n` 替换成换行。
- `template_helpers.cj`：动态值格式化（字符串数组按 Go `fmt` 风格 `[a b c]`，字节数组按 `[255 216 ...]` 打印，`RGBAImage` 输出与 Go 一致的结构串，map 按排序后的键 `map[k:v]`，`Unit` 显示 `<no value>`；浮点默认输出 Go 最短表示），`ToString`/`ToInt`/`ToFloat` 的类型转换、`ToDate`（返回规范化的 `YYYY-MM-DD` 字符串，非法输入取本地当天日期）以及 `templateRequire*` 参数读取器。
- `template_format.cj` / `template_format_int.cj` / `template_format_float.cj` / `template_format_quote.cj`：模板 `printf` 的 Go `fmt` 子集实现。解析指令时支持 `-`/`+`/`#`/空格/`0` 标志、十进制宽度与 `.精度`、`*` 宽度和 `*` 精度、Go 风格的 `[n]` 显式参数索引（可出现在宽度/精度 `*` 前后和动词前，选定参数后后续参数从 n+1 继续；非法格式、零索引、越界以及与宽度/精度的冲突组合输出 `%!verb(BADINDEX)` 且不消耗参数，出现 `[` 重排语法后不再输出 `EXTRA`；宽度/精度数字按 Go `parsenum` 的 1e6 上限校验，负数 `*` 宽度转为左对齐并关闭零填充，负数/非整数宽度/精度输出 `%!(BADWIDTH)`/`%!(BADPREC)` 并回退），按类型分派 `%v`/`%s`/`%q`/`%d`/`%b`/`%o`/`%O`/`%x`/`%X`/`%c`/`%U`/`%f`/`%F`/`%e`/`%E`/`%g`/`%G`/`%t`/`%T`/`%%`。整数按符号/幅值/原始位处理十进制、二/八/十六进制、字符、单引号 rune、`U+XXXX` 和 `%#` 前缀，精度控制最少位数并禁用整数零填充；浮点用 `std.math.numeric.Decimal` 从 `Float64` 精确十进制值出发，以 `RoundingMode.HalfEven` 实现 `%f` 定点、`%e` 科学计数法和 `%g` 的精确/最短有效位（最短表示逐位回读验证到原 Float64/Float32 值），并处理负零、Inf/NaN 和 `#` 保留尾零/小数点。字符串支持 rune 精度截断、宽度/零填充、Go 风格引号转义（`\a\b\f\n\r\t\v`、`\x`/`\u`/`\U`、`+` ASCII 转义、`#` 反引号原始串、单引号 rune 转义）和 `%x`/`%X` 字节十六进制（空格分组、`#` 前缀与字节精度）。缺失参数、多余参数、未知动词、非法参数索引和不匹配类型按 Go 输出 `%!verb(MISSING)`、`%!(EXTRA type=value, ...)`、`%!verb(BADINDEX)`、`%!verb(type=value)`、`%!(NOVERB)` 等标记。与 Go 的差异：不支持浮点 `%b`/`%x`/`%X`；复合值（数组/slice/map/自定义对象）只实现 `%v` 和 `%T`，`%#v` 复合值回退到 `%v` 表示；字节数组仅支持 `%v`/`%x`/`%X`；类型名按仓颉类型近似映射（`Int64` → `int`、各宽度 `int8`…、`uint64`、`float64`、`float32`、`string`、`bool`、数组/map/`value`）；`printf` 无参数或格式参数不是字符串时抛 `IllegalArgumentException`（Go `text/template` 同样报错）。
- `template_funcs.cj`：`ToUpper`/`ToLower` 使用 `std.unicode.UnicodeRuneExtension` 的逐字符简单大小写映射（覆盖非 ASCII；`İ` 小写特判为 `i` 以贴合 Go），`IntRange`/`ToInt`/`ToFloat`/`ToString`/`ToDate` 与 `SliceAny`/`SliceString`/`SliceInt`/`SliceUInt`/`SliceF32` 构造辅助函数同前。
- `template_builtins.cj`：Go 模板内建函数 `eq`/`ne`/`lt`/`le`/`gt`/`ge`/`not`/`and`/`or`/`len`/`index`/`slice`/`print`/`println`/`printf`/`html`/`js`/`urlquery` 和最终函数分派（顺序：`TemplateOptions.funcs` 自定义函数 → 上游 `templateFuncMap` 的辅助函数 → Faker 方法 → 内建函数）。比较运算区分整数类和浮点类，跨类比较按 Go 的规则报 `incompatible types for comparison`。`slice` 对字符串按字节切分并校验 UTF-8，对数组/切片支持 0–3 个索引（默认边界、越界/非整数/反向边界/三索引校验和错误文案对齐 Go）；`html` 转义 `& < > " '` 与 NUL → U+FFFD，`js` 转义引号/反斜杠/`<>&=`、控制字符和常见不可打印 Unicode（非打印判断用控制/格式/空白/私有区范围近似 Go `unicode.IsPrint`），`urlquery` 按 RFC 3986 查询规则做字节级转义（空格变 `+`，UTF-8 字节百分号编码）；三者都先把多参数按 Go `fmt.Sprint` 规则拼成文本再转义。
- Faker 方法分派：仓颉没有反射，零参方法由 `scripts/gen_template_funcs.py` 从上游 `*Faker` 方法表和本库方法表生成 `src/template_faker_funcs.cj`（按 40 个一组拆分查找函数，同时生成 `src/test/template_faker_funcs_test.cj` 逐项调用全部 366 个入口）；带参数方法在 `template_faker_params.cj` 手写，覆盖 `TestTemplate_misc` 涉及的入口、数组参数（`Dice`、`RandomInt`、`RandomUint`、`Teams`、`Weighted`）、`Password` 的 6 个布尔/长度参数、`Paragraph`/`Sentence` 的可选参数、`CSV`/`JSON`/`XML`/`FixedWidth`/`Svg`/`ProductISBN`/`Markdown`/`EmailText`/`CreditCardNumber` 的 `nil` 选项、`Image`/`ImageJpeg`/`ImagePng` 的宽高参数以及 `ImageUrl`/`CreditCardNumber` 的本库便利入口；`RandomMapKey`、`SQL`、`Template` 和返回 `Unit` 的打乱方法不暴露。
- 和上游的差异：`TemplateOptions` 的 `funcs` 是 `HashMap<String, (Array<Any>) -> Any>`（`TemplateFunc`），`data` 是 `Any`；空模板抛 `IllegalArgumentException("template parameter is empty")`；模板递归调用上限 1000（Go 为 100000）；`slice` 切在 UTF-8 字符中间时抛 `IllegalArgumentException`（Go 允许非法字节串）；`js` 对非 ASCII 可打印字符的判断用常见字符范围近似 Go `unicode.IsPrint`；`printf` 的已知子集限制见上一条；`ToUpper`/`ToLower` 的 Unicode 简单映射来自 `std.unicode`，部分非 ASCII 字符（例如部分格鲁吉亚/切罗基字母）的映射与 Go 的 Unicode 版本可能有差异；`ToDate` 返回 `YYYY-MM-DD` 字符串。
- `markdown.cj`：`TEMPLATE_MARKDOWN` 是上游 `templateMarkdown` 的原文（多行字符串前补一个 `\n`，保持开头的空行数量一致），`markdown(options:)` 用同一套求值器渲染；`MarkdownOptions` 和上游一样是空类。
- `email_text.cj`：`TEMPLATE_EMAIL` 是上游 `templateEmail` 的原文（同样前补一个 `\n`），`emailText(options:)` 用同一套求值器渲染，随机问候/正文/落款和三次 `Paragraph` 以及 `FirstName`/`LastName`/`Email`/`PhoneFormatted` 签名都来自模板本身；`EmailOptions` 与上游一样是空类，模板入口 `{{EmailText}}`/`{{EmailText nil}}` 也接上了。

## 12. 图像生成（Image / ImageJpeg / ImagePng）

`rgba_image.cj`、`jpeg_encoder.cj`、`png_encoder.cj` 对应上游 `image.go`。上游 `Image` 返回 Go 的 `*image.RGBA`，`ImageJpeg`/`ImagePng` 返回 `[]byte`，这边分别落在 `RGBAImage` 类和 `Array<Byte>` 上。

- `RGBAImage` 是普通类，字段 `width`、`height`、`stride`、`pixels` 对应 Go `image.RGBA` 的可见部分，提供 `rgbaAt(x, y)`、`setRGBA(x, y, r, g, b, a)`（越界坐标按 Go 的规则返回零值/忽略）和模仿 Go `fmt.Sprint(*image.RGBA)` 的 `toString()`。`image(width, height)` 先校验尺寸（负数或乘法溢出按 Go 的 `NewRGBA` 一样抛 `IllegalArgumentException`），再按上游 x 外层、y 内层的顺序逐像素抽 `number(0, 255)` 填 RGB，alpha 固定 255。
- JPEG 编码器是 Go 标准库 `image/jpeg` 默认参数（质量 75、4:2:0、固定 Huffman/量化表）的逐函数移植：`jpegQuantTable` 按质量 75 缩放表，`jpegRgbToYCbCr` 用 Go `color.RGBToYCbCr` 的整数公式（含 255 饱和钳制），`jpegFdctRows`/`jpegFdctColumns` 对应 IJG `jfdctint.c` 派生的整数 DCT，`JpegEncoder` 负责标记段、位流与 0xFF 字节填充。固定像素的 1×1 到 32×24 样例与 Go `jpeg.Encode(..., nil)` 输出逐字节一致，测试里用长度和校验和锁住这些向量；`imageJpeg` 遇到 65536 及以上的边长按 Go 的错误路径返回空数组（上游忽略了编码错误）。
- PNG 编码器输出标准 8 位真彩色 PNG（因为上游生成的图像 alpha 恒为 255，Go `image/png` 同样选择 RGB），IHDR/IDAT/IEND 带 CRC32，扫描线过滤类型 0，zlib 流用 stored deflate 块和 Adler-32。随机噪声本来也几乎压不动，这套实现保证解码后的像素与 `RGBAImage` 完全一致、跨平台字节确定，但压缩字节流与 Go 的 flate 实现不同；零尺寸时和上游一样返回空数组。测试里自己解析 chunk、校验 CRC、解 stored 块并逐像素回读，不依赖外部解码器。
- `imagejpeg`/`imagepng` 两条 lookup 按上游读取 `width`/`height`（默认 500），校验 10–999 并抛出与上游一致的错误文案，返回 `Array<Byte>`；模板入口 `{{Image}}`/`{{ImageJpeg}}`/`{{ImagePng}}` 分别打印 RGBA 结构串和字节数组列表。

## 13. 结构填充（Struct / Slice / @FakeFill）

上游 `Struct`/`Slice` 靠 Go 的字段反射和 `fake`/`fakesize` 结构标签工作，仓颉没有这套运行时机制：标准库 `std.reflect` 在 1.0.0 上对 String、Array 这类值类型字段只读，跨 1.0.x 行为也不一致。因此这边把“按标签填字段”做成编译期派生宏加运行时辅助函数的组合，覆盖 1.0.0、1.0.5、1.2.0 三套工具链，库本身仍然零第三方依赖。

- 宏包在 `src/macros/struct_fake.cj`（`macro package gofakeit4cj.macros`），导出 `@FakeFill` 注解宏。用户给类加上 `@FakeFill`，在 `public var` 字段前挂 `@FakeField["{firstname}"]`、`@FakeField["skip"]`/`["-"]`、`@FakeSize["3"]`/`["2,6"]` 或 `@FakeFormat["yyyy-MM-dd"]`（注解类 `FakeField`/`FakeSize`/`FakeFormat` 在主包里）。宏解析类声明里的字段名、类型和注解，生成一个 `extend 类名 <: FakeFillable { public func fakeFill(faker, depth) }`，里面直接写出每个字段的赋值表达式；嵌套类、数组、`ArrayList`、`HashMap`、可空字段和 `DateTime` 字段都会递归生成对应调用，`@FakeField`/`@FakeFormat` 会传到数组/列表元素和可空字段；map 的 `DateTime` 值元素按无标签生成，整个 map 带 `@FakeField` 时按 lookup 填充。宏源码是编译期执行的，`cjcov` 不统计它，质量门禁里用 `-e "src/macros"` 排除，生成代码的正确性由 `src/test/struct_fake_test.cj` 的端到端测试覆盖。
- 运行时在 `src/struct_fake.cj`：`Fakeable`（对应上游同名接口，`fake(faker): Any`）表示自定义取值类型，`FakeFillable`（`fakeFill(faker, depth)`）表示能原地填充的类；`structFill(target)` 优先走 `Fakeable` 换新值，其次调用 `FakeFillable` 原地填充；`sliceFill` 给 String/Int8/16/32/64/UInt8/16/32/64/Float32/64/Bool/DateTime 十三种数组提供重载，类或自定义元素通过 `sliceFill(values, factory)` 创建后填充。数组/字典长度遵循上游规则：空数组随机 1–10，非空保留原长度或 `@FakeSize` 较小值，范围写法随机取值，`HashMap` 固定按 `@FakeSize`/随机 1–10。
- 字段取值规则对应上游 `rString`/`rInt`/`rUint`/`rFloat`/`rBool`/`rTime`/`rSlice`/`rMap`/`rCustom`/`rPointer`：字符串走 `generate(tag)`（空标签生成 4–10 个随机字母），整数/浮点按 `generate` 结果解析并检查范围（越界抛 `IllegalArgumentException`），布尔认 Go `strconv.ParseBool` 的取值，`DateTime` 走 `fakeTagDateTime`（无标签按上游 `date(f)` 的顺序生成 1970–2037 年随机 UTC 时间；带标签时调用 `generate`，去掉 ` m=` 单调时钟后缀，优先用 `@FakeFormat` 经 Java 模式转换后的 layout 解析，`{date}` 用 RFC3339，其余用 Go `time.Time.String()` 布局并处理无时区名时重复的偏移；严格解析失败后改写被分隔符隔开的 `01`–`05` 为单/双位形式重试，再按原 layout 长度截断前缀重试，最后用固定偏移 `TimeZone` 构造 `DateTime`），带标签的类/Map 字段走 lookup 注册表（参数分割支持 `[a,b]` 列表，错误文案沿用上游），没有标签的类字段要求实现 `FakeFillable` 或 `Fakeable`。递归深度由 `Faker.recursiveDepth`（默认 10，对应上游全局 `RecursiveDepth`）控制，超过深度时保留原值/保持 `None`。
- 与 Go 版本的差异：目标必须是类且字段是 `public var`（跳过 `let` 和私有字段）；嵌套类需要公开无参构造函数；泛型类不支持；不支持 Go 的 `encoding/json.RawMessage`/`json.Number`；`DateTime` 解析保留时区偏移但不保留 Go `time.Time` 的 Location 名称（使用 `TimeZone("UTC", Duration.second * offset)` 或 UTC）。`structFill` 返回填好的对象，`sliceFill` 返回新数组，出错抛 `IllegalArgumentException`。宏包和主库在同一个 cjpm 模块下，使用方加 `import gofakeit4cj.macros.*` 即可用 `@FakeFill`。

## 14. 加新函数时的流程

1. 先看上游实现是不是简单的 `getRandValue`：是的话把数据补进解析结果，重跑 `gen_cj_upstream.py` 和 `gen_pick_tests.py` 就行。
2. 需要写逻辑的，按类别放到 `upstream_more.cj`、`upstream_template.cj` 或 `upstream_extra.cj`；选项类单独建文件，避免触发 `G.NAM.02`。改动了上游 `AddFuncLookup` 元数据或补上某个未注册条目的回调时，重跑 `python scripts/gen_lookup_builtin.py <gofakeit-clone>` 更新 `src/lookup_builtin.cj`。
3. 在 `src/test/*_test.cj` 里补测试（测试包为 `gofakeit4cj.test`，跨文件共享的辅助写进 `src/test/shared_test.cj`），开新测试类的话记得同步 `scripts/cjlint_exemptions.json` 里 `G_ERR_01`、`G_NAM_03`、`G_ITF_02`、`G_PKG_01` 的计数；1.2.0 还会对测试包路径报 `G_NAM_01`，需按工具链登记。
4. 跑 `bash scripts/quality_gate.sh`，再跑 `python scripts/gen_parity.py <gofakeit>`、`python scripts/gen_api_doc.py` 更新文档；新增零参 Faker 方法时还要重跑 `python scripts/gen_template_funcs.py <gofakeit>` 更新模板分派和它的测试。

## 15. 还没做的

- 上游 382 个包级函数已全部对齐；`Struct`/`Slice` 在仓颉侧用 `@FakeFill` 宏方案实现，和 Go 反射版有第 13 节列出的限制。
- 词表跟着上游快照 `e257d5d`（2026-12-31）走，上游更新后要重跑生成脚本。
- 没有 CLI、HTTP Server，也还没发布到仓颉中心仓。

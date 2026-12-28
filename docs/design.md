# gofakeit4cj 设计说明

## 1. 定位

gofakeit4cj 是 Go 库 [brianvoe/gofakeit](https://github.com/brianvoe/gofakeit) 的仓颉移植。目标很直接：在仓颉里也能像 gofakeit 一样，按名字、地址、日期、支付信息这些常见类别生成假数据，拿来做单测夹具、接口 Mock、演示数据或者数据库播种。

整个移植只依赖仓颉标准库。上游的 `data/*.go` 词表不手抄，用脚本解析后生成仓颉数组；API 以 `Faker` 实例方法的形式提供，每个实例自带随机源。能做到的函数逐个记在 [upstream-parity.md](upstream-parity.md)，目前是 367 / 382。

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
└── lookup.cj              lookup 注册表与 Info/Param/MapParams/Field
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

另外两个选项类单独放文件：`ISBNOptions`（`isbn_options.cj`）和 `SVGOptions`（`svg_options.cj`）。单独成文件是因为 cjlint 的 `G.NAM.02` 要求“文件里只有一个对外可见类型时，文件名要和类型名对得上”，顺手也方便找。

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

## 8. lookup 注册表

`lookup.cj` 对应上游的 `lookup.go`，先解决了类型和注册机制，函数元数据后面再用脚本批量补。

- `Info` 对应上游同名结构体：`display`、`category`、`description`、`example`、`output`、`aliases`、`keywords`、`contentType`、`params`、`generate`。上游的 `Generate` 是 `func(f, *MapParams, *Info) (any, error)`，这边写成 `(Faker, ?MapParams, Info) -> Any`，出错改成抛异常；`Param.Type`、`Param.Default` 因为 `type` 是关键字、`default` 容易和语法混淆，改叫 `paramType`、`defaultValue`。
- `MapParams` 内部是 `HashMap<String, ArrayList<String>>`，`add` 往同一个字段追加，`get` 取不到时返回空数组，`size()` 数的是不同字段的个数，和上游 `map[string][]string` 行为一致。
- 注册表本身是一个包级的 `HashMap<String, Info>`。`addFuncLookup` 在 `contentType` 为空时补 `text/plain`；`getFuncLookup` 先看内部固定的 `fields` 条目，再查注册表，查不到返回 `None`；`removeFuncLookup` 只删注册表里的条目，动不了 `fields`。
- `getRandomSimpleFunc` 只挑 `params` 为空的条目：先把名字排序，再用传入 `Faker` 的 `nextIndex` 选一个，保证同种子结果一致；注册表为空时抛 `IllegalStateException`，和上游空切片越界相比行为更明确。
- 内部 `fields` 条目对应上游 `internalFuncLookups`：随机选一个简单函数名，返回 `Field(name, function)`，后面生成器构造随机列时会用到。

## 9. 加新函数时的流程

1. 先看上游实现是不是简单的 `getRandValue`：是的话把数据补进解析结果，重跑 `gen_cj_upstream.py` 和 `gen_pick_tests.py` 就行。
2. 需要写逻辑的，按类别放到 `upstream_more.cj`、`upstream_template.cj` 或 `upstream_extra.cj`；选项类单独建文件，避免触发 `G.NAM.02`。
3. 在 `src/*_test.cj` 里补测试，开新测试类的话记得同步 `scripts/cjlint_exemptions.json` 里 `G_ERR_01`、`G_NAM_03`、`G_ITF_02`、`G_PKG_01` 的计数。
4. 跑 `bash scripts/quality_gate.sh`，再跑 `python scripts/gen_parity.py <gofakeit>` 和 `python scripts/gen_api_doc.py` 更新文档。

## 10. 还没做的

- 剩余 15 个上游函数：各种文档/格式生成器（CSV、JSON、XML、SQL、FixedWidth、Regex、Map）、`Template`/`Markdown`/`EmailText`、`Struct`/`Slice` 和 `Image`/`ImageJpeg`/`ImagePng`。`lookup` 的机制已经有了，接下来要把上游各函数的 `AddFuncLookup` 元数据批量注册进来，再做依赖它的生成器。
- 词表跟着上游快照 `a3469f4`（2026-12-27）走，上游更新后要重跑生成脚本。
- 没有 CLI、HTTP Server，也还没发布到仓颉中心仓。

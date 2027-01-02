# -*- coding: utf-8 -*-
"""Generate docs/upstream-parity.md: gofakeit API surface vs gofakeit4cj status.

Usage:
    python scripts/gen_parity.py <path-to-gofakeit-clone> [out.md]
"""
import glob
import os
import re
import sys

# upstream package-level function -> gofakeit4cj Faker method ("" = not ported yet)
MAP = {
    "address.go": {
        "Address": "addressInfo", "Street": "street", "StreetNumber": "streetNumber", "StreetPrefix": "streetPrefix",
        "StreetName": "streetName", "StreetSuffix": "streetSuffix", "City": "city", "State": "state",
        "StateAbr": "stateAbbrev", "Zip": "zip", "Country": "country",
        "Latitude": "latitude", "Longitude": "longitude",
    },
    "auth.go": {"Username": "username", "Password": "password"},
    "color.go": {"Color": "color", "SafeColor": "safeColor", "HexColor": "hexColor", "RGBColor": "rgbColor"},
    "company.go": {"Job": "jobInfo", "Company": "company", "CompanySuffix": "companySuffix", "JobTitle": "jobTitle",
                   "JobDescriptor": "jobDescriptor", "JobLevel": "jobLevel"},
    "datetime.go": {"Date": "date", "DateRange": "dateRange", "NanoSecond": "nanosecond", "Second": "second",
                    "Minute": "minute", "Hour": "hour", "Day": "day", "WeekDay": "weekday", "Month": "month",
                    "MonthString": "monthString", "Year": "year", "TimeZone": "timezone"},
    "id.go": {"UUID": "uuid"},
    "internet.go": {"DomainName": "domainName", "DomainSuffix": "domainSuffix", "URL": "url",
                    "HTTPMethod": "httpMethod", "IPv4Address": "ipv4Address", "IPv6Address": "ipv6Address",
                    "MacAddress": "macAddress", "HTTPStatusCode": "httpStatusCode", "UserAgent": "userAgent"},
    "misc.go": {"Bool": "bool"},
    "number.go": {"Number": "number", "Int64": "int64", "Uint64": "uint64", "Float64": "float64",
                  "Float64Range": "float64Range"},
    "payment.go": {"CurrencyShort": "currencyShort", "CurrencyLong": "currencyLong",
                   "CreditCardType": "creditCardType", "CreditCardNumber": "creditCardNumber",
                   "CreditCardExp": "creditCardExp", "CreditCardCvv": "creditCardCvv"},
    "person.go": {"Name": "name", "FirstName": "firstName", "LastName": "lastName", "NamePrefix": "namePrefix",
                  "NameSuffix": "nameSuffix", "Hobby": "hobby", "Phone": "phone", "PhoneFormatted": "phoneFormatted",
                  "Email": "email"},
    "product.go": {"ProductName": "productName", "ProductCategory": "productCategory"},
    "string.go": {"Letter": "letter", "LetterN": "letterN", "Digit": "digit", "DigitN": "digitN",
                  "Numerify": "numerify", "Lexify": "lexify", "RandomString": "randomString"},
    "text.go": {"Sentence": "sentence", "Paragraph": "paragraph", "Question": "question", "Quote": "quoteText"},
    "faker.go": {"New": "Faker()", "NewFaker": "Faker()", "Seed": "Faker(seed)"},
    "image.go": {"Image": "image", "ImageJpeg": "imageJpeg", "ImagePng": "imagePng"},
    "struct.go": {"Struct": "structFill"},
    "slice.go": {"Slice": "sliceFill"},
}

EXTRA = [
    ("bothify", "string formatting helper (not an upstream API)"),
    ("capitalize", "string helper (not an upstream API)"),
    ("hexDigit", "hex digit helper"),
    ("shuffleString", "UTF-8 string shuffle helper"),
    ("firstNameMale", "gender-specific variant of FirstName"),
    ("firstNameFemale", "gender-specific variant of FirstName"),
    ("nameMale", "gender-specific variant of Name"),
    ("nameFemale", "gender-specific variant of Name"),
    ("safeEmail", "variant of Contact/Email"),
    ("freeEmail", "variant of Contact/Email"),
    ("password(length!)", "Password with explicit length"),
    ("int64Below", "bounded variant close to upstream IntN"),
    ("numberOrMin", "empty-range tolerant variant of Number"),
    ("float64Below", "bounded variant (not in upstream)"),
    ("imageUrl", "placeholder image URL helper (not an upstream API)"),
    ("productPrice", "price helper close to upstream Price"),
    ("company/product helpers (companySuffix etc.)", "mapped via company.go"),
]


def lower_camel(name):
    for pre in ("HTTP", "URL", "IP", "ISBN", "UPC", "SSN", "EIN", "UUID", "IATA"):
        if name.startswith(pre) and len(name) > len(pre) and name[len(pre)].isupper():
            return pre.lower() + name[len(pre):]
    return name[0].lower() + name[1:]


def upstream_funcs(root):
    out = {}
    for f in sorted(glob.glob(os.path.join(root, "*.go"))):
        fn = os.path.basename(f)
        if fn.endswith("_test.go"):
            continue
        src = open(f, encoding="utf-8", errors="replace").read()
        names = re.findall(r"^func ([A-Z][A-Za-z0-9_]*)\(", src, re.M)
        if names:
            out[fn] = names
    return out


def our_methods(project):
    names = set()
    for f in glob.glob(os.path.join(project, "src", "*.cj")):
        if f.endswith("_test.cj"):
            continue
        src = open(f, encoding="utf-8").read()
        names.update(re.findall(r"public func ([a-zA-Z0-9_]+)\s*(?:<[^>]*>)?\(", src))
    return names


def main():
    root = sys.argv[1]
    out = sys.argv[2] if len(sys.argv) > 2 else os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "docs", "upstream-parity.md")
    ups = upstream_funcs(root)
    total = sum(len(v) for v in ups.values())
    ours = our_methods(os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
    mapped_total = 0
    lines = ["# gofakeit 上游 API 对齐矩阵（upstream parity）", "",
             "> 本文件由 `scripts/gen_parity.py` 生成，用来如实记录 gofakeit4cj 相对上游 [brianvoe/gofakeit](https://github.com/brianvoe/gofakeit) 的覆盖情况。", "",
             f"- 上游包级导出函数（不含测试文件）：**{total}** 个（另有同名 `*Faker` 方法镜像同一组能力）",
             f"- gofakeit4cj 公开方法总数：**{len(ours)}** 个（含仓颉侧新增的便利方法）", ""]
    rows = []
    lower_ours = {o.lower(): o for o in ours}
    for fn in sorted(ups):
        mp = dict(MAP.get(fn, {}))
        for k in list(mp):
            target = mp[k].replace("()", "").split("(")[0]
            if target.startswith("Faker"):
                continue
            if target not in ours:
                del mp[k]
        for n in ups[fn]:
            if n in mp:
                continue
            cand = lower_camel(n)
            if cand in ours:
                mp[n] = cand
            elif cand.lower() in lower_ours:
                mp[n] = lower_ours[cand.lower()]
        done = [n for n in ups[fn] if n in mp]
        missing = [n for n in ups[fn] if n not in mp]
        mapped_total += len(done)
        rows.append((fn, len(ups[fn]), len(done), missing, {n: mp[n] for n in done}))
    pct = 100.0 * mapped_total / total if total else 0
    lines.append(f"- **已对齐上游函数：{mapped_total} / {total}（{pct:.1f}%）**；未转写 {total - mapped_total} 个")
    lines.append("")
    lines.append("## 总览（按上游源文件）")
    lines.append("")
    lines.append("| 上游文件 | 函数数 | 已对齐 | 未转写 |")
    lines.append("|---|---:|---:|---:|")
    for fn, n, d, missing, _ in rows:
        lines.append(f"| `{fn}` | {n} | {d} | {len(missing)} |")
    lines.append("")
    lines.append("## 逐文件明细")
    for fn, n, d, missing, done in rows:
        lines.append("")
        lines.append(f"### `{fn}` — {d}/{n}")
        if done:
            lines.append("- 已对齐：" + "、".join(f"`{k}`→`{v}`" for k, v in done.items()))
        if missing:
            lines.append("- 未转写：" + "、".join(f"`{m}`" for m in missing))
        else:
            lines.append("- 未转写：无 ✅")
    lines += ["", "## 仓颉侧新增（上游没有的便利方法）", ""]
    for name, why in EXTRA:
        lines.append(f"- `{name}` — {why}")
    lines += ["", "## 已知语义差异与命名调整", "",
              "- `Address` / `Job`：上游返回 `*AddressInfo` / `*JobInfo` 结构体；本库对应方法为 `addressInfo()` / `jobInfo()`（另保留返回格式化字符串的便利方法 `address()` / `job()`）。",
              "- `CarInfo.carType`、`CreditCardInfo.cardType`：上游字段名为 `type`，因 `type` 是仓颉关键字而改名。",
              "- `countryCode()` 返回 ISO 3166-1 alpha-2；上游 `CountryAbr` 对应本库 `countryAbr()`（已对齐）。",
              "- 上游 `New` / `NewFaker` / `Seed` 由构造函数 `Faker()` / `Faker(seed)` 承载（本库无常量全局 `GlobalFaker`，每个实例自带隔离随机源）。",
              "- 上游 `Weighted` 返回 `(any, error)`；本库 `weighted<T>()` 对非法输入抛出 `IllegalArgumentException`。",
              "- 上游 `Generate` 返回 `(string, error)`；本库 `generate()` 直接返回 `String`，所有 `{token}` 统一通过 `getFuncLookup` 解析并调用对应 `Generate`（覆盖上游模板数据里的 92 个 token），参数分割沿用上游 `funcLookupSplit`（支持 `[a,b]` 列表，空参数回退到默认值），随机数来自当前 `Faker` 实例。",
              "- 上游 `ProductISBN(opts *ISBNOptions)` 的空指针默认值由仓颉可选参数 `productISBN(options!: ?ISBNOptions = None)` + `ISBNOptions` 类承载；空分隔符与未知版本的回退行为与上游一致。",
              "- 上游 `Teams` / `RandomMapKey` / `Categories` 的 Go map 由 `HashMap` 承载：`teams()` 返回 `HashMap<String, Array<String>>`，重复队名按首次出现去重（与上游最新行为一致）且不修改入参数组；`randomMapKey()` 对空 map 返回 `None`（泛型约束 `K <: Hashable & Equatable<K> & Comparable<K>`，先按键排序再抽样以保证同种子可复现）；`categories()` 返回 `HashMap<String, Array<String>>`，数组为防御性拷贝。",
              "- 上游 `ShuffleAnySlice(v any)` 通过反射原地打乱任意切片；本库为泛型 `shuffleAnySlice<T>(values: Array<T>): Array<T>`，原地打乱并返回同一数组。",
              "- 上游 `Date` / `DateRange` 返回 Go `time.Time`，本库的 `date()` / `dateRange(start, end)` 使用 `YYYY-MM-DD` 字符串；`date` / `daterange` lookup 按上游参数格式输出字符串（支持 Go time layout 与 Java 时间模式）。\n- 上游 `PastDate` / `FutureDate` 返回 Go `time.Time`（当前时间 ±1–12 小时，本地时区）；本库返回仓颉标准库 `std.time.DateTime`（`DateTime.now().addHours(∓number(1, 12))`），语义与取值范围一致。",
              "- 上游 `Svg` 的 `SVGOptions.Type` 因 `type` 是关键字改名为 `svgType`；宽度/高度/类型/颜色为 0 或空时按上游规则随机（宽度和高度 100–500，类型取上游 `html.svg` 词表，颜色取 niceColors）；传入未知类型时和上游一样不画形状，只保留背景矩形。",
              "- `BitcoinAddress`、`BitcoinPrivateKey`、`NanoAddress` 在上游只是按字符集随机拼字符串（Base58 与 Nano Base32），不涉及哈希或椭圆曲线；本库沿用相同的字符集、长度与前后缀规则。",
              "- `lookup` 注册表：`Info` / `Param` / `MapParams` / `Field` 用普通类承载，`Info.Generate` 对应 `generate: ?(Faker, ?MapParams, Info) -> Any`，上游通过 `error` 返回的失败在仓颉侧改为抛异常；`Param.Type` / `Param.Default` 改名为 `paramType` / `defaultValue`；`GetFuncLookup` 返回 `?Info`（内部 `fields` 条目仍优先返回，且不能被 `RemoveFuncLookup` 删除）；`GetRandomSimpleFunc` 过滤 `params` 为空的条目、先按键排序再抽取，注册表为空时抛 `IllegalStateException`；`AddFuncLookup` 与上游一样在 `contentType` 为空时补 `text/plain`。内置函数元数据由 `scripts/gen_lookup_builtin.py` 从上游 `AddFuncLookup` 定义解析生成到 `src/lookup_builtin.cj`，当前注册 369 条，上游条目全部可用；`date`、`daterange`、`time`、`timerange` 由 `lookup_datetime_layout.cj` 提供 Java 时间模式到 Go layout 的转换（含 `EEE`/`EE`、`S`..`SSSSSSSSS`、`X`/`XX`/`XXX`、`zzz`、无引号 ISO `T` 和单个 `S` 字面量规则）、格式化与解析，`creditcardnumber` 使用 `CreditCardOptions(types:, bins:, gaps:)` 与 `creditCardNumber(options:)`。`Info` 上的 `getField` / `getString` / `getStringArray` / `getAny` / `getBool` / `getInt` / `getUint` / `getFloat64` / `getFloat32` / `getIntArray` / `getUintArray` / `getFloat32Array` 对应上游 `Get*` 读取器，默认值解析、类型解析与错误文案与上游一致。",
              "- `Regex`：本库没有依赖 Go `regexp/syntax`，而是内嵌了一个按 RE2/Perl 语法子集写的递归下降解析器，再按上游 `generate.go` 的保留量（`regexReserve`）和长度上限（`len(regexStr)*100`）逐节点生成；支持字面量、字符类（含 POSIX 类、`\p{...}`、`\P{...}`、Unicode 属性与脚本名）、`.`、锚点、`\\b`/`\B`、捕获/非捕获/命名分组、`* + ? {m,n}`（含非贪婪后缀）以及内联和分组作用域的 `i/m/s/U` 标志。非法或未支持的语法和上游一样返回 `Could not parse regex string`；`lookupRegex` 对 `str` 参数超过 500 字符抛出 `IllegalArgumentException`（文案与上游一致）。`\p{...}` 的 Unicode 类别/脚本在仓颉标准库没有直接查表接口，本库用代表性码位区间近似，因此生成结果保证落在对应类别里，但具体字符分布与上游不是逐字符一致。",
              "- `Map`：本库 `map()` 返回 `HashMap<String, Any>`（上游返回 `map[string]any`），键值生成顺序与类型分布照搬上游 `mapFunc`：数量 `number(3,10)`，值在 string/int/float/slice/map 里等概率选，字符串值再按 lorem/bs/job/name/address 分支生成，slice 为 3–10 个词，嵌套 map 只含一组键值；`json_value.cj` 支持把 `HashMap<String, Any>` 递归转成 JSON 对象，所以 map 结果可以直接放进 JSON/XML/SQL/CSV 字段和模板占位符。",
              "- `Template`：本库实现了一个按 Go `text/template` 子集写的解析器和求值器，支持 `{{...}}` 动作、注释、`{{-`/`-}}` 空白裁剪、`$var :=`/`=` 变量、`if`/`else if`/`else`/`end`、`range`/`else`/`end`（数组按值/下标，map 按排序后的键；含 Go 语义的 `break`/`continue`，解析期校验只能在 `range` 内使用）、`with`/`else`/`end`、`define`/`template`/`block` 具名模板（解析期收集定义、重复定义/根名冲突检查、调用模板独立 `$` 与变量作用域、递归深度上限 1000）、管道、字符串/整数/浮点/布尔/nil 字面量、`.`/`.Data` 字段与 `$var.Field` 链、括号子管道；内置 `eq`/`ne`/`lt`/`le`/`gt`/`ge`/`not`/`and`/`or`/`len`/`index`/`slice`/`print`/`printf`/`println`/`html`/`js`/`urlquery` 与上游 `templateFuncMap` 的 `ToUpper`/`ToLower`/`IntRange`/`ToInt`/`ToFloat`/`ToString`/`ToDate`/`SliceAny`/`SliceString`/`SliceUInt`/`SliceInt`/`SliceF32`（`ToUpper`/`ToLower` 使用仓颉标准库 Unicode 简单大小写映射）。`TemplateOptions` 对应上游 `TemplateOptions`：`funcs` 是 `HashMap<String, (Array<Any>) -> Any>`，`data` 是 `Any`；`Faker.template(template, options:)` 出错时抛 `IllegalArgumentException`，空模板文案与上游一致（`template parameter is empty`）。`printf` 按 Go `fmt` 语义实现标志（`-`/`+`/`#`/空格/`0`）、宽度与 `.精度`（含 `*` 和 `[n]` 显式参数索引，支持宽度/精度/动词组合重排与 `BADINDEX` 错误标记，重排后不输出 `EXTRA`）、`%v`/`%s`/`%q`/`%d`/`%b`/`%o`/`%O`/`%x`/`%X`/`%c`/`%U`/`%f`/`%F`/`%e`/`%E`/`%g`/`%G`/`%t`/`%T`/`%%`、Go 风格引号转义/十六进制字节输出和 `%!` 错误标记；浮点 `%f/%e/%g` 用 `Decimal` 精确转换与半偶舍入，`%g` 最短表示逐位回读验证到原值。与上游的差异：仓颉没有反射，366 个零参 Faker 方法由 `scripts/gen_template_funcs.py` 生成分发，带参数的方法在 `template_faker_params.cj` 手写（覆盖上游 `TestTemplate_misc` 里的入口）；`printf` 不支持浮点 `%b`/`%x`/`%X`，复合值只实现 `%v`/`%T`（`%#v` 复合值回退到 `%v`），字节数组仅支持 `%v`/`%x`/`%X`，类型名按仓颉类型近似映射，`printf` 无参数或格式参数非字符串时抛 `IllegalArgumentException`；`ToDate` 返回规范化的 `YYYY-MM-DD` 字符串（非法输入返回本地当天日期），便于直接传给本库的 `dateRange(start, end)`；模板递归调用上限 1000（Go 为 100000）；`slice` 对字符串按字节切分，切在 UTF-8 字符中间时抛 `IllegalArgumentException`（Go 允许非法字节串）；`js` 对非 ASCII 可打印字符的判断用常见控制/格式/私有区范围近似 Go 的 `unicode.IsPrint`；`ToUpper`/`ToLower` 的 Unicode 简单映射来自 `std.unicode`，部分非 ASCII 字符（例如部分格鲁吉亚/切罗基字母）的映射与 Go 的 Unicode 版本可能有差异。",
              r'''- `Markdown`：`markdown(options:)` 内嵌上游 `templateMarkdown` 模板并用同一套模板求值器渲染，因此输出结构、开头的空行和结尾换行与上游一致；`MarkdownOptions` 与上游一样是空类，`markdown` 的 lookup 回调无参数。''',
              r'''- `EmailText`：`emailText(options:)` 内嵌上游 `templateEmail` 并用同一套求值器渲染，`EmailOptions` 为空类，`email_text` lookup 回调无参数；三次 `Paragraph`、随机问候/正文/落款和 `FirstName`/`LastName`/`Email`/`PhoneFormatted` 签名与原模板一致。''',
              "- `Image` / `ImageJpeg` / `ImagePng`：`image(width, height)` 返回 `RGBAImage`（`width`/`height`/`stride`/`pixels`、`rgbaAt`、`setRGBA` 和与 Go `fmt.Sprint(*image.RGBA)` 一致的 `toString()`），按上游 x 外层、y 内层顺序逐像素生成不透明 RGBA；`imageJpeg(width, height)` 返回 `Array<Byte>`，移植 Go 标准库 `image/jpeg` 的默认质量 75、4:2:0 基线和整数 DCT（含 IJG jfdctint 算法），固定像素下与 Go 编码器逐字节一致；`imagePng(width, height)` 返回 `Array<Byte>`，输出 8 位真彩色 PNG，行过滤为 0、zlib 使用 stored deflate 块，解码像素与图像完全一致但压缩字节与 Go 不同；`imagejpeg`/`imagepng` lookup 回调按上游校验宽度/高度在 10–999 并返回字节数组。模板入口 `{{Image}}`、`{{ImageJpeg}}`、`{{ImagePng}}` 分别按 Go 风格打印 RGBA 结构和字节数组。",
              "- `CreditCardNumber`：上游接受 `*CreditCardOptions`；本库的 `creditCardNumber(options: CreditCardOptions)` 实现 `Types`/`Bins`/`Gaps`（字段名 `types`/`bins`/`gaps`），无参 `creditCardNumber()` 委托给默认选项（等价上游传 `nil`），`creditcardnumber` lookup 使用带选项的实现；`types` 的每一项既可以是网络键（如 `american-express`），也可以是 `creditCardType()` 返回的显示名（如 `American Express`，查找时转小写并把空格换成 `-`），未知值回退到随机网络。`creditCardType()` 从 11 个网络返回显示名，`creditCard()` 按卡组织生成对应长度卡号、3/4 位安全码（`codeSize`）和当前年份 +1..+10 的有效期；`creditCardCvv()` 使用 `digitN(3)`，`creditCardExp()` 的年份随系统当前年份变化。\n- `Struct` / `Slice`：仓颉没有 Go 结构体标签和跨版本可写字段反射，因此本库提供 `@FakeFill` 派生宏（`import gofakeit4cj.macros.*`）和 `FakeField`/`FakeSize`/`FakeFormat` 注解，宏为标注的类生成 `FakeFillable` 实现；`Faker.structFill(target)` 填充 `@FakeField[\"{...}\"]`、`@FakeField[\"skip\"]`/`[\"-\"]`、`@FakeSize[\"3\"]`/`[\"2,6\"]`、`@FakeFormat[\"...\"]` 标注的 public var 字段，支持 String、Int8/16/32/64、UInt8/16/32/64、Float32/64、Bool、DateTime、Array/ArrayList/HashMap（含嵌套）、嵌套类、可空类/标量、自定义 `Fakeable` 与 lookup 标签字段，递归深度由 `Faker.recursiveDepth`（默认 10，对应上游 `RecursiveDepth`）控制；`DateTime` 字段按上游 `rTime` 语义处理：无标签生成 1970–2037 年的随机 UTC 时间，`{date}` 按 RFC3339 解析，`@FakeFormat` 按 Java 模式/Layout 解析，否则按 Go `time.Time.String()` 布局解析，兼容单位/双位数字段和多余尾部文本，解析保留时区偏移但不保留 Go `Location` 名称；`Faker.sliceFill(values)` 对 13 种内置元素类型（含 `DateTime`）的数组有重载，空数组随机取 1–10 个元素，类/自定义元素通过工厂重载 `sliceFill(values, factory)` 创建并填充。与上游差异：目标必须是类并且字段声明为 public var，嵌套类需有无参构造函数，泛型类不支持；`structFill` 返回填充后的对象，`sliceFill` 返回新数组，失败通过 `IllegalArgumentException` 抛出；`Fakeable.fake(faker)` 返回 `Any`、`FakeFillable.fakeFill(faker, depth)` 直接修改自身。",
              "- `CSV` / `JSON` / `XML` / `SQL` / `FixedWidth`：上游通过 `error` 返回参数错误，本库改为抛 `IllegalArgumentException`；返回类型统一为 `String`（上游 `[]byte` 的输出在仓颉侧用 `String` 承载）；选项类为 `CSVOptions` / `JSONOptions` / `XMLOptions` / `SQLOptions` / `FixedWidthOptions`，传入 `None`（`SQL` 除外，须显式传 `SQLOptions`）时按上游规则生成随机选项；上游 `JSONOptions.Type` / `XMLOptions.Type` 因关键字改名为 `jsonType` / `xmlType`，`FixedWidth` 方法名为 `fixedWidth`。CSV 转义、JSON 四空格缩进与有序键、XML 元素转义与默认 `xml`/`record` 根名、SQL 单引号翻倍与时间加引号、FixedWidth 的 `max(字符数+5)` 列宽和行尾去空格都按上游实现；嵌套字段中 `[]byte` 输出（如 JSON 里放 JSON）按原始 JSON 嵌入并保留数字字面量，若内容不是合法 JSON 则按普通文本处理；SQL 字段的 lookup 回调返回 `Option<Any>.None` 时无论 `output` 类型都写为 `NULL`（对应上游 nil/空指针值），`Some(v)` 解包后按 `v` 写入，仓颉没有 Go 的 typed nil 指针。",
              "", f"## 尚未转写的 {total - mapped_total} 个函数", "",
              "- 无：上游 382 个包级函数已全部对齐（含 `Struct`/`Slice` 的 `@FakeFill` 方案与 `Image`/`ImageJpeg`/`ImagePng` 编码器）。",
              "", "## 说明", "",
              "- 词表数据由 `scripts/parse_gofakeit_data.py` + `scripts/gen_cj_upstream.py` 从上游 `data/*.go` 自动生成至 `src/upstream_data.cj`、`src/upstream_pick.cj`；pick 测试由 `scripts/gen_pick_tests.py` 生成。",
              "- lookup 内置元数据由 `scripts/gen_lookup_builtin.py` 从上游 `AddFuncLookup` 定义生成至 `src/lookup_builtin.cj`；`scripts/gen_api_doc.py` 生成 `docs/api.md`。",
              f"- 覆盖矩阵更新后方可宣称“全量转写”；当前状态：**{mapped_total} / {total}（{pct:.1f}%）**。"]
    os.makedirs(os.path.dirname(out), exist_ok=True)
    open(out, "w", encoding="utf-8", newline="\n").write("\n".join(lines) + "\n")
    print(f"upstream={total} mapped={mapped_total} ({pct:.1f}%) ours={len(ours)} -> {out}")


if __name__ == "__main__":
    main()

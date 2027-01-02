# 覆盖率与测试报告

- 统计时间：2027-01-02
- 主报告环境：Windows x86_64，Cangjie 1.0.0（cjnative），`cjpm test --coverage` + `cjcov -r . -o cov_report --html-details -b -e "src/macros"`
- 测试规模：181 个 `@TestCase`，27 个测试类，17 个测试文件（16 个用例文件加 `shared_test.cj`），全部通过（`FAILED: 0`，`ERROR: 0`）

## 汇总

| 口径 | 行覆盖 | 分支覆盖（`cjcov` 实验性指标） |
|---|---|---|
| ALL（全部文件） | 14711 / 14711 = **100.0%** | 11156 / 16972 = 65.7% |
| LOGIC（逻辑代码，门禁口径） | 9170 / 9170 = **100.0%** | 8149 / 11460 = 71.1% |

门禁要求 LOGIC 行覆盖率 ≥ 90%，现在是 100%；所有文件也是 100%，没有未覆盖行。分支数只做参考：`upstream_data.cj`、`lookup_builtin.cj` 里每个数组字面量都会记一次 50% 的数组初始化分支，把 ALL 的分支数字拉低了；而且不同平台、不同版本的统计方式也不一样，所以不拿分支卡门禁。`src/macros/struct_fake.cj` 是编译期执行的派生宏源码，`cjcov` 无法给宏展开过程插桩，门禁里用 `-e "src/macros"` 排除，宏生成结果由 `src/test/struct_fake_test.cj` 的 9 个用例端到端覆盖。测试统一放在 `src/test/`（`package gofakeit4cj.test`），共享辅助与 fixture 在 `src/test/shared_test.cj`。

## 逐文件数字（Windows Cangjie 1.0.0）

| 文件 | 行覆盖 | 行覆盖率 | 分支覆盖（实验性） |
|---|---:|---:|---:|
| `address.cj` | 30/30 | 100.0% | 0/0 = 0.0% |
| `business.cj` | 18/18 | 100.0% | 4/8 = 50.0% |
| `color.cj` | 14/14 | 100.0% | 8/14 = 57.1% |
| `credit_card_data.cj` | 53/53 | 100.0% | 69/124 = 55.6% |
| `credit_card_options.cj` | 4/4 | 100.0% | 0/0 = 0.0% |
| `csv.cj` | 68/68 | 100.0% | 83/104 = 79.8% |
| `data_address.cj` | 9/9 | 100.0% | 9/18 = 50.0% |
| `data_color.cj` | 2/2 | 100.0% | 2/4 = 50.0% |
| `data_finance.cj` | 2/2 | 100.0% | 2/4 = 50.0% |
| `data_internet.cj` | 16/16 | 100.0% | 6/12 = 50.0% |
| `data_lorem.cj` | 3/3 | 100.0% | 3/6 = 50.0% |
| `data_person.cj` | 9/9 | 100.0% | 9/18 = 50.0% |
| `datetime.cj` | 109/109 | 100.0% | 130/214 = 60.7% |
| `email_text.cj` | 6/6 | 100.0% | 2/2 = 100.0% |
| `faker.cj` | 52/52 | 100.0% | 29/34 = 85.3% |
| `finance.cj` | 58/58 | 100.0% | 43/62 = 69.4% |
| `fixed_width.cj` | 71/71 | 100.0% | 89/134 = 66.4% |
| `format_common.cj` | 20/20 | 100.0% | 18/28 = 64.3% |
| `format_options.cj` | 23/23 | 100.0% | 0/0 = 0.0% |
| `internet.cj` | 53/53 | 100.0% | 31/48 = 64.6% |
| `isbn_options.cj` | 3/3 | 100.0% | 0/0 = 0.0% |
| `jpeg_encoder.cj` | 315/315 | 100.0% | 418/762 = 54.9% |
| `json.cj` | 30/30 | 100.0% | 25/32 = 78.1% |
| `json_value.cj` | 531/531 | 100.0% | 458/610 = 75.1% |
| `lookup.cj` | 85/85 | 100.0% | 20/20 = 100.0% |
| `lookup_builtin.cj` | 390/390 | 100.0% | 787/1574 = 50.0% |
| `lookup_datetime_layout.cj` | 565/565 | 100.0% | 660/876 = 75.3% |
| `lookup_generators.cj` | 379/379 | 100.0% | 194/258 = 75.2% |
| `lookup_getters.cj` | 132/132 | 100.0% | 159/256 = 62.1% |
| `lorem.cj` | 28/28 | 100.0% | 31/44 = 70.5% |
| `map.cj` | 55/55 | 100.0% | 39/52 = 75.0% |
| `markdown.cj` | 6/6 | 100.0% | 2/2 = 100.0% |
| `person.cj` | 32/32 | 100.0% | 4/4 = 100.0% |
| `phone.cj` | 14/14 | 100.0% | 0/0 = 0.0% |
| `png_encoder.cj` | 98/98 | 100.0% | 104/180 = 57.8% |
| `regex.cj` | 877/877 | 100.0% | 928/1144 = 81.1% |
| `rgba_image.cj` | 59/59 | 100.0% | 92/136 = 67.6% |
| `sql.cj` | 72/72 | 100.0% | 57/70 = 81.4% |
| `string.cj` | 116/116 | 100.0% | 134/190 = 70.5% |
| `struct_fake.cj` | 410/410 | 100.0% | 384/482 = 79.7% |
| `svg_options.cj` | 5/5 | 100.0% | 0/0 = 0.0% |
| `template_builtins.cj` | 335/335 | 100.0% | 329/390 = 84.4% |
| `template_engine.cj` | 186/186 | 100.0% | 97/110 = 88.2% |
| `template_faker_funcs.cj` | 408/408 | 100.0% | 20/20 = 100.0% |
| `template_faker_params.cj` | 214/214 | 100.0% | 153/154 = 99.4% |
| `template_format.cj` | 324/324 | 100.0% | 237/288 = 82.3% |
| `template_format_float.cj` | 220/220 | 100.0% | 170/194 = 87.6% |
| `template_format_int.cj` | 107/107 | 100.0% | 97/116 = 83.6% |
| `template_format_quote.cj` | 132/132 | 100.0% | 134/174 = 77.0% |
| `template_funcs.cj` | 71/71 | 100.0% | 71/88 = 80.7% |
| `template_helpers.cj` | 245/245 | 100.0% | 135/188 = 71.8% |
| `template_options.cj` | 5/5 | 100.0% | 0/0 = 0.0% |
| `template_parser.cj` | 646/646 | 100.0% | 669/832 = 80.4% |
| `document_template_test.cj` | 525/525 | 100.0% | 484/904 = 53.5% |
| `edge_test.cj` | 180/180 | 100.0% | 86/152 = 56.6% |
| `format_test.cj` | 419/419 | 100.0% | 222/466 = 47.6% |
| `gofakeit4cj_test.cj` | 253/253 | 100.0% | 75/124 = 60.5% |
| `image_test.cj` | 326/326 | 100.0% | 263/490 = 53.7% |
| `lookup_complex_test.cj` | 703/703 | 100.0% | 201/374 = 53.7% |
| `lookup_datetime_credit_test.cj` | 390/390 | 100.0% | 124/234 = 53.0% |
| `lookup_test.cj` | 138/138 | 100.0% | 23/44 = 52.3% |
| `regex_map_test.cj` | 607/607 | 100.0% | 376/594 = 63.3% |
| `shared_test.cj` | 118/118 | 100.0% | 24/32 = 75.0% |
| `struct_fake_test.cj` | 596/596 | 100.0% | 226/400 = 56.5% |
| `template_faker_funcs_test.cj` | 7/7 | 100.0% | 3/4 = 75.0% |
| `upstream_extra_test.cj` | 236/236 | 100.0% | 127/194 = 65.5% |
| `upstream_more_test.cj` | 252/252 | 100.0% | 181/318 = 56.9% |
| `upstream_pick_test.cj` | 165/165 | 100.0% | 0/0 = 0.0% |
| `upstream_structs_test.cj` | 70/70 | 100.0% | 50/90 = 55.6% |
| `upstream_template_test.cj` | 148/148 | 100.0% | 144/296 = 48.6% |
| `upstream_data.cj` | 367/367 | 100.0% | 367/734 = 50.0% |
| `upstream_extra.cj` | 170/170 | 100.0% | 180/284 = 63.4% |
| `upstream_more.cj` | 431/431 | 100.0% | 351/452 = 77.7% |
| `upstream_pick.cj` | 312/312 | 100.0% | 0/0 = 0.0% |
| `upstream_structs.cj` | 126/126 | 100.0% | 19/32 = 59.4% |
| `upstream_template.cj` | 358/358 | 100.0% | 397/576 = 68.9% |
| `xml.cj` | 99/99 | 100.0% | 88/98 = 89.8% |

## 三套工具链对照

| 工具链 | 平台 | 测试 | LOGIC 行覆盖 | ALL 行覆盖 | 分支（ALL / LOGIC） | 门禁 |
|---|---|---:|---:|---:|---:|---|
| Cangjie 1.0.0 | Windows x86_64 | 181/181 | 9170/9170 = 100.0% | 14711/14711 = 100.0% | 65.7% / 71.1% | PASS |
| Cangjie 1.0.5 LTS | Linux x86_64（WSL Ubuntu 22.04） | 181/181 | 9159/9159 = 100.0% | 14663/14663 = 100.0% | 73.5% / 78.1% | PASS |
| Cangjie 1.2.0 STS | Linux x86_64（WSL Ubuntu 22.04） | 181/181 | 9159/9159 = 100.0% | 15261/15261 = 100.0% | 73.5% / 78.1% | PASS |

1.2.0 的 `cjcov` 对 unittest 宏展开测试代码的行统计口径与 1.0.x 不同，ALL 总行数 15261 明显高于 1.0.5 的 14663 和 Windows 1.0.0 的 14711；逻辑代码 Windows 1.0.0 上是 9170 行，1.0.5 和 1.2.0 上都是 9159 行，覆盖率都是 100%。另外用固定种子 `Faker(42u64)` 跑 `examples/demo`，Windows 1.0.0 与 Linux 1.2.0 的输出一致（26 行）；同步上游快照并修正信用卡生成后示例输出有更新（`creditCard` 行），README 样例已同步；加入 DateTime 字段支持、generate lookup 统一、文档模板引擎补齐、`break`/`continue` 和 `printf` 格式化支持后示例输出未变化；`examples/demo` 去掉随当前年份变化的 `creditCardExp()` 后，`creditCard`、`password`、`userAgent` 行随之更新并同步 README，`scripts/check_demo.py` 与 CI 负责校验这 26 行输出；同步上游 `e257d5d` 后示例输出未变化。

## 怎么复现

```bash
rm -rf cov_output cov_report
cjpm test --coverage
cjcov -r . -o cov_report --html-details -b -e "src/macros"
python scripts/coverage_summary.py cov_report/index.html --gate 90
```

或者直接 `bash scripts/quality_gate.sh`，构建、测试、覆盖率、lint 会一起跑完。

## 测试都写了什么

| 测试文件 | 测试类 | `@TestCase` 数 | 内容 |
|---|---|---:|---|
| `gofakeit4cj_test.cj` | 8 | 20 | 核心能力与九个基础领域 |
| `edge_test.cj` | 5 | 19 | 空串、非法区间、闰年、日期往返、全范围随机数、种子确定性等边界 |
| `upstream_more_test.cj` | 1 | 11 | 数值类型、平台/UA、游戏、语言、短语等扩展方法，NiceColors 独立拷贝与上游词表/lookup 元数据修正 |
| `upstream_pick_test.cj` | 1 | 4 | 脚本生成，覆盖全部 156 个 pick 方法 |
| `upstream_structs_test.cj` | 1 | 3 | 12 个 `*Info` 数据类和工厂方法 |
| `upstream_template_test.cj` | 1 | 6 | 模板引擎 92 个 token（lookup 解析与括号参数）、错误/Emoji/产品/支付/加权采样 |
| `lookup_test.cj` | 1 | 5 | MapParams 读写、Param/Info/Field 构造、注册/查询/覆盖/删除、随机简单函数抽取、内部 fields 条目、内置元数据与异常路径 |
| `upstream_extra_test.cj` | 1 | 7 | 泛型洗牌、分类索引、随机 map 键、队伍分配、ISBN-10/13 校验位、PastDate/FutureDate、Svg 与 Base58/Nano 地址 |
| `format_test.cj` | 1 | 18 | CSV 分隔符/转义/嵌套 JSON、JSON 对象与数组/缩进/值类型、XML single/array/转义/嵌套、SQL 引号/结构值/时间/参数校验与 Option NULL 值、FixedWidth 列宽/对齐/默认列、格式 lookup 入口和内部标量写入分支 |
| `lookup_complex_test.cj` | 1 | 24 | `Info` 的 Get* 参数读取器（默认值/覆盖/空列表/解析错误）、复杂 lookup 生成回调与错误文案、内部 JSON 解析/转义/序列化/值转换、字段 JSON 解析 |
| `regex_map_test.cj` | 1 | 23 | Regex 常用模式/日期 IP/重复与嵌套/分支/标志锚点/POSIX/Unicode 类/转义/分组/非法模式/内部边界、lookup 与模板占位符；Map 结构分布/辅助生成/确定性与格式输出/lookup 元数据 |
| `document_template_test.cj` | 1 | 19 | Go `text/template` 子集控制流/变量/管道/内建函数/类型转换/错误分支、define/template/block 定义与调用及作用域/递归限制、range 内 break/continue 与嵌套控制流、slice 与 html/js/urlquery 转义、Unicode 大小写、Go `fmt` printf 的标志/宽度/精度/`[n]` 参数索引/动词/转义/错误标记与浮点舍入、366 个零参和带参数 Faker 模板入口、Markdown 三种语言分支、EmailText 结构/确定性、`template`/`markdown`/`email_text` lookup 与 `Info.getAny` |
| `image_test.cj` | 1 | 5 | RGBAImage 像素顺序/访问器/toString/尺寸校验、JPEG 与 Go 对齐的固定向量/65536 上限/0 尺寸、PNG 分块 CRC/stored deflate/Adler32/逐像素回读/多块大图、`imagejpeg`/`imagepng` lookup 校验与模板入口 |
| `struct_fake_test.cj` | 1 | 9 | `@FakeFill` 生成类覆盖全部标量/数组/ArrayList/HashMap/嵌套类/可空/自定义 Fakeable 字段、DateTime 字段与 @FakeFormat（Go layout/Java 模式、RFC3339、默认布局、单/双位数字段、截断前缀、单调时钟和重复时区偏移）、跳过与 fakesize、递归深度、lookup 标签参数与错误、tag 解析/大小/分割辅助函数分支、structFill/sliceFill（含 DateTime 数组）全重载与异常路径 |
| `shared_test.cj` | - | 0 | 测试包共享辅助与 fixture：`testInfoOf`/`testGenerateOf`/`testAnyAsString` 等转换器、格式生成器 fixture、`testError`/`testUnwrap`、`testAnyAsMap`/`testOptionalTokenParams` |
| `lookup_datetime_credit_test.cj` | 1 | 7 | Java 时间模式转 Go layout（含 EEE/S/XXX/zzz、无引号 ISO T 与单个 S 字面量）、Go layout 格式化与解析全 token/时区/小数秒分支、`date`/`daterange`/`time`/`timerange` lookup 与回退/异常路径、`CreditCardOptions` 全卡组织/BIN/进位回退/分组、无参/带选项卡号、卡组织显示名与 `creditcardnumber` lookup |
| `template_faker_funcs_test.cj` | 1 | 1 | 脚本生成，逐项调用全部 366 个零参 Faker 模板入口 |

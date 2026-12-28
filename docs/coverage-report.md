# 覆盖率与测试报告

- 统计时间：2026-12-29
- 主报告环境：Windows x86_64，Cangjie 1.0.0（cjnative），`cjpm test --coverage` + `cjcov -r . -o cov_report --html-details -b`
- 测试规模：151 个 `@TestCase`，24 个测试类，13 个测试文件，全部通过（`FAILED: 0`，`ERROR: 0`）

## 汇总

| 口径 | 行覆盖 | 分支覆盖（`cjcov` 实验性指标） |
|---|---|---|
| ALL（全部文件） | 10739 / 10739 = **100.0%** | 7667 / 11578 = 66.2% |
| LOGIC（逻辑代码，门禁口径） | 6550 / 6550 = **100.0%** | 5676 / 7954 = 71.4% |

门禁要求 LOGIC 行覆盖率 ≥ 90%，现在是 100%；所有文件也是 100%，没有未覆盖行。分支数只做参考：`upstream_data.cj` 和 `lookup_builtin.cj` 里每个数组字面量都会记一次 50% 的数组初始化分支，把 ALL 的分支数字拉低了；而且不同平台、不同版本的统计方式也不一样，所以不拿分支卡门禁。

## 逐文件数字（Windows Cangjie 1.0.0）

| 文件 | 行覆盖 | 行覆盖率 | 分支覆盖（实验性） |
|---|---:|---:|---:|
| `address.cj` | 30/30 | 100.0% | 0/0 = 0.0% |
| `business.cj` | 18/18 | 100.0% | 4/8 = 50.0% |
| `color.cj` | 14/14 | 100.0% | 8/14 = 57.1% |
| `csv.cj` | 68/68 | 100.0% | 83/104 = 79.8% |
| `data_address.cj` | 9/9 | 100.0% | 9/18 = 50.0% |
| `data_color.cj` | 2/2 | 100.0% | 2/4 = 50.0% |
| `data_finance.cj` | 3/3 | 100.0% | 3/6 = 50.0% |
| `data_internet.cj` | 16/16 | 100.0% | 6/12 = 50.0% |
| `data_lorem.cj` | 3/3 | 100.0% | 3/6 = 50.0% |
| `data_person.cj` | 9/9 | 100.0% | 9/18 = 50.0% |
| `datetime.cj` | 107/107 | 100.0% | 130/214 = 60.7% |
| `document_template_test.cj` | 616/616 | 100.0% | 125/192 = 65.1% |
| `edge_test.cj` | 180/180 | 100.0% | 86/152 = 56.6% |
| `email_text.cj` | 6/6 | 100.0% | 2/2 = 100.0% |
| `faker.cj` | 51/51 | 100.0% | 29/34 = 85.3% |
| `finance.cj` | 29/29 | 100.0% | 28/48 = 58.3% |
| `fixed_width.cj` | 71/71 | 100.0% | 89/134 = 66.4% |
| `format_common.cj` | 20/20 | 100.0% | 18/28 = 64.3% |
| `format_options.cj` | 23/23 | 100.0% | 0/0 = 0.0% |
| `format_test.cj` | 480/480 | 100.0% | 222/470 = 47.2% |
| `gofakeit4cj_test.cj` | 262/262 | 100.0% | 93/154 = 60.4% |
| `internet.cj` | 53/53 | 100.0% | 31/48 = 64.6% |
| `isbn_options.cj` | 3/3 | 100.0% | 0/0 = 0.0% |
| `json.cj` | 30/30 | 100.0% | 25/32 = 78.1% |
| `json_value.cj` | 531/531 | 100.0% | 458/610 = 75.1% |
| `lookup.cj` | 85/85 | 100.0% | 20/20 = 100.0% |
| `lookup_builtin.cj` | 383/383 | 100.0% | 762/1524 = 50.0% |
| `lookup_complex_test.cj` | 703/703 | 100.0% | 201/374 = 53.7% |
| `lookup_generators.cj` | 313/313 | 100.0% | 164/226 = 72.6% |
| `lookup_getters.cj` | 132/132 | 100.0% | 159/256 = 62.1% |
| `lookup_test.cj` | 158/158 | 100.0% | 27/48 = 56.2% |
| `lorem.cj` | 28/28 | 100.0% | 31/44 = 70.5% |
| `map.cj` | 55/55 | 100.0% | 39/52 = 75.0% |
| `markdown.cj` | 6/6 | 100.0% | 2/2 = 100.0% |
| `person.cj` | 32/32 | 100.0% | 4/4 = 100.0% |
| `phone.cj` | 14/14 | 100.0% | 0/0 = 0.0% |
| `regex.cj` | 851/851 | 100.0% | 902/1108 = 81.4% |
| `regex_map_test.cj` | 563/563 | 100.0% | 349/558 = 62.5% |
| `sql.cj` | 65/65 | 100.0% | 55/68 = 80.9% |
| `string.cj` | 116/116 | 100.0% | 134/190 = 70.5% |
| `svg_options.cj` | 5/5 | 100.0% | 0/0 = 0.0% |
| `template_builtins.cj` | 155/155 | 100.0% | 141/164 = 86.0% |
| `template_engine.cj` | 153/153 | 100.0% | 79/90 = 87.8% |
| `template_faker_funcs.cj` | 408/408 | 100.0% | 20/20 = 100.0% |
| `template_faker_funcs_test.cj` | 7/7 | 100.0% | 3/4 = 75.0% |
| `template_faker_params.cj` | 204/204 | 100.0% | 147/148 = 99.3% |
| `template_funcs.cj` | 59/59 | 100.0% | 65/82 = 79.3% |
| `template_helpers.cj` | 305/305 | 100.0% | 210/280 = 75.0% |
| `template_options.cj` | 5/5 | 100.0% | 0/0 = 0.0% |
| `template_parser.cj` | 557/557 | 100.0% | 624/780 = 80.0% |
| `upstream_data.cj` | 367/367 | 100.0% | 367/734 = 50.0% |
| `upstream_extra.cj` | 161/161 | 100.0% | 178/284 = 62.7% |
| `upstream_extra_test.cj` | 222/222 | 100.0% | 123/188 = 65.4% |
| `upstream_more.cj` | 420/420 | 100.0% | 350/448 = 78.1% |
| `upstream_more_test.cj` | 219/219 | 100.0% | 176/312 = 56.4% |
| `upstream_pick.cj` | 312/312 | 100.0% | 0/0 = 0.0% |
| `upstream_pick_test.cj` | 165/165 | 100.0% | 0/0 = 0.0% |
| `upstream_structs.cj` | 121/121 | 100.0% | 18/30 = 60.0% |
| `upstream_structs_test.cj` | 68/68 | 100.0% | 46/84 = 54.8% |
| `upstream_template.cj` | 452/452 | 100.0% | 579/760 = 76.2% |
| `upstream_template_test.cj` | 137/137 | 100.0% | 141/290 = 48.6% |
| `xml.cj` | 99/99 | 100.0% | 88/98 = 89.8% |

## 三套工具链对照

| 工具链 | 平台 | 测试 | LOGIC 行覆盖 | ALL 行覆盖 | 分支（ALL / LOGIC） | 门禁 |
|---|---|---:|---:|---:|---:|---|
| Cangjie 1.0.0 | Windows x86_64 | 151/151 | 6550/6550 = 100.0% | 10739/10739 = 100.0% | 66.2% / 71.4% | PASS |
| Cangjie 1.0.5 LTS | Linux x86_64（WSL Ubuntu 22.04） | 151/151 | 6550/6550 = 100.0% | 10739/10739 = 100.0% | 75.3% / 80.4% | PASS |
| Cangjie 1.2.0 STS | Linux x86_64（WSL Ubuntu 22.04） | 151/151 | 6550/6550 = 100.0% | 10715/10715 = 100.0% | 75.2% / 80.4% | PASS |

1.2.0 和 1.0.x 的 `cjcov` 统计出来的 ALL 总行数差 24 行（测试文件里几处单行语句的统计口径不同），逻辑代码都是 6550 行，覆盖率都是 100%。另外用固定种子 `Faker(42u64)` 跑 `examples/demo`，Windows 1.0.0 与 Linux 1.2.0 的输出逐行一致（26 行）；Phase B 改完格式生成器、Phase 4c 改完正则/Map 模板、Phase 4d 加上 Go 模板引擎、Phase 4e 加上 EmailText 后又在 Windows 上各跑了一遍，输出没有变化。

## 怎么复现

```bash
rm -rf cov_output cov_report
cjpm test --coverage
cjcov -r . -o cov_report --html-details -b
python scripts/coverage_summary.py cov_report/index.html --gate 90
```

或者直接 `bash scripts/quality_gate.sh`，构建、测试、覆盖率、lint 会一起跑完。

## 测试都写了什么

| 测试文件 | 测试类 | `@TestCase` 数 | 内容 |
|---|---|---:|---|
| `gofakeit4cj_test.cj` | 8 | 20 | 核心能力与九个基础领域 |
| `edge_test.cj` | 5 | 19 | 空串、非法区间、闰年、日期往返、全范围随机数、种子确定性等边界 |
| `upstream_more_test.cj` | 1 | 9 | 数值类型、平台/UA、游戏、语言、短语等扩展方法 |
| `upstream_pick_test.cj` | 1 | 4 | 脚本生成，覆盖全部 156 个 pick 方法 |
| `upstream_structs_test.cj` | 1 | 3 | 12 个 `*Info` 数据类和工厂方法 |
| `upstream_template_test.cj` | 1 | 6 | 模板引擎 92 个 token、错误/Emoji/产品/支付/加权采样 |
| `lookup_test.cj` | 1 | 5 | MapParams 读写、Param/Info/Field 构造、注册/查询/覆盖/删除、随机简单函数抽取、内部 fields 条目、内置元数据与异常路径 |
| `upstream_extra_test.cj` | 1 | 7 | 泛型洗牌、分类索引、随机 map 键、队伍分配、ISBN-10/13 校验位、PastDate/FutureDate、Svg 与 Base58/Nano 地址 |
| `format_test.cj` | 1 | 17 | CSV 分隔符/转义/嵌套 JSON、JSON 对象与数组/缩进/值类型、XML single/array/转义/嵌套、SQL 引号/结构值/时间/参数校验、FixedWidth 列宽/对齐/默认列、格式 lookup 入口和内部标量写入分支 |
| `lookup_complex_test.cj` | 1 | 24 | `Info` 的 Get* 参数读取器（默认值/覆盖/空列表/解析错误）、34 个复杂 lookup 生成回调与错误文案、内部 JSON 解析/转义/序列化/值转换、字段 JSON 解析 |
| `regex_map_test.cj` | 1 | 22 | Regex 常用模式/日期 IP/重复与嵌套/分支/标志锚点/POSIX/Unicode 类/转义/分组/非法模式/内部边界、lookup 与模板占位符；Map 结构分布/辅助生成/确定性与格式输出/lookup 元数据 |
| `document_template_test.cj` | 1 | 14 | Go `text/template` 子集控制流/变量/管道/内建函数/类型转换/错误分支、366 个零参和带参数 Faker 模板入口、Markdown 三种语言分支、EmailText 结构/确定性、`template`/`markdown`/`email_text` lookup 与 `Info.getAny` |
| `template_faker_funcs_test.cj` | 1 | 1 | 脚本生成，逐项调用全部 366 个零参 Faker 模板入口 |

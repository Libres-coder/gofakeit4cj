# 覆盖率与测试报告

- 统计时间：2026-12-28
- 主报告环境：Windows x86_64，Cangjie 1.0.0（cjnative），`cjpm test --coverage` + `cjcov -r . -o cov_report --html-details -b`
- 测试规模：72 个 `@TestCase`，19 个测试类，8 个测试文件，全部通过（`FAILED: 0`，`ERROR: 0`）

## 汇总

| 口径 | 行覆盖 | 分支覆盖（`cjcov` 实验性指标） |
|---|---|---|
| ALL（全部文件） | 3763 / 3763 = **100.0%** | 2532 / 4046 = 62.6% |
| LOGIC（逻辑代码，门禁口径） | 1976 / 1976 = **100.0%** | 1450 / 2036 = 71.2% |

门禁要求 LOGIC 行覆盖率 ≥ 90%，现在是 100%。分支数只做参考：`upstream_data.cj` 里每个数组字面量都会记一次 50% 的数组初始化分支，把 ALL 的分支数字拉低了；而且不同平台统计方式也有差别，所以不拿分支卡门禁。

## 逐文件数字（Windows Cangjie 1.0.0）

| 文件 | 行覆盖 | 行覆盖率 | 分支覆盖（实验性） |
|---|---:|---:|---:|
| `address.cj` | 30/30 | 100.0% | 0/0 |
| `business.cj` | 18/18 | 100.0% | 4/8 |
| `color.cj` | 14/14 | 100.0% | 8/14 |
| `data_address.cj` | 9/9 | 100.0% | 9/18 |
| `data_color.cj` | 2/2 | 100.0% | 2/4 |
| `data_finance.cj` | 3/3 | 100.0% | 3/6 |
| `data_internet.cj` | 16/16 | 100.0% | 6/12 |
| `data_lorem.cj` | 3/3 | 100.0% | 3/6 |
| `data_person.cj` | 9/9 | 100.0% | 9/18 |
| `datetime.cj` | 107/107 | 100.0% | 130/214 |
| `faker.cj` | 51/51 | 100.0% | 29/34 |
| `finance.cj` | 29/29 | 100.0% | 28/48 |
| `internet.cj` | 53/53 | 100.0% | 31/48 |
| `isbn_options.cj` | 3/3 | 100.0% | 0/0 |
| `lookup.cj` | 73/73 | 100.0% | 18/18 |
| `lorem.cj` | 28/28 | 100.0% | 31/44 |
| `person.cj` | 32/32 | 100.0% | 4/4 |
| `phone.cj` | 14/14 | 100.0% | 0/0 |
| `string.cj` | 116/116 | 100.0% | 134/190 |
| `svg_options.cj` | 5/5 | 100.0% | 0/0 |
| `upstream_data.cj` | 367/367 | 100.0% | 367/734 |
| `upstream_extra.cj` | 161/161 | 100.0% | 178/284 |
| `upstream_more.cj` | 420/420 | 100.0% | 350/448 |
| `upstream_pick.cj` | 312/312 | 100.0% | 0/0 |
| `upstream_structs.cj` | 121/121 | 100.0% | 18/30 |
| `upstream_template.cj` | 389/389 | 100.0% | 487/652 |
| `edge_test.cj` | 180/180 | 100.0% | 86/152 |
| `gofakeit4cj_test.cj` | 262/262 | 100.0% | 93/154 |
| `lookup_test.cj` | 125/125 | 100.0% | 18/32 |
| `upstream_extra_test.cj` | 222/222 | 100.0% | 123/188 |
| `upstream_more_test.cj` | 219/219 | 100.0% | 176/312 |
| `upstream_pick_test.cj` | 165/165 | 100.0% | 0/0 |
| `upstream_structs_test.cj` | 68/68 | 100.0% | 46/84 |
| `upstream_template_test.cj` | 137/137 | 100.0% | 141/290 |

## 三套工具链对照

| 工具链 | 平台 | 测试 | LOGIC 行覆盖 | ALL 行覆盖 | 分支（ALL / LOGIC） | 门禁 |
|---|---|---:|---:|---:|---:|---|
| Cangjie 1.0.0 | Windows x86_64 | 72/72 | 1976/1976 = 100.0% | 3763/3763 = 100.0% | 62.6% / 71.2% | PASS |
| Cangjie 1.0.5 LTS | Linux x86_64（WSL Ubuntu 22.04） | 72/72 | 1976/1976 = 100.0% | 3763/3763 = 100.0% | 72.3% / 76.0% | PASS |
| Cangjie 1.2.0 STS | Linux x86_64（WSL Ubuntu 22.04） | 72/72 | 1976/1976 = 100.0% | 3744/3744 = 100.0% | 72.3% / 76.0% | PASS |

1.2.0 和 1.0.x 的 `cjcov` 统计出来的总行数差 19 行，逻辑代码行数一样，覆盖率都是 100%。另外用固定种子 `Faker(42u64)` 跑 `examples/demo`，Windows 1.0.0 和 Linux 1.2.0 的输出逐行一致（26 行），说明结果不依赖平台。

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
| `lookup_test.cj` | 1 | 4 | MapParams 读写、Param/Info/Field 构造、注册/查询/覆盖/删除、随机简单函数抽取、内部 fields 条目、异常路径 |
| `upstream_extra_test.cj` | 1 | 7 | 泛型洗牌、分类索引、随机 map 键、队伍分配、ISBN-10/13 校验位、PastDate/FutureDate、Svg 与 Base58/Nano 地址 |

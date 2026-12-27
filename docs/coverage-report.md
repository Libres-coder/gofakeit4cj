# 覆盖率报告（Coverage Report）

- 生成时间：2026-12-28
- 主报告工具链：Cangjie 1.0.0（Windows x86_64 cjnative），`cjpm test --coverage` + `cjcov -r . -o cov_report --html-details -b`
- 测试规模：67 个 `@TestCase`，18 个测试类，7 个测试文件，全部通过（`FAILED: 0`，`ERROR: 0`）

## 汇总

| 口径 | 行覆盖 | 分支覆盖（实验性指标） |
|---|---|---|
| ALL（全部文件） | 3453 / 3453 = **100.0%** | 2408 / 3870 = 62.2% |
| LOGIC（逻辑代码，门禁口径） | 1835 / 1835 = **100.0%** | 1378 / 1940 = 71.0% |

> 门禁阈值：LOGIC 行覆盖率 ≥ 90%（当前 100.0%，PASS）。
> 分支覆盖率来自 `cjcov` 的实验性 branch 数据，其中 `upstream_data.cj` 每个数组字面量都产生一个 50% 的分支计数（数组初始化分支），使 ALL 分支数字偏低；LOGIC 分支覆盖率 71.0% 作为持续改进指标，不作为门禁。

## 逐文件明细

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
| `lorem.cj` | 28/28 | 100.0% | 31/44 |
| `person.cj` | 32/32 | 100.0% | 4/4 |
| `phone.cj` | 14/14 | 100.0% | 0/0 |
| `string.cj` | 116/116 | 100.0% | 134/190 |
| `upstream_data.cj` | 367/367 | 100.0% | 367/734 |
| `upstream_extra.cj` | 98/98 | 100.0% | 124/206 |
| `upstream_more.cj` | 420/420 | 100.0% | 350/448 |
| `upstream_pick.cj` | 312/312 | 100.0% | 0/0 |
| `upstream_structs.cj` | 121/121 | 100.0% | 18/30 |
| `upstream_template.cj` | 389/389 | 100.0% | 487/652 |
| `edge_test.cj` | 180/180 | 100.0% | 86/152 |
| `gofakeit4cj_test.cj` | 262/262 | 100.0% | 93/154 |
| `upstream_extra_test.cj` | 178/178 | 100.0% | 89/140 |
| `upstream_more_test.cj` | 219/219 | 100.0% | 176/312 |
| `upstream_pick_test.cj` | 165/165 | 100.0% | 0/0 |
| `upstream_structs_test.cj` | 68/68 | 100.0% | 46/84 |
| `upstream_template_test.cj` | 137/137 | 100.0% | 141/290 |

## 多工具链验证

同一份源码在三套工具链上均通过 `bash scripts/quality_gate.sh` 全部门禁：

| 工具链 | 平台 | 测试 | LOGIC 行覆盖 | ALL 行覆盖 | 实验性分支覆盖（ALL / LOGIC） | 门禁 |
|---|---|---:|---:|---:|---:|---|
| Cangjie 1.0.0 (cjnative) | Windows x86_64 | 67/67 | 1835/1835 = 100.0% | 3453/3453 = 100.0% | 62.2% / 71.0% | PASS |
| Cangjie 1.0.5 LTS (cjnative) | Linux x86_64（WSL Ubuntu 22.04） | 67/67 | 1835/1835 = 100.0% | 3453/3453 = 100.0% | 71.8% / 75.5% | PASS |
| Cangjie 1.2.0 STS (cjnative) | Linux x86_64（WSL Ubuntu 22.04） | 67/67 | 1835/1835 = 100.0% | 3435/3435 = 100.0% | 71.8% / 75.5% | PASS |

> 说明：1.2.0 的 `cjcov` 行统计总数为 3435（1.0.x 为 3453），逻辑代码行数一致；分支覆盖为实验性指标，平台间计数口径不同。
> 另外，固定种子 `Faker(42u64)` 的 `examples/demo` 输出在 Windows 1.0.0 与 Linux 1.2.0 上逐行一致（26 行），证明跨平台输出可复现。

## 复现方式

```bash
rm -rf cov_output cov_report
cjpm test --coverage
cjcov -r . -o cov_report --html-details -b
python scripts/coverage_summary.py cov_report/index.html --gate 90
```

或者直接运行完整门禁：

```bash
bash scripts/quality_gate.sh
```

## 测试组织

| 测试文件 | 测试类 | `@TestCase` 数 | 覆盖内容 |
|---|---|---:|---|
| `gofakeit4cj_test.cj` | 8 | 20 | 核心 Faker 能力与 9 大领域基础域 |
| `edge_test.cj` | 5 | 19 | 边界值：空串、非法区间、闰年、日期往返、溢出安全随机数 |
| `upstream_more_test.cj` | 1 | 9 | 数值类型/平台/UA/游戏/语言/短语等扩展方法 |
| `upstream_pick_test.cj` | 1 | 4 | 脚本生成，覆盖全部 156 个 pick 方法 |
| `upstream_structs_test.cj` | 1 | 3 | 12 个结构体字段与工厂方法 |
| `upstream_template_test.cj` | 1 | 6 | 模板引擎 92 token、错误/Emoji/产品/支付/加权采样 |
| `upstream_extra_test.cj` | 1 | 6 | 泛型洗牌、分类索引、随机 map 键、队伍均分、ISBN-10/13 校验位、PastDate/FutureDate |

# 质量门禁

每次改动提交前，在仓库根目录跑一遍：

```bash
bash scripts/quality_gate.sh
```

Windows 的 Git Bash 和 Linux 都能用。如果 `cjc`、`cjpm` 已经在 PATH 里，脚本就直接用当前环境；没有的话会去 `CANGJIE_HOME`、`~/root/opt/cangjie0100`、`/c/Users/LiuDing/root/opt/cangjie0100`、`~/cangjie-sdk` 这些位置找带 `cjc` 和 `cjpm` 的 SDK，找到后自己把 PATH 配上。手动激活的话，Linux 是 `source <sdk>/envsetup.sh`，Windows 是把 `bin`、`tools/bin`、`tools/lib`、`runtime/lib/windows_x86_64_llvm` 加进 PATH，再设好 `CANGJIE_HOME`。

## 四道门禁

| # | 检查项 | 实际执行的命令 | 通过条件 |
|---|---|---|---|
| 1 | 构建 | `cjpm clean && cjpm build` | 编译链接通过 |
| 2 | 单元测试 | `cjpm test` | `FAILED: 0`、`ERROR: 0`（现在是 181 个 `@TestCase`） |
| 3 | 覆盖率 | `cjpm test --coverage` + `cjcov -r . -o cov_report --html-details -b -e "src/macros"` | 逻辑代码行覆盖率 ≥ 90%（现在 100.0%） |
| 4 | 静态检查 | `cjlint -f src -e "upstream_data.cj" -o cjlint_report.json` | MANDATORY 为 0，SUGGESTIONS 与登记表按规则逐条精确对账 |

构建前先 `cjpm clean` 是踩过坑之后加的：在同一个目录里先跑 1.2.0 再换 1.0.5 时，`target/` 里留着上一个版本的产物，`cjpm build` 会报奇怪的内部错误。清一遍就没事了，CI 每次都是干净 checkout，影响不大，主要是本地切版本时省心。

## 覆盖率口径

`scripts/coverage_summary.py cov_report/index.html --gate 90` 解析 `cjcov` 生成的 HTML，打印两种口径：

- `ALL`：报告里的全部文件，包含 `*_test.cj` 和 `upstream_data.cj`；
- `LOGIC`：去掉 `data_*.cj`、`upstream_data.cj`、`*_test.cj` 之后的逻辑代码，门禁判的是这个。

分支覆盖率是 `cjcov` 的实验性字段，而且不同平台统计方式不一样（`upstream_data.cj` 里每个数组字面量都会贡献一个 50% 的数组初始化分支）。它只做参考，不参与门禁。`src/macros/struct_fake.cj` 是编译期执行的 `@FakeFill` 宏源码，没有运行时覆盖数据，所以 `cjcov` 用 `-e "src/macros"` 排除它；宏生成结果由 `struct_fake_test.cj` 的端到端用例覆盖，`cjlint` 仍然会扫描这个目录。

## cjlint 建议项怎么登记

`cjlint` 的 MANDATORY 问题一个都不能留；SUGGESTIONS 如果确实不适合改，就登记到 `scripts/cjlint_exemptions.json`，每条写清楚规则名、精确数量和原因。`scripts/lint_summary.py` 的检查方式是：

- 实际数量比登记多 → 失败；
- 实际数量比登记少 → 也失败，说明豁免过期了，得把数字改小或删掉；
- 冒出新规则 → 失败；
- MANDATORY → 永远失败，豁免表里没有它的位置。

目前登记 566 条（Cangjie 1.0.0；1.0.5 是 555 条，1.2.0 是 560 条，1.0.x 的差异来自 `G_VAR_02`，1.2.0 还多出 17 条 `G_NAM_01`）：

| 规则 | 数量 | 为什么留着 |
|---|---:|---|
| `G_VAR_02_min_scope` | 242 | 一部分是故意放在包级的词表数组和日期/Go layout 字符串常量，一部分是 cjlint 启发式误报（变量在第一次使用时才声明，仍被建议再缩小作用域），还有 lookup 注册表的全局 map 和信用卡数据缓存；测试辅助函数、格式生成器、正则/Go 模板、图像编解码、日期布局、信用卡生成、SQL 可选值处理、日期时间填充、结构填充与 Go 模板定义/slice/转义/break-continue/printf 格式化辅助函数里的临时变量也会被这条规则点到（测试移到 `src/test/` 后该规则的启发式计数有所变化） |
| `G_EXP_02_not_accurate_float_operation_02` | 5 | Go 兼容的 `printf` 浮点格式化需要精确的 IEEE-754 比较：识别负零、处理零值、以及把最短表示候选回读校验为原 `Float64`/`Float32` 位值；这里故意用精确浮点比较而不是 epsilon 近似，否则会破坏最短往返与负零语义 |
| `G_ERR_01_exceptions_process_02` | 27 | `@Test` 类和方法是 `std.unittest` 宏展开的，测试代码允许把异常抛出来（27 个测试类） |
| `G_NAM_03_identifier_naming_information` | 27 | 宏生成的 `TestPackageExtension_*` 名字，不是手写的（27 个测试类） |
| `G_ITF_02_prefer_implement_interfaces_at_type_definition` | 35 | 27 个测试类由 `std.unittest` 宏生成的扩展接口，加上 8 个 `@FakeFill` 类由派生宏生成的 `FakeFillable` 扩展 |
| `G_PKG_01_avoid_wildcard` | 50 | 测试文件里的 `import std.unittest.*` 和 `std.unittest.testmacro.*`（16 个含用例的测试文件 × 2），17 个 `src/test` 测试包文件里的 `import gofakeit4cj.*`，再加 `src/test/struct_fake_test.cj` 里的 `import gofakeit4cj.macros.*` |
| `G_NAM_01_Package_name_should_match_path` | 0（1.2.0 为 17） | Cangjie 1.2.0 的 cjlint 在 `cjlint -f src` 下按 `src` 相对路径解析包名，对 `src/test/` 下的 `package gofakeit4cj.test` 报 17 条路径不匹配；cjpm 要求测试包使用模块限定的包名（与 cjmustache 等 TPC 项目一致），1.0.0/1.0.5 不报此规则，因此仅对 1.2 登记 17 条 |
| `G_OTH_04_avoid_use_string_type_to_store_sensitive_data` | 1 | `PASSWORD_SYMBOLS` 是公开的密码字符集，不是密钥 |
| `G_FUN_01_function_single_responsibility_information_0` | 12 | `Info` / `Param` 对应上游多字段元数据结构，`LayoutDateTime` 承载日期时间与时区字段；命名参数构造函数比先 new 再逐个赋值好读；`RGBAImage.setRGBA(x, y, r, g, b, a)` 和 JPEG `rgbaToYCbCr(image, p, blocks)` 沿用上游像素/编码调用形状；`templateFormatInteger` 把符号/幅值/原始位/类型/动词/格式参数放在一起，`templateFormatFloatGeneral` 对应 `%g` 的位宽/精度/标识组合，`layoutFormatToken` 把输出缓冲、layout 类型/长度、日期时间、年内日和分数分隔符放在一次分发里；cjlint 从第 6 个参数起逐个数 |
| `G_FUN_01_function_single_responsibility_information_1` | 21 | 平铺分发表和状态机：`valueToJsonNode`（所有支持类型含 12 个 `*Info` 数据类）、`posixClassRanges`/`unicodePropRanges`/`parseClass`（RE2 字符类与解析）、`templateBuiltinCall`/`templateFormatPrintf`/`templateEvalStatements`/`templateFakerParamCall0`/`templateFakerParamCall1`（Go 模板函数分派与求值）、`templateFormatInteger`/`templateFormatFloat`（Go `fmt` 动词表集中分派）、`templateScanQuotedString`/`templateScanNumber`/`templateTokenize`/`templateScanChunks`/`parseOperand`（Go 模板词法/语法扫描）、`jpegFdctRows`（IJG 整数 DCT 单趟保持舍入一致）、`creditCardNumber`（Luhn 递增/回退与分组）、`layoutParseZone` 和 `layoutParseLayout`（Go time layout 子集解析）以及测试里的 `testCheckPng`（按 PNG 头/IDAT/扫描线顺序校验），拆散反而不好维护 |
| `G_FUN_01_function_single_responsibility_information_2` | 2 | `templateEvalStatements` 在一个循环里分派所有模板语句类型，保持变量作用域、输出顺序和点值传递在一处；`templateFormatPrintf` 在一个格式串循环里解析标志、宽度、精度、动词和参数消费，保持 `%!` 标记顺序与参数下标同步 |
| `G_ITF_04_avoid_directly_using_interfaces_as_types_01` | 73 | `Any` 是仓颉里对应 Go `any` 的写法：`GenerateFunc` 回调契约、CSV/SQL 值写入、JSON 值转换、Go 模板子集里的动态值/参数/选项类型（模板解析器、求值器、辅助函数、内建函数、printf 格式化分派）、结构填充里的泛型结果转换 `fakeAnyAs<T>(Any)`、Go 模板 `slice`/转义内建函数接收的动态参数，以及测试里接收回调/Map/模板结果的辅助函数都会用到 |
| `G_ITF_04_avoid_directly_using_interfaces_as_types_02` | 71 | `callLookupGenerate`、`lookup_generators.cj` 里 43 个带参数/校验的 lookup 生成回调（含 `imagejpeg`/`imagepng`、`date`/`daterange`/`time`/`timerange`、`creditcardnumber`）、Go 模板解析/求值/辅助函数与 `slice` 内建函数的动态 `Any` 返回值、模板语句解析器（含 `parseLoopControl`）返回的 `TemplateStmt` 接口、`Fakeable.fake`/`fakeLookupValue` 的返回值以及测试里的生成辅助函数；lookup 侧由上游 `Info.Generate` 的 `(any, error)` 契约决定，模板侧对应 Go `text/template` 的无类型值模型，`Fakeable` 对应上游 `Fake` 的 `any` 返回 |

**工具链差异**：cjlint 对 `G_VAR_02` 的启发式计数随版本有细微差别：Cangjie 1.0.0 报 242 条（总建议项 566），1.0.5 报 231 条（总建议项 555），1.2.0 报 219 条（总建议项 560）；1.2.0 还额外对 `src/test/` 的 `gofakeit4cj.test` 包报 17 条 `G_NAM_01`，其余规则数量一致。所以 `lint_summary.py` 加了 `--toolchain-version`，按 `cjc --version` 输出先找 `major.minor.patch` 键（如 `1.0.5`）、再找 `major.minor` 键（如 `1.2`），没命中就用默认的 `expected`。每个工具链仍然要求自己的数字完全相等，只是允许各版本各记各的账。

## 三套工具链的实测结果

下面三个环境都完整跑过 `bash scripts/quality_gate.sh`，全部通过：

| 平台 | 工具链 | 构建 | 测试 | LOGIC 行覆盖 | ALL 行覆盖 | cjlint 建议项 | 结果 |
|---|---|---|---|---|---|---|---|
| Windows x86_64 | Cangjie 1.0.0 (cjnative) | PASS | 181/181 | 9170/9170 = 100.0% | 14711/14711 = 100.0% | 566（`G_VAR_02`=242） | PASS |
| Linux x86_64（WSL Ubuntu 22.04） | Cangjie 1.0.5 LTS | PASS | 181/181 | 9159/9159 = 100.0% | 14663/14663 = 100.0% | 555（`G_VAR_02`=231） | PASS |
| Linux x86_64（WSL Ubuntu 22.04） | Cangjie 1.2.0 STS | PASS | 181/181 | 9159/9159 = 100.0% | 15261/15261 = 100.0% | 560（`G_VAR_02`=219，`G_NAM_01`=17） | PASS |

几个顺带验证过的事实：

- 1.2.0 的 `cjcov` 统计的 ALL 总行数是 15261，1.0.5 是 14663（Windows 14711）；1.2.0 对 unittest 宏展开测试代码的行统计口径与 1.0.x 不同，新增的大用例文件会计入更多测试行，因此 ALL 总行数明显偏高；逻辑代码 Windows 是 9170 行、1.0.5/1.2.0 是 9159 行，覆盖率都是 100%；`src/macros` 是编译期宏包，按上面的口径排除在覆盖率之外。
- 分支覆盖率（实验性）：Linux 1.0.5 和 1.2.0 上都是 ALL 73.5% / LOGIC 78.1%，Windows 1.0.0 上 ALL 65.7% / LOGIC 71.1%。
- 固定种子 `Faker(42u64)` 的 `examples/demo` 输出，在 Windows 1.0.0 和 Linux 1.2.0 上逐行对比过，26 行完全一致；Phase B 改完格式生成器、Phase 4c 改完正则/Map 模板、Phase 4d 加上 Go 模板引擎、Phase 4e 加上 EmailText、Phase 4f 加上图像编码与结构填充、补齐 lookup 日期/信用卡回调后又各跑了一遍，输出没有变化；同步上游 `eb47c6b` 并修正信用卡生成后示例输出的 `creditCard` 行有更新，README 样例已同步；新增 `DateTime` 字段支持、`generate` lookup 统一及文档模板引擎补齐后，示例输出仍保持 26 行不变；`examples/demo` 去掉随当前年份变化的 `creditCardExp()` 字段后，`creditCard`、`password`、`userAgent` 行随之更新并同步 README，`scripts/check_demo.py` 在本地和 CI 校验这 26 行输出；同步上游 `e257d5d` 后示例输出未变化。
- `scripts/install_sdk.sh` 在 WSL 里实际装过 1.0.5 和 1.2.0，下载后的 sha256 校验和归档解压都正常。

## 持续集成

`.github/workflows/ci.yml` 在 `ubuntu-latest` 上开两个矩阵：LTS 1.0.5 和 STS 1.2.0。步骤是检查生成的 `docs/api.md` 是否有漂移、下载 SDK（`scripts/install_sdk.sh`）、`source` 对应目录的 `envsetup.sh`，然后跑 `bash scripts/quality_gate.sh`，最后运行 `python3 scripts/check_demo.py` 校验 `examples/demo` 输出与 README 样例一致。公开仓库的 CI 对 1.0.5 LTS 和 1.2.0 STS 两个 job 均已通过；本地 WSL 里是按同样的步骤走的，结果一致。

## 其他脚本

- `scripts/coverage_summary.py <cov_report/index.html> [--gate 90]`：打印逐文件覆盖率和汇总，低于阈值返回非零。
- `scripts/lint_summary.py <cjlint_report.json> <cjlint_exemptions.json> [--toolchain-version "..."]`：校验 mandatory=0 并按工具链对账建议项。
- `scripts/gen_parity.py <gofakeit-clone>`：重新生成 `docs/upstream-parity.md`，会检查每个映射目标真的存在于 `src/` 里。
- `scripts/gen_api_doc.py`：重新生成 `docs/api.md`。
- `scripts/parse_gofakeit_data.py`、`scripts/gen_cj_upstream.py`、`scripts/gen_pick_tests.py`：词表和 pick 方法的生成脚本（pick 测试生成到 `src/test/upstream_pick_test.cj`）。
- `scripts/gen_lookup_builtin.py <gofakeit-clone>`：解析上游 `AddFuncLookup` 元数据并重新生成 `src/lookup_builtin.cj`。
- `scripts/gen_template_funcs.py <gofakeit-clone>`：生成零参 Faker 方法的 Go 模板分派 `src/template_faker_funcs.cj` 和逐项调用的 `src/test/template_faker_funcs_test.cj`。

门禁的参考基线是仓颉 TPC 里已有项目的做法（比如 `Cangjie-TPC/stats4cj` 的构建、测试、`cjcov`、lint 检查），只是把 lint 的豁免做成了带数字对账的登记表，防止豁免越积越多没人管。

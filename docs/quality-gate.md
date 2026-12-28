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
| 2 | 单元测试 | `cjpm test` | `FAILED: 0`、`ERROR: 0`（现在是 72 个 `@TestCase`） |
| 3 | 覆盖率 | `cjpm test --coverage` + `cjcov -r . -o cov_report --html-details -b` | 逻辑代码行覆盖率 ≥ 90%（现在 100.0%） |
| 4 | 静态检查 | `cjlint -f src -e "upstream_data.cj" -o cjlint_report.json` | MANDATORY 为 0，SUGGESTIONS 与登记表按规则逐条精确对账 |

构建前先 `cjpm clean` 是踩过坑之后加的：在同一个目录里先跑 1.2.0 再换 1.0.5 时，`target/` 里留着上一个版本的产物，`cjpm build` 会报奇怪的内部错误。清一遍就没事了，CI 每次都是干净 checkout，影响不大，主要是本地切版本时省心。

## 覆盖率口径

`scripts/coverage_summary.py cov_report/index.html --gate 90` 解析 `cjcov` 生成的 HTML，打印两种口径：

- `ALL`：报告里的全部文件，包含 `*_test.cj` 和 `upstream_data.cj`；
- `LOGIC`：去掉 `data_*.cj`、`upstream_data.cj`、`*_test.cj` 之后的逻辑代码，门禁判的是这个。

分支覆盖率是 `cjcov` 的实验性字段，而且不同平台统计方式不一样（`upstream_data.cj` 里每个数组字面量都会贡献一个 50% 的数组初始化分支）。它只做参考，不参与门禁。

## cjlint 建议项怎么登记

`cjlint` 的 MANDATORY 问题一个都不能留；SUGGESTIONS 如果确实不适合改，就登记到 `scripts/cjlint_exemptions.json`，每条写清楚规则名、精确数量和原因。`scripts/lint_summary.py` 的检查方式是：

- 实际数量比登记多 → 失败；
- 实际数量比登记少 → 也失败，说明豁免过期了，得把数字改小或删掉；
- 冒出新规则 → 失败；
- MANDATORY → 永远失败，豁免表里没有它的位置。

目前登记 185 条（Cangjie 1.0.x）：

| 规则 | 数量 | 为什么留着 |
|---|---:|---|
| `G_VAR_02_min_scope` | 103 | 一部分是故意放在包级的词表数组，一部分是 cjlint 启发式误报（变量在第一次使用时才声明，仍被建议再缩小作用域），还有 lookup 注册表的全局 map，它按设计就是包级的 |
| `G_ERR_01_exceptions_process_02` | 19 | `@Test` 类和方法是 `std.unittest` 宏展开的，测试代码允许把异常抛出来 |
| `G_NAM_03_identifier_naming_information` | 19 | 宏生成的 `TestPackageExtension_*` 名字，不是手写的 |
| `G_ITF_02_prefer_implement_interfaces_at_type_definition` | 19 | 同上，宏生成的扩展接口 |
| `G_PKG_01_avoid_wildcard` | 16 | 测试文件里的 `import std.unittest.*` 和 `std.unittest.testmacro.*`（8 个测试文件 × 2） |
| `G_OTH_04_avoid_use_string_type_to_store_sensitive_data` | 1 | `PASSWORD_SYMBOLS` 是公开的密码字符集，不是密钥 |
| `G_FUN_01_function_single_responsibility_information_0` | 5 | `Info` 对应上游 10 个字段的元数据结构，命名参数构造函数比先 new 再逐个赋值好读；cjlint 从第 6 个参数起逐个数 |
| `G_FUN_01_function_single_responsibility_information_1` | 1 | `tokenValue` 是 92 个模板 token 的平铺分发表，拆开反而不好对照上游 |
| `G_ITF_04_avoid_directly_using_interfaces_as_types_01` | 2 | `lookup_test.cj` 里两个测试辅助函数用 `Any` 接收回调返回值（对应 Go 的 `any`），生产代码只在 `GenerateFunc` 类型别名里出现 `Any` |

**工具链差异**：Cangjie 1.2.0 自带的 cjlint 对同一份源码只报 78 条 `G_VAR_02`，1.0.x 报 103 条，其他规则数量都一样。所以 `lint_summary.py` 加了 `--toolchain-version`，按 `cjc --version` 输出的 `major.minor` 去选 `expectedByToolchain`，没命中就用默认的 `expected`。两条工具链仍然要求自己的数字完全相等，只是允许两个版本各记各的账。

## 三套工具链的实测结果

下面三个环境都完整跑过 `bash scripts/quality_gate.sh`，全部通过：

| 平台 | 工具链 | 构建 | 测试 | LOGIC 行覆盖 | ALL 行覆盖 | cjlint 建议项 | 结果 |
|---|---|---|---|---|---|---|---|
| Windows x86_64 | Cangjie 1.0.0 (cjnative) | PASS | 72/72 | 1976/1976 = 100.0% | 3763/3763 = 100.0% | 185（`G_VAR_02`=103） | PASS |
| Linux x86_64（WSL Ubuntu 22.04） | Cangjie 1.0.5 LTS | PASS | 72/72 | 1976/1976 = 100.0% | 3763/3763 = 100.0% | 185（`G_VAR_02`=103） | PASS |
| Linux x86_64（WSL Ubuntu 22.04） | Cangjie 1.2.0 STS | PASS | 72/72 | 1976/1976 = 100.0% | 3744/3744 = 100.0% | 160（`G_VAR_02`=78） | PASS |

几个顺带验证过的事实：

- 1.2.0 的 `cjcov` 统计的总行数是 3744，1.0.x 是 3763，逻辑代码都是 1976 行，覆盖率都是 100%。
- 分支覆盖率（实验性）：Linux 上 ALL 72.3% / LOGIC 76.0%，Windows 1.0.0 上 ALL 62.6% / LOGIC 71.2%。
- 固定种子 `Faker(42u64)` 的 `examples/demo` 输出，在 Windows 1.0.0 和 Linux 1.2.0 上逐行对比过，26 行完全一致。
- `scripts/install_sdk.sh` 在 WSL 里实际装过 1.0.5 和 1.2.0，下载后的 sha256 校验和归档解压都正常。

## 持续集成

`.github/workflows/ci.yml` 在 `ubuntu-latest` 上开两个矩阵：LTS 1.0.5 和 STS 1.2.0。步骤就是下载 SDK（`scripts/install_sdk.sh`）、`source` 对应目录的 `envsetup.sh`，然后跑 `bash scripts/quality_gate.sh`。公开仓库的第一次运行已经通过，两个 job 都是 success（run `52187487215`）；本地 WSL 里是按同样的步骤走的，结果一致。

## 其他脚本

- `scripts/coverage_summary.py <cov_report/index.html> [--gate 90]`：打印逐文件覆盖率和汇总，低于阈值返回非零。
- `scripts/lint_summary.py <cjlint_report.json> <cjlint_exemptions.json> [--toolchain-version "..."]`：校验 mandatory=0 并按工具链对账建议项。
- `scripts/gen_parity.py <gofakeit-clone>`：重新生成 `docs/upstream-parity.md`，会检查每个映射目标真的存在于 `src/` 里。
- `scripts/gen_api_doc.py`：重新生成 `docs/api.md`。
- `scripts/parse_gofakeit_data.py`、`scripts/gen_cj_upstream.py`、`scripts/gen_pick_tests.py`：词表和 pick 方法的生成脚本。

门禁的参考基线是仓颉 TPC 里已有项目的做法（比如 `Cangjie-TPC/stats4cj` 的构建、测试、`cjcov`、lint 检查），只是把 lint 的豁免做成了带数字对账的登记表，防止豁免越积越多没人管。

# 质量门禁（Quality Gate）

本仓库的每条变更在合并前都应通过统一的质量门禁：

```bash
bash scripts/quality_gate.sh
```

脚本同时支持 Windows Git Bash 与 Linux。若 `cjc`/`cjpm` 不在 `PATH` 中，脚本会自动检测 `CANGJIE_HOME` 以及常见安装目录（如 `~/root/opt/cangjie0100`、`/c/Users/LiuDing/root/opt/cangjie0100`、`$HOME/cangjie-sdk`）。也可先手动激活 SDK 环境（Linux 下为 `source <sdk>/envsetup.sh`；Windows 下把 `bin`、`tools/bin`、`tools/lib`、`runtime/lib/windows_x86_64_llvm` 加入 `PATH` 并设置 `CANGJIE_HOME`）。

## 四道门禁

| # | 门禁 | 命令 | 通过条件 |
|---|---|---|---|
| 1 | 构建 | `cjpm build` | 编译、链接成功 |
| 2 | 单元测试 | `cjpm test` | `FAILED: 0` 且 `ERROR: 0`（当前 67 个 `@TestCase` 全部通过） |
| 3 | 覆盖率 | `cjpm test --coverage` + `cjcov -r . -o cov_report --html-details -b` | 逻辑代码行覆盖率 **≥ 90%**（当前 100.0%） |
| 4 | 静态检查 | `cjlint -f src -e "upstream_data.cj" -o cjlint_report.json` | MANDATORY 级别问题为 **0**，且 SUGGESTIONS 与豁免登记表逐项精确对账 |

### 门禁 3：覆盖率口径

`scripts/coverage_summary.py cov_report/index.html --gate 90` 解析 `cjcov` 生成的 HTML 报告，统计两种口径：

- `ALL`：报告中的全部文件（包含 `*_test.cj` 与数据表）；
- `LOGIC`：排除 `data_*.cj`、`upstream_data.cj`、`*_test.cj` 之后的逻辑代码——这是门禁判定口径。

当前数字（2026-12-28，Cangjie 1.0.0，Windows x86_64 cjnative）见 [coverage-report.md](coverage-report.md)。

### 门禁 4：cjlint 与豁免登记表

- **MANDATORY 级别**问题永不豁免，必须修复。
- **SUGGESTIONS 级别**问题如果不适合修改，必须在 `scripts/cjlint_exemptions.json` 中登记规则名、**精确数量**和原因；`scripts/lint_summary.py` 会按规则逐项计数：
  - 数量增加（新增问题）→ 失败；
  - 数量减少（问题已消除）→ 同样失败，强制更新登记表；
  - 规则不在登记表中 → 失败。
- 这种“精确对账”策略防止豁免表随着代码演进悄悄失真。

当前登记（共 172 条 SUGGESTIONS，0 条 MANDATORY）：

| 规则 | 数量 | 原因摘要 |
|---|---:|---|
| `G_VAR_02_min_scope` | 102 | 包级不可变数据表 / 已在使用处就近声明的局部变量 |
| `G_ERR_01_exceptions_process_02` | 18 | `std.unittest` 宏展开的测试类允许传播失败 |
| `G_NAM_03_identifier_naming_information` | 18 | 测试宏生成的 `TestPackageExtension_*` 标识符 |
| `G_ITF_02_prefer_implement_interfaces_at_type_definition` | 18 | 同上，宏生成扩展接口 |
| `G_PKG_01_avoid_wildcard` | 14 | 测试文件中 `import std.unittest.*` 与 `std.unittest.testmacro.*`（7 个测试文件 × 2） |
| `G_OTH_04_avoid_use_string_type_to_store_sensitive_data` | 1 | `PASSWORD_SYMBOLS` 是公开字符集而非密钥 |
| `G_FUN_01_function_single_responsibility_information_1` | 1 | `tokenValue` 是 92 个模板 token 的平铺分发表 |

## 已验证工具链矩阵

以下三套工具链均完整运行 `bash scripts/quality_gate.sh` 并通过全部门禁：

| 平台 | 工具链 | 构建 | 测试 | 行覆盖（LOGIC） | 行覆盖（ALL） | cjlint 建议项 | 门禁结果 |
|---|---|---|---|---|---|---|---|
| Windows x86_64 | Cangjie 1.0.0 (cjnative) | PASS | 67/67 | 1835/1835 = 100.0% | 3453/3453 = 100.0% | 172（`G_VAR_02`=102） | PASS |
| Linux x86_64（WSL Ubuntu 22.04） | Cangjie 1.0.5 LTS | PASS | 67/67 | 1835/1835 = 100.0% | 3453/3453 = 100.0% | 172（`G_VAR_02`=102） | PASS |
| Linux x86_64（WSL Ubuntu 22.04） | Cangjie 1.2.0 STS | PASS | 67/67 | 1835/1835 = 100.0% | 3435/3435 = 100.0% | 147（`G_VAR_02`=77） | PASS |

补充说明：

- **行数统计差异**：Cangjie 1.2.0 的 `cjcov` 对全部文件的行统计为 3435 行（1.0.x 为 3453 行），逻辑代码均为 1835 行，三者行覆盖率都是 100.0%。
- **分支覆盖率为实验性指标**：Linux 上 ALL 71.8% / LOGIC 75.5%，Windows 1.0.0 上 ALL 62.2% / LOGIC 71.0%，平台间计数口径不同，不作为门禁。
- **工具链感知的 lint 豁免**：`scripts/lint_summary.py --toolchain-version "<cjc --version 输出>"` 会按 `major.minor` 选用 `expectedByToolchain` 或默认 `expected`。当前只有 `G_VAR_02_min_scope` 存在差异（Cangjie 1.2.0 自带 cjlint 对同一源码报告 77 条，1.0.x 报告 102 条），每条工具链仍要求精确相等。
- **跨平台可复现性**：固定种子 `Faker(42u64)` 的 `examples/demo` 输出在 Windows Cangjie 1.0.0 与 Linux Cangjie 1.2.0 上逐行一致（26 行）。
- **构建隔离**：门禁脚本在 `cjpm build` 前执行 `cjpm clean`，避免不同工具链产物混用导致假失败（已在 1.0.5 / 1.2.0 切换中实测验证）。
- **SDK 安装脚本**：`scripts/install_sdk.sh` 已在 WSL 中实测安装 Cangjie 1.0.5 与 1.2.0（sha256 校验通过）。
- **行尾规范**：`.gitattributes` 统一 `* text=auto eol=lf`，shell 脚本在 Linux 下可直接执行，不受 Windows CRLF 影响。
- **GitHub Actions**：`.github/workflows/ci.yml` 在 `ubuntu-latest` 上以 LTS / STS 双矩阵运行同一门禁脚本；公开仓库首次运行已通过（run `52187487215`：`lts (Cangjie 1.0.5)` 与 `sts (Cangjie 1.2.0)` 两个 job 均 success），与本地 WSL 验证结果一致。

## 覆盖率与 lint 报告工具

- `scripts/coverage_summary.py <cov_report/index.html> [--gate 90]`：打印逐文件与汇总覆盖率，低于阈值时返回非零退出码。
- `scripts/lint_summary.py <cjlint_report.json> <cjlint_exemptions.json>`：校验 mandatory=0 并精确对账建议项。

## 持续集成

`.github/workflows/ci.yml` 在 `ubuntu-latest` 上对两个仓颉版本（LTS 1.0.5、STS 1.2.0）执行：

1. 从 `cangjie-lang.cn` 下载对应版本 Linux x86_64 SDK；
2. `source envsetup.sh` 后运行 `bash scripts/quality_gate.sh`。

本地开发（Windows）与 CI（Linux）使用同一份门禁脚本，避免“本地绿、CI 红”。

## 对齐矩阵与代码生成校验

- `python scripts/gen_parity.py <gofakeit-clone>` 重新生成 `docs/upstream-parity.md`；映射到的方法名必须在 `src/` 中真实存在，否则脚本报错。
- 数据/方法生成脚本：`scripts/parse_gofakeit_data.py`、`scripts/gen_cj_upstream.py`、`scripts/gen_pick_tests.py`。

## 参考基线

质量门禁的指标口径参考仓颉 TPC 社区项目（如 `Cangjie-TPC/stats4cj`：构建、测试全绿、高行覆盖率、lint 治理）。TPC 要求项目在毕业前保持版本号 `< 1.0.0`，并维护 `README.md`、`CHANGELOG.md`、`LICENSE`、`README.OpenSource.md` 与 `cjpm.toml` 等基础文件。

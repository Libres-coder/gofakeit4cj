# 参与贡献

感谢关注 gofakeit4cj。欢迎通过缺陷报告、文档修正、测试补充、上游同步或功能实现参与项目。涉及新公开 API、生成器或较大范围重构的改动，建议先提交 Issue 说明目标和范围，避免重复工作或与项目方向不一致。

## 开发环境

- 需要 Cangjie 1.0.0 及以上；CI 在 Cangjie 1.0.5 LTS 和 1.2.0 STS 上运行，本地可在 Windows 或 Linux x86_64 上开发。
- 项目没有第三方运行时依赖，只需要仓颉标准库。
- 常用命令：

```bash
cjpm build
cjpm test
bash scripts/quality_gate.sh
python scripts/check_demo.py
```

`bash scripts/quality_gate.sh` 会依次执行构建、单元测试、行覆盖率统计和 `cjlint` 检查：逻辑代码行覆盖率门禁为 90%，当前保持 100%；`cjlint` 的 mandatory 必须为 0，建议项豁免必须与 `scripts/cjlint_exemptions.json` 中的精确计数一致。完整口径和工具链差异见 [docs/quality-gate.md](docs/quality-gate.md)。

## 目录与改动位置

| 内容 | 位置 |
|---|---|
| 公开 API 与生成器实现 | `src/*.cj` |
| 单元测试 | `src/test/*_test.cj`（包名 `gofakeit4cj.test`，共享辅助在 `src/test/shared_test.cj`） |
| 上游词表与 lookup 元数据生成 | `scripts/parse_gofakeit_data.py`、`scripts/gen_cj_upstream.py`、`scripts/gen_lookup_builtin.py`、`scripts/gen_pick_tests.py` |
| 模板函数与 API/对齐文档生成 | `scripts/gen_template_funcs.py`、`scripts/gen_api_doc.py`、`scripts/gen_parity.py` |
| 覆盖率报告与质量门禁 | `scripts/coverage_summary.py`、`scripts/lint_summary.py`、`docs/coverage-report.md`、`docs/quality-gate.md` |
| 设计说明 | `docs/design.md` |

词表数组和 `lookup_builtin.cj` 由脚本生成，不要手工改生成文件；改上游同步逻辑或数据时，先修改脚本或上游快照，再重新生成并提交结果。

## 代码与文档约定

- 行为以 [brianvoe/gofakeit](https://github.com/brianvoe/gofakeit) 上游为基准。无法逐项一致的地方要写进 [docs/upstream-parity.md](docs/upstream-parity.md) 的差异说明；该文档由 `scripts/gen_parity.py` 生成，差异说明也写在脚本里，修改后重新运行脚本。
- 修改公开 API 后，运行 `python scripts/gen_api_doc.py` 和 `python scripts/gen_parity.py <gofakeit-snapshot>`，提交生成的 `docs/api.md`、`docs/upstream-parity.md`；CI 会检查 `docs/api.md` 是否有漂移。
- 新增或修改行为要有对应测试，优先使用固定 `Faker` 种子断言确切结果；会随当前日期变化的行为要特别处理，避免测试和 README 示例跨年漂移。测试不要依赖未公开的内部实现细节，共享辅助函数放在 `src/test/shared_test.cj`。
- 如修改了 `examples/demo` 或 README 中的固定种子样例输出，运行 `python scripts/check_demo.py` 同步校验。
- 用户可见的变更写入 [CHANGELOG.md](CHANGELOG.md) 的 `[未发布]` 小节；同步上游快照时同时更新 README、`README.OpenSource.md` 和相关文档中的快照版本。
- 新增 `cjlint` 豁免前先确认问题无法通过改写代码解决；确需豁免时，在 `scripts/cjlint_exemptions.json` 中按规则登记精确数量、工具链差异和原因。不要用笼统的“误报”或大范围忽略掩盖问题。
- 生成文件、构建产物和本地临时文件不要提交；提交前检查 `git status` 和 `git diff`。

## 提交与 Pull Request

1. 从 `main` 创建分支，保持改动聚焦；纯文档、测试或上游同步可以与功能改动分开提交。
2. 提交信息说明改了什么和为什么，并附带签名：

   ```text
   Signed-off-by: 姓名 <邮箱>
   ```

3. 提交 PR 前在本地运行 `bash scripts/quality_gate.sh`；如涉及 demo 或 README 样例，再运行 `python scripts/check_demo.py`。按 [PULL_REQUEST_TEMPLATE.md](.github/PULL_REQUEST_TEMPLATE.md) 填写变更内容、验证项和兼容性说明。
4. 等待 CI 的 Cangjie 1.0.5 LTS 和 1.2.0 STS 两个任务通过；评审意见修改后保持提交历史清晰。

缺陷和功能建议请使用仓库的 Issue 模板。安全问题不要公开提交 Issue，请按 [SECURITY.md](SECURITY.md) 私下报告。参与项目即表示同意遵守 [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md)。

## 许可证

除非另有说明，提交的贡献按项目的 [MIT License](LICENSE) 授权。当前项目不要求签署 CLA；请确保你有权提交所贡献的代码和文档。

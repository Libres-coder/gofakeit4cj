## 变更内容

<!-- 说明做了什么、为什么这样改；如果有关联 Issue，请写 Closes #... -->

## 验证

- [ ] `bash scripts/quality_gate.sh` 通过（构建、测试、覆盖率、cjlint）
- [ ] 新增或修改的行为有对应测试，逻辑代码行覆盖率保持 100%
- [ ] 如修改公开 API，已重新生成 `docs/api.md` 和 `docs/upstream-parity.md`
- [ ] 如修改 `examples/demo` 或 README 固定种子样例，已运行 `python scripts/check_demo.py`
- [ ] 用户可见变更已写入 `CHANGELOG.md` 的 `[未发布]`
- [ ] 如新增或调整 cjlint 豁免，已在 `scripts/cjlint_exemptions.json` 登记精确计数和原因
- [ ] 提交信息包含 `Signed-off-by: 姓名 <邮箱>`

## 补充说明

<!-- 兼容性影响、未覆盖的情况、需要评审特别关注的地方 -->

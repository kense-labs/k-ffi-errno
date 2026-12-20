# 有限域契约验证

- 实现提交 `6b40b6a3708c415aa16cf14b2680d5b79c145b03`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为原生错误边界捕获器，将 POSIX errno 分类为可重试/权限/资源缺失等语义类并清零线程错误槽。
- [独立判据及枚举](model.k) 生成 26 个观察值，期望为真的有 18 个，为假的有 8 个。
- 输入边界为errno 值 -1..24 与边界调用返回码共 40 组错误捕获与清零验证。
- 契约文件 SHA-256 为 `d26ec589117da6a379d4d0af4cb5d14c5bfa191c15c9696005d9979eaaff11dd`。

## 结果

```text
states: 51 generated, 26 distinct, 0 left on queue, depth 2
actions (times enabled): Done=25 Evaluate=25
VERDICT: PASS
states: 53 generated, 27 distinct, 0 left on queue, depth 2
actions (times enabled): Done=26 Evaluate=26
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `    if raw_errno < 0 || raw_errno > 255 {` 改为 `    if raw_errno <= 0 || raw_errno > 255 {` 后，第 4 号观察值出现反例。预期 1，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。

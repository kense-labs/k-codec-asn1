# 有限域契约验证

- 实现提交 `d89b129c6f65c315c4e76ff7d0003584885bd8b6`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为ASN.1 TLV 标签-长度-值解码器，解析类别位、构造位、高标签号与短/长定长编码，严格拒绝截断与越界读取。
- [独立判据及枚举](model.k) 生成 96 个观察值，期望为真的有 72 个，为假的有 24 个。
- 输入边界为覆盖短/长长度、4 种标签类、构造/原始位与截断载荷共 32 组样本。
- 契约文件 SHA-256 为 `9ae95391d5ba20fe10d494734634c9a25ae24f20218a696b4ce2a02c0f658f02`。

## 结果

```text
states: 191 generated, 96 distinct, 0 left on queue, depth 2
actions (times enabled): Done=95 Evaluate=95
VERDICT: PASS
states: 193 generated, 97 distinct, 0 left on queue, depth 2
actions (times enabled): Done=96 Evaluate=96
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `if val_off + vlen > buf.len {` 改为 `if val_off + vlen > buf.len + 4 {` 后，第 4 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。

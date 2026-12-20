# 有限域契约验证

- 实现提交 `67c2bf3dc758e4d9e140d9bc359df111fa0a7621`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为ASN.1 TLV 标签-长度-值解码器，解析类别位、构造位、高标签号与短/长定长编码，严格拒绝截断与越界读取。
- [独立判据及枚举](model.k) 生成 64 个观察值，期望为真的有 40 个，为假的有 24 个。
- 输入边界为覆盖短/长长度、4 种标签类、构造/原始位与截断载荷共 32 组样本。
- 契约文件 SHA-256 为 `ccda6a17785483fc4c6b0b1eae113ff9f4c3063dea5178f4033ab1c4db070859`。

## 结果

```text
states: 127 generated, 64 distinct, 0 left on queue, depth 2
actions (times enabled): Done=63 Evaluate=63
VERDICT: PASS
states: 129 generated, 65 distinct, 0 left on queue, depth 2
actions (times enabled): Done=64 Evaluate=64
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `if val_off + vlen > buf.len {` 改为 `if val_off + vlen > buf.len + 4 {` 后，第 4 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。

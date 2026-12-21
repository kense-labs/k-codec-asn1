# 抽象语法树接口草案

建议导入名为 `codec_asn1`。以下为讨论用伪签名，未承诺 K ABI。

```text
decode_tag(buf: const u8[:], out: Asn1Tlv&) -> i64
encode_len(vlen: i64, out: u8[>..]&) -> bool
encode_tlv(tag_class: i64, constructed: bool, tag_number: i64, value: const u8[:], out: u8[>..]&) -> bool
encode_bool(v: bool, out: u8[>..]&) -> bool
encode_octet_string(data: const u8[:], out: u8[>..]&) -> bool
encode_int(v: i64, out: u8[>..]&) -> bool
decode_int(buf: const u8[:], out: i64&, total_len: i64&) -> i64
asn1_diagnostic(rc: i64) -> const u8[:]
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 模式与二进制片段，首个夹具使用「为抽象语法树构造最小有效模式与二进制片段，调用 decode_tag。对照组覆盖空记录、未知字段和多字节整数」 |
| 成功 | 返回类型值与偏移，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。截断输入不得越界读取 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |

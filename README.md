# k-codec-asn1

K0270 · 抽象语法树 · **v0.1.1** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

ASN.1 TLV 标签-长度-值解码器，解析类别位、构造位、高标签号与短/长定长编码，严格拒绝截断与越界读取。

## 架构与安装

根门面 [`codec_asn1.k`](codec_asn1.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import codec_asn1;`：

```sh
k add kense-labs/k-codec-asn1 --version "^0.1.1"
k lock
k audit
```

## 本地验证与版本演进

[实现](codec_asn1.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：覆盖短/长长度、4 种标签类、构造/原始位与截断载荷共 32 组样本。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。

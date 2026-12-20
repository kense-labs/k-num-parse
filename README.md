# k-num-parse

K0175 · 数字字面量解析 · **v0.1.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

严格数字字面量解析器，支持 +/- 符号、0x/0b/0o 进制前缀与单下划线分组，拒绝连续/首尾下划线、非法数字与溢出。

## 架构与安装

根门面 [`num_parse.k`](num_parse.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import num_parse;`：

```sh
k add kense-labs/k-num-parse --version "^0.1.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](num_parse.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：枚举十进制/十六进制/二进制/八进制合法字面量及连续下划线/尾下划线/空前缀畸形串，核对解析值与拒绝边界。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。

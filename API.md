# 数字字面量解析接口草案

建议导入名为 `num_parse`。以下为讨论用伪签名，未承诺 K ABI。

```text
parse_number(src: const u8[:], out: i64&) -> i64
parse_with_meta(src: const u8[:], out: i64&, meta: ParseMeta&) -> i64
parse_u64(src: const u8[:], out: u64&) -> i64
parse_f64(src: const u8[:], out: f64&) -> i64
is_valid_number(src: const u8[:]) -> bool
parse_diagnostic(rc: i64) -> const u8[:]
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 带精度的数值，首个夹具使用「为数字字面量解析构造最小有效带精度的数值，调用 parse_number。对照组覆盖零、最小正数和边界值」 |
| 成功 | 返回数值与精度信息，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。溢出或精度不足时显式报告 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |

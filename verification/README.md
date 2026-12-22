# 有限域契约验证

- 实现提交 `d97b0beff6c2211a82a600553cf7ffee8053b58b`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为严格数字字面量解析器，支持 +/- 符号、0x/0b/0o 进制前缀与单下划线分组，拒绝连续/首尾下划线、非法数字与溢出。
- [独立判据及枚举](model.k) 生成 20 个观察值，期望为真的有 12 个，为假的有 8 个。
- 输入边界为枚举十进制/十六进制/二进制/八进制合法字面量及连续下划线/尾下划线/空前缀畸形串，核对解析值与拒绝边界。
- 契约文件 SHA-256 为 `a27d4e78099ba606f1102d09d7ef6961fd2ba15ca76e905ec6773d7a3f580cbb`。

## 结果

```text
states: 39 generated, 20 distinct, 0 left on queue, depth 2
actions (times enabled): Done=19 Evaluate=19
VERDICT: PASS
states: 41 generated, 21 distinct, 0 left on queue, depth 2
actions (times enabled): Done=20 Evaluate=20
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `    let max_abs: i64 = 1000000000000000;
    while i < src.len {
        let b = src[i];
        if b == 95 {
            if prev_under { return 1; }` 改为 `    let max_abs: i64 = 1000000000000000;
    while i < src.len {
        let b = src[i];
        if b == 95 {
            if false { return 1; }` 后，第 9 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。

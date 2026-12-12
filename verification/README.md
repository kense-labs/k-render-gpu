# 有限域契约验证

- 实现提交 `534d7c3709e1a9cb527378bbd71604ec11d51af1`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为单线程、单活动设备，传入同一个同步后端函数作为末参，返回所选适配器和 RGBA 逻辑字节数。测试将原始库源码与 internal/headless.k 放到独立临时目录，由 k run 使用 K 随附 gfx 和 ui 包。需图形设备及已安装或缓存的随附包，首次加载可能触发 K 自带 CMake 构建。实测 Metal 64×64，绘制两次并逐字节比较，边界遵循光栅化约定。显式模拟丢失后关闭重开，未测物理拔出、多 GPU 枚举或驱动显存计数。
- [独立判据及枚举](model.k) 生成 324 个观察值，期望为真的有 4 个，为假的有 320 个。
- 输入边界为三种设备状态、提交与完成序号各 0–2、票号 0–2、请求帧 0–3，枚举合法交付组合与旧票、未完成或过期帧拒绝。图形调用、像素对照和释放仅在端到端覆盖。
- 契约文件 SHA-256 为 `9595c46f80391a89929e3f1dc478acb59df22210630d7b12cf05adb6792f4a27`。

## 结果

```text
states: 647 generated, 324 distinct, 0 left on queue, depth 2
actions (times enabled): Done=323 Evaluate=323
VERDICT: PASS
states: 649 generated, 325 distinct, 0 left on queue, depth 2
actions (times enabled): Done=324 Evaluate=324
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `s.online && ticket == s.epoch` 改为 `ticket == s.epoch` 后，第 161 号观察值出现反例。预期 0，实际 1，后置条件 1。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。

# k-render-gpu

K1461 · 设备能力抽象 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

单线程、单活动设备，传入同一个同步后端函数作为末参，返回所选适配器和 RGBA 逻辑字节数。测试将原始库源码与 internal/headless.k 放到独立临时目录，由 k run 使用 K 随附 gfx 和 ui 包。需图形设备及已安装或缓存的随附包，首次加载可能触发 K 自带 CMake 构建。实测 Metal 64×64，绘制两次并逐字节比较，边界遵循光栅化约定。显式模拟丢失后关闭重开，未测物理拔出、多 GPU 枚举或驱动显存计数。

## 使用与验证

在消费项目运行 `k add kense-labs/k-render-gpu` 和 `k lock`，然后在源码中使用 `import render_gpu;`。

[实现](render_gpu.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

三种设备状态、提交与完成序号各 0–2、票号 0–2、请求帧 0–3，枚举合法交付组合与旧票、未完成或过期帧拒绝。图形调用、像素对照和释放仅在端到端覆盖。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。

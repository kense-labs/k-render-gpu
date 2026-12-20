# k-render-gpu

K1461 · 设备能力抽象 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

单线程、单活动设备，传入同一个同步后端函数作为末参，返回所选适配器和 RGBA 逻辑字节数。测试将原始库源码与 internal/headless.k 放到独立临时目录，由 k run 使用 K 随附 gfx 和 ui 包。需图形设备及已安装或缓存的随附包，首次加载可能触发 K 自带 CMake 构建。实测 Metal 64×64，绘制两次并逐字节比较，边界遵循光栅化约定。显式模拟丢失后关闭重开，未测物理拔出、多 GPU 枚举或驱动显存计数。

## 架构与安装

根门面 [`render_gpu.k`](render_gpu.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import render_gpu;`：

```sh
k add kense-labs/k-render-gpu --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](render_gpu.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：三种设备状态、提交与完成序号各 0–2、票号 0–2、请求帧 0–3，枚举合法交付组合与旧票、未完成或过期帧拒绝。图形调用、像素对照和释放仅在端到端覆盖。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。

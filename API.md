# 设备能力抽象接口草案

建议导入名为 `render_gpu`。以下为讨论用伪签名，未承诺 K ABI。

```text
enumerate_adapters(input, options) -> Result
gpu_diagnostic(error) -> Diagnostic
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 设备能力与绘制指令，首个夹具使用「为设备能力抽象构造最小有效设备能力与绘制指令，调用 enumerate_adapters。对照组覆盖重复绘制同一测试三角形」 |
| 成功 | 返回离屏结果与资源状态，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。设备丢失后停止使用失效资源 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |

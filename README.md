# Timing

一个轻量的 macOS 菜单栏循环计时器。

Timing 以固定的 45 分钟工作和 15 分钟休息循环运行。工作期间只在菜单栏显示剩余时间；休息时在当前屏幕顶部显示一个黑色翻页倒计时。

## 实际运行效果

<img src="docs/readme/menu-bar-running.png" alt="Timing 在 macOS 菜单栏中显示剩余时间" width="58">

## 当前功能

- 固定 45 分钟工作、15 分钟休息
- 左键开始、暂停和继续
- 暂停时使用系统橙色数字
- 右键重新开始、停止和退出
- 休息时显示置顶且穿透点击的翻页倒计时
- 睡眠唤醒后按实际时间校正当前阶段
- 不保存运行状态、历史或个人数据

## 设计预览

| 未开始 | 工作中 | 已暂停 |
| --- | --- | --- |
| ![未开始](docs/design-previews/JYQ51.png) | ![工作中](docs/design-previews/k1ioA.png) | ![已暂停](docs/design-previews/fjbVW.png) |

## 系统要求

- macOS 14 或更高版本
- Apple Command Line Tools 或 Xcode 提供的 Swift 5.10 兼容工具链

## 构建

```bash
./scripts/swift-safe build
```

生成可双击的本地应用：

```bash
./scripts/build-app.sh
open .build/Timing.app
```

本地应用使用临时签名，适合自行构建和运行，不是经过 Apple 公证的公开发行包。

## 测试

```bash
./scripts/swift-safe run TimingCoreTests
```

## 隐私

Timing 不需要账号或网络连接，不读取日历，也不保存计时记录。

## 许可证

这是一个源码公开（source-available）项目，不属于 OSI 定义的开源软件。源代码依照 [PolyForm Noncommercial License 1.0.0](LICENSE) 提供，可用于许可证定义的非商业用途；商业使用需要另行获得授权。

# 快速汇率换算 (Fast Exchange)

一款轻量级 macOS 汇率换算工具，支持多种常用货币之间的实时换算。

## 支持货币

USD、EUR、AED、CNY、HKD、TWD

## 功能特性

- 实时获取汇率数据
- 输入金额后即时显示所有货币的换算结果
- 支持中英文界面切换
- 离线时使用默认汇率

## 系统要求

- macOS 14.0+
- Swift 5.9+

## 构建与运行

### GUI 应用

```bash
./build_app.sh
open 快速汇率.app
```

### 命令行工具 (macOS/Linux)

```bash
swift build -c release --product FastExchangeCLI
.build/release/FastExchangeCLI
```

### Windows (仅命令行工具)

1. 安装 [Swift for Windows](https://www.swift.org/install/windows/)（需要 Swift 5.9+）
2. 安装 Visual Studio 2022，勾选"使用 C++ 的桌面开发"工作负载
3. 打开 **x64 Native Tools Command Prompt for VS 2022**，执行：

```cmd
swift build -c release --product FastExchangeCLI
.build\release\FastExchangeCLI.exe
```

> 注意：GUI 应用 (FastExchange) 依赖 SwiftUI，仅支持 macOS。Windows 上只能使用命令行版本。

## 项目结构

```
Sources/
├── FastExchangeCore/    # 核心库（汇率引擎、网络请求、ViewModel）
├── FastExchangeApp/     # SwiftUI macOS 应用
└── FastExchangeCLI/     # 命令行工具
```

## 许可证

MIT

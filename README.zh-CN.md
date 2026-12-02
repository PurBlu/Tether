# Tether

<img src="assets/icon/app_icon.png" width="112" alt="Tether 图标">

[English](README.md) | [简体中文](README.zh-CN.md)

Tether 通过经典蓝牙 HID 协议，将 Android 手机作为 macOS 的无线键盘与触控板使用。
在 Mac 端无需安装任何客户端、驱动或网络服务，系统会将其识别为一组标准的蓝牙键盘与鼠标设备。

- **运行环境：** Android 9（API 28）及以上
- **目标主机：** macOS 12 及以上
- **界面语言：** 英文、简体中文（默认跟随系统，可手动指定）

---

## 项目简介

应用通过 Android `BluetoothHidDevice` API 注册一个复合 HID 设备（鼠标、键盘、消费类控制），
将输入报告实时发送至已配对的 Mac。全部输入处理均在手机端完成，Mac 仅接收标准 HID 报告，
因此无需安装软件，也不受系统更新影响。

## 功能特性

| 模块 | 能力 |
| --- | --- |
| 指针 | 8 位兼容型鼠标报告；子像素累积；16 毫秒节流；增益 0.2×–8×，并支持基于速度的加速曲线 |
| 手势 | 单指滑动、轻点左键、连点双击、双指滚动、双指轻点右键 |
| 键盘 | 21 项 macOS 常用快捷键、自由文本输入、独立回车键 |
| 中文输入 | 借助 macOS 的「Unicode 十六进制输入」输入法实现 |
| 媒体键 | 音量增减、播放/暂停、静音，并提供 F 键兼容模式 |
| 校准 | 四方向引导式校准，自动识别并修正轴序与方向 |
| 诊断 | 应用内事件日志（最近 100 条），支持一键复制，覆盖指针输入、发送报告与连接事件 |
| 连接 | 前台服务维持 HID 注册，锁屏后连接不中断；指数退避重连；主动断开不会被自动恢复 |

## 环境要求

**手机**

- Android 9（API 28）及以上，且蓝牙协议栈支持 HID Device 角色
- 蓝牙权限：`BLUETOOTH_CONNECT`、`BLUETOOTH_SCAN`（Android 12 及以上）
- 通知权限（Android 13 及以上），用于维持锁屏期间连接的前台服务

**Mac**

- macOS 12 及以上
- 蓝牙已开启

## 安装

### 方式一：安装已发布的版本

1. 打开 [Releases](https://github.com/PurBlu/Tether/releases) 页面。
2. 下载 `Tether-1.0.0.apk` 并传输至手机。
3. 按系统提示允许「安装未知来源应用」后完成安装。
4. 首次启动时授予蓝牙权限与通知权限。

### 方式二：从源码构建

```bash
git clone https://github.com/PurBlu/Tether.git
cd Tether
flutter pub get
flutter build apk --release
```

构建产物位于 `build/app/outputs/flutter-apk/app-release.apk`。

### 方式三：下载持续集成产物

每次推送至 `main` 分支都会触发 `Build Tether APK` 工作流。在 **Actions** 页面打开最近一次运行，
下载 `Tether-APK` 产物即可。

## 配对

连接由 Mac 主动发起，手机端仅负责「可被发现」。

1. 在 Tether 中进入「设备」页，点击「开启配对模式」。
2. 在系统弹窗「允许被附近设备发现」中选择允许。
3. 在 Mac 上打开「系统设置 → 蓝牙」。
4. 在设备列表中选择 **Tether**。
5. 在 Mac 上接受配对请求；若手机通知栏同时出现配对请求，请一并允许。

配对完成后，只要前台服务处于运行状态，Mac 在锁屏或休眠结束后会自动重新连接。

## 使用说明

### 触摸板

| 手势 | 操作 |
| --- | --- |
| 单指滑动 | 移动指针 |
| 单指轻点 | 左键单击 |
| 连续轻点两次 | 双击 |
| 双指滑动 | 滚动 |
| 双指轻点 | 右键单击 |

### 键盘

文本框内容将以 HID 键码序列发送至 Mac 当前焦点。快捷键区覆盖复制、粘贴、剪切、撤销、重做、
全选、保存、查找、关闭窗口、退出、隐藏、切换应用、切换窗口、聚焦搜索、切换输入法、锁屏、
强制退出、截图与行首行尾导航。文本框下方设有独立的**回车**键，便于快速确认。

### 中文输入

HID 键盘报告无法承载任意 Unicode 文本，因此中文输入依赖 macOS 输入法完成转换：

1. 在 Mac 上打开「系统设置 → 键盘 → 输入法 → 编辑」。
2. 添加「Unicode 十六进制输入」。
3. 切换至该输入法。
4. 在 Tether 的「键盘」页启用「Unicode Hex 模式」。
5. 输入文本并发送，每个字符约耗时 0.2 秒。

该输入法不支持基本多文种平面之外的字符（例如多数表情符号）。

### 媒体键

媒体键默认发送消费类控制报告。若 Mac 无响应，可在「设置」中启用「媒体键改用 F 键」，
改为发送 F10/F11/F12/F14。

### 指针校准

进入「设置 → 指针校准」。向导会在四个方向上各移动 40 像素，并询问指针的实际移动方向。
检测到偏差时，应用会自动应用相应的轴向开关并立即复测以确认修正结果。若两次自动修正仍未生效，
可在向导中手动调整开关。

## 配置项

| 设置项 | 取值范围 / 默认值 | 说明 |
| --- | --- | --- |
| 指针速度 | 0.2×–8×，默认 1.6× | 基础倍率。滑杆为指数映射，低区间便于精细调节，高区间最高可达 8× |
| 指针加速 | 0–2，默认 1.0 | 基于移动速度的增益。低于 500 像素/秒时不加速；高于 2000 像素/秒时增益达到 `1 + 加速值` |
| 滚动速度 | 0.3–3.0，默认 1.0 | 单位手指位移对应的滚动距离 |
| 反转滚动 | 关闭 | 反向滚动方向 |
| 交换 X/Y 轴 | 关闭 | 适用于坐标系转置的设备 |
| 反转 X / Y 轴 | 关闭 | 适用于水平或垂直方向相反的设备 |
| 锁屏保持连接 | 开启 | 连接期间运行前台服务并持有唤醒锁 |
| 保持屏幕常亮 | 关闭 | 使用期间阻止手机息屏 |
| 启动时自动重连 | 开启 | 仅在冷启动时尝试一次；主动断开的连接不会被自动恢复 |
| Unicode Hex 模式 | 关闭 | 通过 macOS 的 Unicode 十六进制输入法输入中文 |
| 媒体键改用 F 键 | 关闭 | 媒体键无响应时的兼容方案 |

## 架构说明

```
lib/
├─ main.dart                 应用入口、Provider 装配、主题与本地化
├─ core/
│  ├─ pointer_engine.dart    16 毫秒节流、子像素累积、点击与滚动
│  ├─ hid_channel.dart       MethodChannel / EventChannel 封装
│  ├─ keycodes.dart          HID 用途表、快捷键定义、Unicode Hex 编码
│  ├─ sender.dart            快捷键、媒体键与文本发送
│  ├─ settings.dart          持久化设置模型
│  └─ app_log.dart           有界事件日志
├─ state/link_state.dart     连接状态的唯一数据源
└─ ui/                       主题、导航骨架、四个页面、校准向导与通用组件

_native/                     Kotlin 源码，构建时注入生成的 Android 工程
android/                     Android 宿主工程（HID 控制器、前台服务）
tool/patch_android.py        对生成的 Android 工程执行幂等配置补丁
```

### HID 报告描述符

单一复合设备对外暴露三个报告 ID：

| 报告 ID | 类型 | 载荷 |
| --- | --- | --- |
| 1 | 鼠标（兼容引导协议） | `buttons(1) x(1) y(1) wheel(1)`，相对值，−127…127 |
| 2 | 键盘 | `modifiers(1) reserved(1) keys(6)` |
| 3 | 消费类控制 | `usage(2)`，小端序，0…1023 |

### 指针处理流程

1. 触摸事件先累加至 `double` 变量，此阶段不发送任何数据。
2. 每 16 毫秒由定时器取出整数部分，余数保留在累加器中，避免慢速移动被截断、快速移动被进位放大。
3. 轴向映射（交换、反转）在累加之前应用；±127 钳制在取值之后应用，超出部分回填至累加器。
4. 单次节拍最多发送三帧，使高倍率下仍保持跟手，同时不越过 8 位报告范围。
5. 手指抬起时清空累加器，避免松手后残余位移继续推动指针。

### 连接生命周期

HID 注册由前台服务持有，而非依附于 Activity，因此锁屏与应用重建均不会中断注册。链路断开时，
应用按 0.8 秒至 20 秒的指数退避重新注册，最多六次，且**不会调用 `unregisterApp`** —— 注销会使
Mac 侧的 SDP 缓存失效，导致必须重新配对。仅「主动断开」会注销应用，并由状态标记阻断全部自动恢复路径。

## 开发

**工具链**

- Flutter 3.35 及以上（stable 渠道）
- JDK 17
- Android SDK（`compileSdk 36`）

**常用命令**

```bash
flutter pub get          # 解析依赖
flutter analyze          # 静态分析
flutter build apk --release
```

**签名配置**

发布构建从 `android/key.properties` 读取签名信息，该文件不纳入版本控制：

```properties
storeFile=/absolute/path/to/tether-release.p12
storePassword=********
keyAlias=tether
keyPassword=********
storeType=PKCS12
```

若该文件不存在，发布构建将退回 debug 签名，此类产物仅供本地验证，不可用于分发。

**持续集成**

`.github/workflows/build.yml` 在每次推送至 `main` 时构建发布版 APK 并上传为产物。签名信息通过
仓库 Secrets 注入：`TETHER_KEYSTORE_B64`、`TETHER_STORE_PASSWORD`、`TETHER_KEY_ALIAS`、
`TETHER_KEY_PASSWORD`。

## 故障排查

| 现象 | 处理方式 |
| --- | --- |
| Mac 蓝牙列表中没有该设备 | 确认已在应用中开启配对模式并接受了系统弹窗；手机需处于「可被发现」状态，而非扫描状态 |
| 停留在「已配对未连接」 | 在 Mac 蓝牙列表中移除该设备后重新配对 |
| 指针无响应 | 确认「设备」页显示已连接，然后运行校准向导 |
| 指针方向异常 | 运行校准向导，轴序与方向将被自动修正 |
| 媒体键无响应 | 在设置中启用「媒体键改用 F 键」 |
| 无法输入中文 | 在 Mac 上添加并切换至「Unicode 十六进制输入」，然后在应用中启用 Unicode Hex 模式 |
| 锁屏后连接中断 | 保持「锁屏保持连接」开启，并允许应用发送通知 |

## 本地化

界面提供英文与简体中文两种语言。文案存放于 `lib/l10n/app_en.arb` 与 `lib/l10n/app_zh.arb`，
Dart 绑定由 `flutter gen-l10n` 在 `flutter pub get` 与 `flutter build` 期间生成。

```bash
flutter gen-l10n    # 重新生成 lib/l10n/app_localizations*.dart
```

`app_en.arb` 为模板文件，新增文案须先写入该文件。如需增加语言，在 `lib/l10n` 下新增
`app_<code>.arb`，并在 `lib/main.dart` 的 `supportedLocales` 中登记。前台服务通知同样遵循
应用内语言设置。

## 贡献

欢迎提交 Issue 与 Pull Request。提交前请先执行 `flutter analyze`，并保持每次改动聚焦单一问题。
涉及行为变更时，请在说明中注明受影响的 gesture、设置项或连接路径。

## 许可证

本项目基于 [MIT License](LICENSE) 发布。

## 声明

Tether 为独立项目，与 Apple Inc. 无隶属、认可或赞助关系。macOS 是 Apple Inc. 的商标，
Bluetooth 是 Bluetooth SIG 的注册商标。

<h4 align="right"><a href="README.md">English</a> | <strong>简体中文</strong></h4>
<p align="center">
    <img src=assets/icon/app_icon.png width=138/>
</p>
<h1 align="center">Tether</h1>
<p align="center"><strong>Tether 通过经典蓝牙 HID 协议，将 Android 手机作为 macOS 的无线键盘与鼠标使用。Mac 会将手机识别为一组标准的蓝牙键盘与触控板设备，无需安装客户端、驱动或建立网络连接。</strong></p>

<p align="center"><strong>运行环境：Android 9（API 28）及以上</strong></p>
<p align="center"><strong>目标主机：macOS 12 及以上</strong></p>

## 项目简介

应用通过 Android `BluetoothHidDevice` API 注册一个复合 HID 设备（鼠标、键盘与消费类控制），并将输入报告发送至已配对的 Mac。全部输入处理均在手机端完成，Mac 仅接收标准 HID 报告，因此无需安装软件，也不受系统更新影响。

## 界面截图

| 触摸板 | 键盘 |
| --- | --- |
| <img width="1190" height="2484" alt="Screenshot_2026-12-03-23-01-28-538_com tether-edit" src="https://github.com/user-attachments/assets/0223575d-82c0-44a4-9b49-6e1a721a9a20" /> | <img width="1190" height="2484" alt="Screenshot_2026-12-03-23-03-01-948_com tether-edit" src="https://github.com/user-attachments/assets/43a7e53d-4a47-41be-b347-93486700b960" /> |

| 设备 | 设置 |
| --- | --- |
| <img width="1190" height="2484" alt="Screenshot_2026-12-03-23-02-17-643_com tether-edit" src="https://github.com/user-attachments/assets/f2bbb953-5e29-44ad-b4c9-d73e1bf3683a" /> | <img width="1190" height="2484" alt="Screenshot_2026-12-03-23-02-26-376_com tether-edit" src="https://github.com/user-attachments/assets/4beec5cd-266f-422e-824e-15587c1aa938" /> |

## 功能特性

| 模块 | 能力 |
| --- | --- |
| 指针 | 8 位兼容型鼠标报告、子像素累积、16 毫秒报告节流；增益 0.2×–8× 可调，并支持基于速度的加速曲线 |
| 手势 | 单指滑动、轻点左键、连点双击、双指滚动、双指轻点右键 |
| 键盘 | 21 项 macOS 快捷键、自由文本输入、独立 Return 键 |
| 中文输入 | 借助 Unicode 十六进制输入法实现（需在 macOS 中启用同名输入源） |
| 媒体键 | 音量增减、播放/暂停、静音，并提供 F 键兼容模式 |
| 校准 | 四方向引导式校准，自动识别并修正轴序与方向 |
| 诊断 | 应用内事件日志（最近 100 条），支持一键复制，覆盖指针输入、发送报告与连接事件 |
| 连接 | 前台服务维持 HID 注册，锁屏后连接保持；指数退避重连；主动断开不会被自动覆盖 |

## 环境要求

**手机**

- Android 9（API 28）及以上，且蓝牙协议栈支持 HID Device 角色
- 蓝牙权限：`BLUETOOTH_CONNECT`、`BLUETOOTH_SCAN`（Android 12 及以上）
- 通知权限（Android 13 及以上），用于维持锁屏期间连接的前台服务

**Mac**

- macOS 12 及以上
- 蓝牙已开启

## 从源码构建

```bash
git clone https://github.com/PurBlu/Tether.git
cd Tether
flutter pub get
flutter build apk --release
```

构建产物位于 `build/app/outputs/flutter-apk/app-release.apk`。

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

文本框内容将以 HID 键码序列发送至 Mac 当前焦点。快捷键区覆盖复制、粘贴、剪切、撤销、重做、全选、保存、查找、关闭窗口、退出、隐藏、切换应用、切换窗口、聚焦搜索、切换输入法、锁屏、强制退出、截图与行首行尾导航。文本框下方设有独立的 **Return** 键，用于快速确认。

### 中文输入

HID 键盘报告无法承载任意 Unicode 文本，因此中文输入依赖 macOS 输入法完成转换：

1. 在 Mac 上打开 **系统设置 → 键盘 → 输入法 → 编辑**。
2. 添加 **Unicode 十六进制输入**。
3. 切换至该输入法。
4. 在 Tether 的「键盘」页启用 **Unicode Hex 模式**。
5. 输入文本并发送，每个字符约耗时 0.2 秒。

该输入法不支持基本多文种平面之外的字符，例如多数表情符号。

### 媒体键

媒体键默认发送消费类控制报告。若 Mac 无响应，可在「设置」中启用 **媒体键改用 F 键**，改为发送 F10/F11/F12/F14。

### 指针校准

打开 **设置 → 一键指针校准向导**。向导会在四个方向上各移动固定 40 像素，并询问指针的实际移动方向。检测到偏差时，应用会自动应用相应的轴向开关并复测以确认修正结果。若两次自动修正仍未收敛，可手动调整开关。

## 配置项

| 设置项 | 取值范围 / 默认值 | 说明 |
| --- | --- | --- |
| 指针速度 | 0.2×–8×，默认 1.6× | 基础倍率。滑杆为指数映射：低区间便于精细调节，高区间最高可达 8× |
| 指针加速 | 0–2，默认 1.0 | 基于移动速度的增益。低于 500 像素/秒时不加速；高于 2000 像素/秒时增益达到 `1 + 加速值` |
| 滚动速度 | 0.3–3.0，默认 1.0 | 单位手指位移对应的滚动距离 |
| 反转滚动方向 | 关闭 | 反向滚动方向 |
| 交换 X / Y 轴 | 关闭 | 适用于坐标系转置的设备 |
| 反转 X / Y 轴 | 关闭 | 适用于水平或垂直方向相反的设备 |
| 锁屏后保持连接 | 开启 | 连接期间运行前台服务并持有部分唤醒锁 |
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
└─ ui/                       主题、导航骨架、四个页面、引导向导与通用组件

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
2. 每 16 毫秒由定时器取出整数部分，余数保留在累加器中，使慢速移动不被截断、快速移动不被进位放大。
3. 轴向映射（交换、反转）在累加之前应用；±127 钳制在取值之后应用，超出部分回填至累加器。
4. 单次节拍最多发送三帧，使高倍率下保持跟手，同时不越过 8 位报告范围。
5. 手指抬起时清空累加器，避免松手后残余位移继续推动指针。

### 连接生命周期

HID 注册由前台服务持有，而非依附于 Activity，因此锁屏与应用重建均不会中断注册。链路断开时，应用按 0.8 秒至 20 秒的指数退避重新注册，最多六次，且不会调用 `unregisterApp` —— 注销会使 Mac 侧的 SDP 缓存失效并被迫重新配对。仅「主动断开」会注销应用，并由状态标记阻断全部自动恢复路径。

## 开发

**工具链**

- Flutter 3.35 及以上（stable 渠道）
- JDK 17
- Android SDK，`compileSdk 36`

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

若该文件不存在，发布构建将退回 debug 签名，此类产物仅供本地验证。

**持续集成**

`.github/workflows/build.yml` 在每次推送至 `main` 时构建发布版 APK 并上传为产物。签名信息通过仓库 Secrets 注入：`TETHER_KEYSTORE_B64`、`TETHER_STORE_PASSWORD`、`TETHER_KEY_ALIAS`、`TETHER_KEY_PASSWORD`。

## 贡献

欢迎提交 Issue 与 Pull Request。提交前请执行 `flutter analyze`，并保持每次改动聚焦单一问题。涉及行为变更时，请在说明中注明受影响的手势、设置项或连接路径。

## 许可证

本项目基于 [MIT License](LICENSE) 发布。

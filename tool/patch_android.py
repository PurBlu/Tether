#!/usr/bin/env python3
"""把 Tether 需要的原生配置补进 Flutter 生成的 android/ 工程。

全部幂等，可重复执行：
1. minSdk 提到 28（BluetoothHidDevice 的最低要求）
2. AndroidManifest 补蓝牙 / 前台服务 / 通知权限
3. 注册 HidService（前台服务，锁屏保活用）
4. app 名称改成 Tether
"""
import pathlib
import re
import sys

ROOT = pathlib.Path("android")
if not ROOT.exists():
    sys.exit("找不到 android/ 目录")

PERMS = [
    '<uses-permission android:name="android.permission.BLUETOOTH" android:maxSdkVersion="30" />',
    '<uses-permission android:name="android.permission.BLUETOOTH_ADMIN" android:maxSdkVersion="30" />',
    '<uses-permission android:name="android.permission.BLUETOOTH_CONNECT" />',
    '<uses-permission android:name="android.permission.BLUETOOTH_SCAN" />',
    '<uses-permission android:name="android.permission.WAKE_LOCK" />',
    '<uses-permission android:name="android.permission.FOREGROUND_SERVICE" />',
    '<uses-permission android:name="android.permission.FOREGROUND_SERVICE_CONNECTED_DEVICE" />',
    '<uses-permission android:name="android.permission.POST_NOTIFICATIONS" />',
    '<uses-feature android:name="android.hardware.bluetooth" android:required="true" />',
]

SERVICE = (
    '        <service\n'
    '            android:name=".HidService"\n'
    '            android:exported="false"\n'
    '            android:foregroundServiceType="connectedDevice" />'
)

changed = []

# 1) minSdk 28
for name in ("app/build.gradle.kts", "app/build.gradle"):
    p = ROOT / name
    if not p.exists():
        continue
    t = p.read_text()
    before = t
    t = re.sub(r"minSdk\s*=\s*flutter\.minSdkVersion", "minSdk = 28", t)
    t = re.sub(r"minSdkVersion\s+flutter\.minSdkVersion", "minSdkVersion 28", t)
    t = re.sub(r"minSdk\s*=\s*21", "minSdk = 28", t)
    t = re.sub(r"minSdkVersion\s+21", "minSdkVersion 28", t)
    if t != before:
        p.write_text(t)
        changed.append(f"{name}: minSdk -> 28")

# 2~4) Manifest
m = ROOT / "app/src/main/AndroidManifest.xml"
t = m.read_text()

missing = [p for p in PERMS if p.split('android:name="')[1].split('"')[0] not in t]
if missing:
    block = "\n".join("    " + line for line in missing)
    if "<application" not in t:
        sys.exit("AndroidManifest 结构异常，找不到 <application")
    t = t.replace("<application", block + "\n\n    <application", 1)
    changed.append(f"AndroidManifest: +{len(missing)} 条权限")

if "HidService" not in t:
    t = t.replace("    </application>", SERVICE + "\n    </application>", 1)
    changed.append("AndroidManifest: +HidService 前台服务")

t = t.replace('android:label="tether"', 'android:label="Tether"')
m.write_text(t)

print("已完成补丁：")
for c in changed or ["（无需修改，配置已就绪）"]:
    print("  -", c)

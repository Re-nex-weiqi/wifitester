# WiFi 产测台（WifiTester）

Android 14 / 非 Root / WPA2 开发板 AP 的**串行**批量连接 + 自检 + 只记 PASS 的产测工具。

## 编译
Android Studio Hedgehog+ 打开本目录，JDK 17，`assembleDebug` 即可，产物
`app/build/outputs/apk/debug/app-debug.apk`。

## 权限（首次启动会申请）
- `NEARBY_WIFI_DEVICES`（Android 13+ 连接附近 Wi-Fi 必需）
- `ACCESS_FINE_LOCATION`（扫描结果必需，Android 14 仍强制）
- `POST_NOTIFICATIONS`（前台服务通知）
- 定位开关也要打开，否则 `getScanResults()` 返回空

## 三种批量模式
| 模式 | 行为 |
|---|---|
| 配对 | SSID 第 i 行 配 密码第 i 行 |
| 固定 SSID × 批量密码 | 一个 SSID 依次试 N 个密码 |
| 固定密码 × 批量 SSID | N 块板同一密码 |

## 流程
扫描 → 点列表项 / "补一个扫描到的" 追加到 SSID 框 → 填密码 → 开始串行
→ 连上后 GET `http://网关/probePath`，2xx 判 PASS → 仅 PASS 写入 CSV

CSV 路径（免存储权限）：
```
/sdcard/Android/data/com.lab.wifitester/files/Download/wifitest_pass_yyyyMMdd_HHmmss.csv
```
列：`time,ssid,password,gateway,http,resp,cost_ms,rssi`

## Android 14 已知限制（非 Root 无法绕过）
1. 每个新 SSID 首次连接弹系统确认框；同 SSID 之后不弹。用户点"忽略"后下次会再弹。
2. `requestNetwork` 是前台语义，APP 退后台可能被断开 → 已用前台服务 + WakeLock 保活。
3. 开发板 AP 无外网，必须在 NetworkRequest 里 `removeCapability(NET_CAPABILITY_INTERNET)`，否则一直 onUnavailable。
4. 明文 HTTP 需 `android:usesCleartextTraffic="true"`（已配）。
5. 单机单 wlan0，同一时刻只能挂 1 个 BSSID，真并发需 `isStaConcurrencyForLocalOnlyConnectionsSupported()` 为 true 的机型或改用多 USB 网卡 + 主机方案。

## 板子没有 HTTP 服务怎么办
把自检路径留空，或自行在 `Probe` 里改用 `Probe.tcp()`（连网关指定端口成功即 PASS）。

## 扩射频板
只往 SSID 框多贴行即可，无需改代码。

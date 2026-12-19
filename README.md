# 4ifir-cn-overlay

4IFIR 中文界面 overlay（libtesla）。平替原版 4IFIR.ovl 的 UI，界面全中文，
读写同一份 `/config/4IFIR/config.ini`，并通过 IPC 连接后台 `4ifir` 服务做实时控制。

## 架构（逆向结论）

- 4IFIR.ovl 只是 UI 客户端；超频/电压控制由后台 `4ifir` 服务承担（Horizon-OC 系，Atmosphere 侧加载）。
- overlay 通过 IPC 命令族与该服务通信：`IpcGetConfigValues` / `IpcSetConfigValues` / `IpcGetProfiles` / `IpcSetProfiles` / `IpcSetOverride` / `IpcSetMemTimings` / `IpcSetEnabled` / `IpcGetFrequencyTable` 等。
- 配置直读直写 `/config/4IFIR/config.ini`（`[values]` 段）+ `/config/4IFIR/magnum.ini`（CPU 频率表）。

## 快速编译（GitHub Actions，推荐）

本机无法安装 devkitPro 时，用 GitHub Actions 云端编译：

1. 在 GitHub 创建新仓库（如 `4ifir-cn-overlay`）
2. 上传本目录所有文件（含 `.github/workflows/build.yml`）
3. push 后 Actions 自动运行，编译产物 `4ifir-cn-overlay.ovl` 作为 artifact 下载

工作流会自动：安装 devkitPro → 安装 libtesla → make → 上传 artifact。

## 本地编译

需先安装 devkitPro：
```bash
# Linux/WSL
wget https://apt.devkitpro.org/install-devkitpro-pacman
chmod +x install-devkitpro-pacman
sudo ./install-devkitpro-pacman
sudo dkp-pacman -S libtesla

# 编译
make
# 产物：build/4ifir-cn-overlay.ovl
```

## 部署

把编译出的 `4ifir-cn-overlay.ovl` 放到 SD 卡 `switch/.overlays/`，开机生效。
与原版 `4IFIR.ovl` 二选一（同名冲突），或改名后通过 overlay 菜单选择。

## 待完成（逆向缺口）

- **IPC 请求码**：命令名已确认（13 条），但每条命令的数值请求码与请求体结构
  需从 4IFIR.ovl 的 IPC 分发表反汇编取得。离线 capstone 搜索未果——二进制使用
  非标准 NRO 格式（16 字节自定义前缀 + NRO0@0x10），text 段内未找到 SVC #108
  （svcSendRequest），可能通过 shared memory 通知机制间接调用。
  **建议**：用 Ghidra/IDA Pro 加载（需先修复 NRO 头为标准格式），定位 IPC 分发表。
- 完整版 4IFIR 还含 EMC 时序、OLED DDI 探索器、音频均衡器、USB PD 探测等子菜单，
  中文对照表已补全（见 `2026-12-18_4IFIR中文对照表.html` 第七至十二节）。

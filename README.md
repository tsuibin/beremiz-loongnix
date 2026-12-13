# Beremiz for Loongnix Server (loongarch64)

Beremiz IEC 61131-3 PLC 开发环境与运行时的 **Loongnix Server 23.3 / loongarch64** 原生 RPM 包。

Beremiz 是遵循 IEC 61131-3 的开源自动化 IDE（GPLv2+），含 Python 参考运行时（LGPLv2+）与
C++ 运行时（GPLv3+）。本包从源码在 Loongnix 上原生编译，包含图形 IDE、CLI、无头运行时服务和
MatIEC 编译器，是龙架构上自主可控的虚拟 PLC / 软 PLC 方案。

源码仓库：[beremiz/beremiz](https://github.com/beremiz/beremiz)（本包基于 v1.6.2）。

---

## 1. 包内容

单个 RPM：`beremiz-1.6.2-1.lns23.loongarch64.rpm`

- `beremiz` — IDE 启动器（需 X display；无头服务器配 Xvfb 使用）
- `beremiz-cli` — 命令行工具，构建工程 / 控制运行时
- `beremiz-service` — 无头 PLC 运行时服务（ERPC，默认端口 61194）
- `iec2c` / `iec2iec` — MatIEC IEC 61131-3 → C 编译器
- `/usr/share/beremiz/` — Beremiz 1.6.2 源码与模块
- `/usr/lib64/python3.11/site-packages/` — Python 运行时与依赖（含 wxPython 4.2.4）
- `/usr/lib64/libwx_*` — wxWidgets 3.2.8 运行库（源码编译）

依赖（系统层）：python3、gtk3、libsecret、gstreamer1，以及 Loongnix 源内的
python3-twisted、python3-pyOpenSSL、python3-cryptography、python3-lxml、python3-service-identity。
其余 Python 依赖（erpc / nevow / sslpsk / wxGlade / autobahn / zeroconf 等）已随包附带。

## 2. 安装

```bash
sudo dnf install ./beremiz-1.6.2-1.lns23.loongarch64.rpm
```

`dnf` 会自动从 Loongnix 源补齐系统依赖。若本地已具备依赖，也可 `rpm -ivh`。

校验（rpm 自带 SHA256，见 SHA256SUMS）：

```bash
sha256sum -c SHA256SUMS
```

## 3. 使用

### 3.1 IDE（图形界面）

有桌面环境时直接：

```bash
beremiz
```

无头服务器用 Xvfb：

```bash
sudo dnf install xorg-x11-server-Xvfb
Xvfb :99 -screen 0 1280x1024x24 &
DISPLAY=:99 beremiz
```

### 3.2 无头运行时服务

```bash
beremiz-service -p 61194 -i 0.0.0.0 -x 0 /var/lib/beremiz/workdir
```

然后在 IDE 的工程设置里把 URI 指向 `ERPC://<主机IP>:61194`，即可远程下载并运行 PLC 程序。

### 3.3 命令行编译 IEC 61131-3 程序

```bash
iec2c -I /usr/share/matiec/lib -T /tmp/gen myprogram.st
# 生成 POUS.c / POUS.h，再由 Beremiz 工具链编成本地机器码
```

### 3.4 CLI

```bash
beremiz-cli --help
```

## 4. 从源码构建

见 [`docs/BUILD-REPORT.md`](docs/BUILD-REPORT.md) 与 `scripts/`。要点：

- 工具链：gcc/g++ 12.3、meson/ninja、flex/bison、cmake — 来自 Loongnix 源，用
  `dnf download` + `rpm2cpio` 解到 userspace sysroot（非 root 构建）。
- wxWidgets 3.2.8 / wxPython 4.2.4 源码编译（Loongnix 源无 wxPython 包）。
- MatiEC 1.6.2 源码编译（CMake + bison/flex/m4）。
- Python 依赖：系统已有模块用 Loongnix 原生 RPM，缺失的纯 Python 模块用 pip，
  git 依赖（erpc/nevow/sslpsk/wxGlade）按 requirements.txt 固定 commit 拉取。
- `rpmbuild -ba beremiz.spec`（用户空间 rpmbuild 4.18.2）。

## 5. 验证状态

- `iec2c -v` 正常；用示例 `.st` 程序编译生成 `POUS.c`/`POUS.h` 成功。
- `Beremiz_cli.py --help`、`import Beremiz`（IDE）在 RPM 安装布局下导入成功。
- `import wx` → wx 4.2.4（Frame / App 可用）。
- wxPython 与 wxWidgets 均为 LoongArch ELF。
- 所有 Python `DT_NEEDED` 类依赖在构建 sysroot 中解析；运行时用包内 site-packages + 系统依赖。

限制：未在真实 LG200/工业硬件上做 PLC I/O 实机测试；无头运行时的 X display 依赖来自 Beremiz
自身初始化路径，服务器上建议用 Xvfb 或按需裁剪。

## 6. 相关

- 源码：`beremiz/beremiz` v1.6.2
- MatIEC：`beremiz/matiec` v1.6.2
- LG200 生态：`tsuibin/mesa-loonggpu`、`tsuibin/lg200-driver-rpm`

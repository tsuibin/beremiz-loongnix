# Beremiz LoongArch64 构建报告

环境：Loongnix Server 23.3 / loongarch64 / RPM(dnf)，非 root 用户空间构建。
完成日期：2026-12-14。

## 目标与范围

用户选择"连 IDE 一起做"：在 Loongnix 上从源码编译 Beremiz IDE + runtime + MatIEC，
打成标准 Loongnix Server RPM（命名 `name-version-release.lns23.arch`）。

## 关键约束与对策

- Loongnix 源（os + updates）没有 wxPython、erpc、autobahn、nevow、zeroconf、matiec、canfestival。
- 无 root：`dnf download` + `rpm2cpio | cpio` 解到 userspace sysroot（`~/beremiz-rpm/sysroot`）。
- 编译器：sysroot gcc/g++ 12.3；`cc1` 来自 host（同 arch/distro）软链；bison 的 m4 用 `M4` 环境变量指向 sysroot；
  pkg-config 用 `PKG_CONFIG_SYSROOT_DIR` 让 `-I/-L` 指向 sysroot；缺失的 `.so` 运行库软链到 host 真实文件。

## 组件版本

- Beremiz 1.6.2（tag v1.6.2）
- MatIEC 1.6.2（tag v1.6.2）
- wxPython 4.2.4（sdist，pyproject 固定 SIP 6.12.0）
- wxWidgets 3.2.8（wxPython sdist 内 `ext/wxWidgets`）
- Python 3.11.6（Loongnix 原生）
- git 依赖按 Beremiz requirements.txt 固定 commit：erpc ac8021a、nevow-py3 0af7285、
  sslpsk 9cb3198、wxGlade e93f2c2

## 构建过程要点

1. sysroot：下载并解包 60+ 个 dev/runtime RPM（工具链 + GTK3/X11/GStreamer/secret/gl 全套）。
2. MatIEC：CMake 构建（autotools 路径因缺 Perl File::Copy 不可用），
   `BISON_PKGDATADIR` + `M4` 解决 bison，产出 `iec2c`/`iec2iec` 与标准函数库。
3. wxWidgets：build.py 配置 GTK3，逐个修复 configure/编译坑：
   - `gettimeofday`/`wsocklen` 误判 → 改 setup.h（HAVE_GETTIMEOFDAY、SOCKLEN 用 -fpermissive）
   - 缺头文件 → libsecret、cairo-gobject、freetype、gstreamer、GLU 等软链/补包
   - `wxUSE_GRAPHICS_CONTEXT`、`wxUSE_PROTOCOL`/`URL`/`FS_INET` 默认 0 → 在 setup.h 打开
   - `wxUSE_URL_NATIVE` 关掉（避免 wxURL::CreateNativeImpObject 未定义）
   - `wxUSE_GLCANVAS` 关掉（Beremiz 不需要 OpenGL canvas）
   - 缺运行库 → 软链 host 真实 `.so`（SM/ICE/Xtst/xkbcommon/notify/gstreamer/GL 等）
   产出 42 个 wxWidgets 动态库，`make install` 到 `wxinst`。
4. wxPython：`build.py sip build_py` 生成并编译 939 个 SIP C++ 文件；
   `python3.11-config` 包装脚本改相对路径；`libpython3.11.so` 软链；
   wx 库命名差异（net/xml 为 baseu 而非 gtk3u）建兼容软链。产出 31 个 `.so`。
5. Python 依赖：系统已有用 Loongnix RPM（twisted/pyOpenSSL/cryptography/lxml/service-identity 等），
   纯 Python 用 pip（新 pip 26 在 `--no-deps` 下装 msgpack/zeroconf/autobahn 等），
   git 依赖从 codeload 下载源码 `pip install --no-deps`。
6. 打包：payload 布局（wx 库→/usr/lib64，模块→site-packages，源码→/usr/share/beremiz，
   matiec→/usr/bin），strip 二进制（566MB→266MB），打 tar.gz（75MB）作 RPM Source0，
   `rpmbuild -ba beremiz.spec`（用户空间 rpm 4.18.2）。

## 验证

- RPM：`beremiz-1.6.2-1.lns23.loongarch64.rpm`，sha256 见 `SHA256SUMS`。
- `rpm2cpio | cpio -it`：12135 个文件，关键文件（beremiz / beremiz-cli / beremiz-service /
  iec2c / iec2iec / Beremiz.py / wx `_core.so` / libwx_*）齐全。
- 安装布局测试：`iec2c -v` 正常；用示例 `.st` 编译生成 POUS.c/POUS.h 成功；
  `Beremiz_cli.py --help` 正常；`import wx` → 4.2.4；`import Beremiz`（IDE）成功。
- ELF：wxPython/wxWidgets 均为 LoongArch。

## 已知限制

- 未在真实工业硬件做 PLC I/O 实机测试。
- 无头运行时导入路径仍引用 wx，服务器上建议 Xvfb。
- 包体积较大（约 74MB RPM），因内含 wxPython 与 wxWidgets。

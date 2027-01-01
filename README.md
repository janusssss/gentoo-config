# gentoo-config

Gentoo 配置仓库：一台台式机（pc），一台 Surface Pro 5（surface），公共配置抽到 share/。
部署方式是符号链接——仓库即系统，git 即快照，改完即生效。

## 结构

| 目录 | 用途 |
|---|---|
| share/ | 双机共用：portage、fish、LazyVim、niri、waybar、foot、fuzzel、fcitx5-rime、keyd、syncthing |
| pc/ | 台式机：RTL8125 有线 + MT7922 无线热点、hysteria/mihomo 网关、vnt2、Steam、sunshine |
| surface/ | Surface Pro 5：surface-sources 内核补丁、IPTS 触控修复、iio 翻转传感器、moonlight 串流 |

## 部署

```sh
./install.sh --dry-run --pc   # 先看会动哪些文件
sudo ./install.sh --pc       # share/ + pc/ 符号链接到 /
sudo ./install.sh --surface  # share/ + surface/
```

install.sh 遍历 `git ls-files`，逐个符号链接到 /。仓库经 Syncthing 双机同步，
另一台 pull 之后重跑一遍 install.sh 即完成对齐。

## 网络：pc 是家里的网关

```
Internet ─ 自建 hy2 ─ hysteria ─ mihomo 分流
                              │
             MT7922 (hostapd AP) + dnsmasq
                              │
              Surface 无线接入，透明代理

pc ⇄ Surface：vnt2 打洞组网
```

## 串流：无头 niri 会话

pc 上由 OpenRC（supervise-daemon + dbus-run-session）常驻一个 headless niri，
配合 sunshine 串流出去；Surface 用 moonlight 接入，触控、翻转（iio-sensor-proxy +
rotate.sh）照常工作。

## portage

- 套件用 sets 管理：`emerge @janus` 一条命令还原整机（→ @share @pc @python @eselect）
- package.use / accept_keywords / license / savedconfig 按机器拆分
- binrepos + qemu-binfmt：跨架构二进制（ARM）
- surface-sources 内核补丁：surface-aggregator EPROBE_DEFER 修复

## 桌面

- niri (Wayland) + foot + fuzzel + waybar + xwayland-satellite
- niri 配置按 binds / environment / layout / output / rule / startup 模块化拆分，pc / surface 各有覆盖文件
- LazyVim 按语言挂插件：go / rust / python / c / kdl / openscad / markdown
- fcitx5-rime + rime-ice，小鹤双拼

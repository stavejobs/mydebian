# MyDebian Docker Project

本项目提供了一个基于 Debian 最新版本的 Docker 镜像配置，预装了 `systemd`、`SSH` 服务以及常用工具，适用于需要完整系统初始化流程和远程登录功能的开发或测试环境。

## 核心特性

- **系统初始化**: 使用 `systemd` 作为初始化进程 (`/sbin/init`)，支持系统服务管理。
- **SSH 远程访问**: 预装并配置了 `openssh-server`，支持公钥和密码登录。
- **用户配置**: 
  - `forge`: 拥有无密码 sudo 权限。
  - `forge-pw`: 拥有需要密码的 sudo 权限。
  - 默认密码均为 `forge`。
- **SSH 密钥**: 自动从 `ssh/authorized_keys` 导入公钥。
- **轻量化**: 清理了 `apt` 缓存、文档和帮助手册以减小镜像体积。
- **开发工具**: 预装了 `python3`、`sudo`、`locales` 等基础工具。

## 快速开始

### 1. 准备 SSH 公钥
在项目根目录下的 `ssh/authorized_keys` 文件中添加你的公钥。

### 2. 构建镜像
```bash
docker build -t mydebian .
```

### 3. 运行容器
由于使用了 `systemd`，运行容器时需要开启 `privileged` 模式或配置特定的 capabilities。

```bash
docker run -d \
  --name mydebian-container \
  --privileged \
  -p 2222:22 \
  mydebian
```

### 4. 远程登录
使用 SSH 登录容器（端口映射为 2222）：

```bash
# 使用 forge 用户登录
ssh -p 2222 forge@localhost
```

## 文件结构

- `Dockerfile`: 定义镜像构建流程。
- `ssh/authorized_keys`: 存放允许登录的 SSH 公钥。
- `LICENSE`: 项目授权协议 (MPL-2.0)。

## 注意事项

- **安全性**: 默认密码为 `forge`，在生产环境使用前请务必修改密码或禁用密码登录。
- **Privileged 模式**: `systemd` 在 Docker 容器中运行通常需要 `--privileged` 标志，请根据安全需求调整。
- **Python 环境**: 移除了 `/usr/lib/python3.12/EXTERNALLY-MANAGED` 限制，方便直接使用 `pip` 安装包（仅限开发环境建议）。

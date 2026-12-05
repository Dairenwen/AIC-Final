智研支持在全新的 Ubuntu 24.04 x86_64 服务器上从 Git 仓库安装：

```bash
# 建议将项目克隆到 /opt，按需省略答辩视频下载。
sudo env GIT_LFS_SKIP_SMUDGE=1 git clone --depth 1 https://github.com/Dairenwen/AIC-Final.git /opt/zhiyan
cd /opt/zhiyan
sudo bash deploy.sh
```

首次执行安装依赖并提示填写 API 配置和管理员信息，配置保存后再次执行直接启动服务。

- CPU 推理环境与主服务隔离。
- 一键初始化 PostgreSQL 18、构建前端、安装浏览器和论文精读依赖。
- systemd 开机启动，Nginx 提供网页与 API 访问。
- pip 安装跳过下载缓存，Node 安装包校验后删除。
- 演示视频由 Git LFS 按需获取，运行数据保存在服务器自己的数据目录。

详细使用及数据库迁移见 [部署说明](https://github.com/Dairenwen/AIC-Final/blob/main/docs/deployment/一键部署与迁移.md)。

已验证首次配置、重复启动、空库初始化及数据库恢复流程。全量安装需要目标服务器联网，并在完成后运行 `./deploy.sh doctor` 核对配置与依赖。

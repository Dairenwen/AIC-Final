## v0.2.1：修复论文精读启动阻塞与文献 PPT，完善功能回归

- 修复 Linux 虚拟环境解释器被解析成系统 Python、导致 PPT 生成缺少依赖的问题。
- 默认论文精读直接复用安装好的依赖，解决任务启动时联网下载依赖的阻塞；同一真实论文复测约 9 秒完成。
- 部署检查实际验证 PPT 依赖，并等待服务就绪；迁移配置补齐对话附件目录。
- 发布前自动执行后端普通回归、前端测试与正式构建，以及所有跟踪 Python 文件语法检查。
- 本地和服务器后端各 223 项回归通过，线上两项真实知识库检查通过，前端 73 项测试通过。真实问答、CPU 公式识别、流式对话及 PDF → PPT 上传生成下载链路通过。

详细范围与验证边界见 [本次验收记录](https://github.com/Dairenwen/AIC-Final/blob/v0.2.1/docs/deployment/2026-12-06-功能回归与发布验收.md)。

## 从仓库安装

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

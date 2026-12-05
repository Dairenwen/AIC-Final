# AIC-Final · 智研助研

AIC 国赛决赛项目仓库。「智研」是面向科研人员的一站式助研平台：文献检索、论文精读、创新点生成、稿件辅助、审稿意见回复、专利交底书撰写、学术翻译、学术图表、学术速递等智能体，加上公式识别、文献 PPT 等科研工具，以及个人/平台知识库和可自定义的模型库。

线上地址：<https://zhiyan.uc1002.xyz>

## 仓库结构

| 路径 | 说明 |
|---|---|
| `backend/` | Flask + SQLAlchemy + LangGraph 后端，内嵌知识库运行时（`knowledge_base_runtime/`） |
| `frontend/` | Vue 3 + TypeScript + Vite 前端 |
| `scripts/` | 本机统一启动与可视化检查脚本 |
| `docs/` | 项目文档（部署说明、答辩准备等） |
| `答辩/` | 作品方案、答辩幻灯片与演示视频（视频通过 Git LFS 保存） |

主干代码以服务器上实际运行的部署版本为基线。服务器部署版自带的说明原文保留在 [docs/README-服务器部署版原文.md](docs/README-服务器部署版原文.md)。

## Git clone 后一键运行

适用环境：全新的 Ubuntu 24.04 x86_64，建议 4 核、8 GB 内存。

```bash
sudo env GIT_LFS_SKIP_SMUDGE=1 git clone --depth 1 https://github.com/Dairenwen/AIC-Final.git /opt/zhiyan
cd /opt/zhiyan
sudo bash deploy.sh
```

首次执行会安装依赖、构建前端并提示填写 API Key 和管理员信息；再次执行同一命令直接启动服务。机器重启时由 systemd 自动启动。

`GIT_LFS_SKIP_SMUDGE=1` 用于按需下载演示视频，适合运行服务器。需要查看视频时运行 `git lfs pull`。

配置修改、状态查看和数据迁移见 [部署说明](docs/deployment/一键部署与迁移.md)。

## 本机运行

```bash
# 后端（Python 3.12）
cd backend
python3.12 -m venv ../.venv && ../.venv/bin/pip install -r requirements.txt \
  -r knowledge_base_runtime/backend/requirements.txt
cp .env.example .env        # 填写 DATABASE_URL、模型 API Key 等
../.venv/bin/flask --app wsgi run --port 5000

# 前端（Node 22）
cd frontend
npm ci && npm run dev
```

## 不入库的内容

密钥与 `.env`、服务器与面板凭据、数据库备份、用户上传与生成产物、模型权重、虚拟环境和构建产物都不进入 Git，规则见 `.gitignore`。

获取演示视频请安装 Git LFS，并运行 `git lfs pull`。

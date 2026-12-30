# Google Cloud Run (`totemic-phalanx-54flp`) × ZBRA × 前端矩阵全量架构与部署文档

> **存档时间**：2026-12-31  
> **GCP 项目**：`totemic-phalanx-54flp`（区域：`us-west2`，层级：Free Starter Tier，所有者：`fransicfxus@gmail.com`）  
> **共享 Firestore 数据库**：`zbra-portal-db`（单账号统一登录 + 集合级严格隔离）  
> **GitHub 归属账号**：`fxusnode7d3a`  
> **本地轻量运维主机**：`FXMacM4`（`/Volumes/SamSung1T/Ugit/`，纯云端/无构建部署，零重本地 `node_modules` 占用）

---

## 1. 全量槽位与 `.cloud.run` 短域名总览

Google Cloud Run Free Starter Tier 存在两套独立配额：
- **Cloud Run 服务槽位**：上限 **10 个**，当前已用 **5 个**（剩余 **5 个**可用；已于 2026-12-31 删除演示服务 `antigravity-demo-board` 腾回 1 个槽位）。
- **`.cloud.run` 免费短域名映射**：上限 **5 个**，当前已用 **5 个**（已释放 `remote-agents-board.cloud.run` 并换绑为 `pairdrop-share.cloud.run`）。

| 槽位 | Cloud Run 服务名 | `.cloud.run` 短域名 | 默认 `.run.app` 地址 | 健康检查 / 入口状态 | 自有 GitHub 仓库 | 本地 Mac 路径 |
| :-: | --- | --- | --- | --- | --- | --- |
| 1 | `zbra-portal` | https://zbra-studio.cloud.run/ | `zbra-portal-*` | `HTTP 302` → Cloudflare Pages 门户（严格只读锚点，禁止修改） | `fxusnode7d3a/zbra-camera-motion-lab` (private) | 独立 ZBRA 工程 |
| 2 | `pairdrop-cloud` | https://pairdrop-share.cloud.run/ | https://pairdrop-cloud-a5dh776sia-wl.a.run.app/ | `/` `200` (62,404 B)；`/api/health` `200` | https://github.com/fxusnode7d3a/pairdrop-cloud | `/Volumes/SamSung1T/Ugit/pairdrop-cloud` |
| 3 | `visual-studio-hub` | https://visual-studio-hub.cloud.run/ | https://visual-studio-hub-a5dh776sia-wl.a.run.app/ | `/`、`/fossflow/`、`/excalidraw/`、`/chartdb/`、`/api/health` 均 `200` | https://github.com/fxusnode7d3a/visual-studio-hub | `/Volumes/SamSung1T/Ugit/visual-studio-hub` |
| 4 | `acg-stage` | https://acg-stage.cloud.run/ | https://acg-stage-a5dh776sia-wl.a.run.app/ | `/`、`/mmd/`、`/airi/`、`/api/health` 均 `200` | https://github.com/fxusnode7d3a/acg-stage-hub | `/Volumes/SamSung1T/Ugit/acg-stage-hub` |
| 5 | `afilmory-gallery` | https://afilmory-gallery.cloud.run/ | https://afilmory-gallery-a5dh776sia-wl.a.run.app/ | `/` `200` (27,675 B)；`/api/health` `200` | https://github.com/fxusnode7d3a/afilmory-gallery | `/Volumes/SamSung1T/Ugit/afilmory-gallery` |
| 6–10 | *(预留空闲 5 槽位)* | 走默认 `*.run.app` 或自有域名反代 | — | 规划中：极客 AI / 代码 / 云端 MCP 三合一等 | — | — |

---

## 2. Cloud Run × ZBRA GitHub × 其他前端关联拓扑

```mermaid
graph TD
  subgraph GH["GitHub (fxusnode7d3a)"]
    ZWeb["zbra-camera-motion-lab (private)<br/>ZBRA 官网 & 账户门户"]
    ZCli["ZBRA-Client (private)<br/>桌面端导演控制台"]
    ZBlog["fxusnode7d3a.github.io (public)<br/>Devlog & 研究博客"]
    RPD["pairdrop-cloud (public)"]
    RVS["visual-studio-hub (public)"]
    RACG["acg-stage-hub (public)"]
    RAF["afilmory-gallery (public)"]
  end

  subgraph CF["Cloudflare Pages"]
    CFZ["zbra-camera-motion-lab.pages.dev/account"]
  end

  subgraph GCP["Google Cloud Starter Tier (totemic-phalanx-54flp · us-west2)"]
    CR1["zbra-portal<br/>zbra-studio.cloud.run"]
    CR2["pairdrop-cloud<br/>pairdrop-share.cloud.run"]
    CR3["visual-studio-hub<br/>visual-studio-hub.cloud.run"]
    CR4["acg-stage<br/>acg-stage.cloud.run"]
    CR5["afilmory-gallery<br/>afilmory-gallery.cloud.run"]
    FA["Firebase Auth<br/>Google Sign-In 统一身份"]
    FS["Cloud Firestore: zbra-portal-db"]
  end

  ZWeb -->|自动构建发布| CFZ
  CR1 -->|HTTP 302 单入口跳转| CFZ
  CFZ <-->|登录 & 用户档案| FA
  CFZ <-->|仅读写 zbra_users/{uid}| FS

  RPD -->|构建/部署| CR2
  RVS -->|构建/部署| CR3
  RACG -->|构建/部署| CR4
  RAF -->|构建/部署| CR5

  CR3 <-->|Google 登录| FA
  CR3 <-->|仅读写 visual_studio_saves/{uid}/items| FS
  CR4 <-->|Google 登录| FA
  CR4 <-->|仅读写 acg_stage_presets/{uid}/items| FS
```

### 2.1 关键联系与隔离边界
1. **ZBRA 主站与 Cloud Run 的关系**：
   - `zbra-studio.cloud.run`（Cloud Run `zbra-portal`）作为固定短入口，返回 `302` 跳转到 Cloudflare Pages 托管的 `https://zbra-camera-motion-lab.pages.dev/account`（源码位于私有仓库 `fxusnode7d3a/zbra-camera-motion-lab`）。
   - 其余 ZBRA 周边仓库：`fxusnode7d3a/ZBRA-Client`（Electron/桌面客户端）、`fxusnode7d3a/fxusnode7d3a.github.io`（公开开发日志博客），均不占用 Cloud Run 槽位。
2. **共享 Firebase Auth + 严格隔离的 Firestore (`zbra-portal-db`)**：
   - 多个前端站点共用同一个 Firebase 项目的 Google Sign-In 身份（授权域名列表已包含 `zbra-studio.cloud.run`、`zbra-camera-motion-lab.pages.dev`、`acg-stage.cloud.run`、`visual-studio-hub.cloud.run` 及各自 `.run.app` 域名），一次登录即可跨站识别同一 `uid`。
   - 数据层按集合路径硬隔离，且均已通过 5/5 独立安全规则审计：
     - `match /zbra_users/{uid}` → **仅限 ZBRA 门户使用，任何新服务禁止改动**。
     - `match /acg_stage_presets/{uid}/items/{docId}` → `acg-stage` 专属云端预设存档（仅本人 `request.auth.uid == uid` 可读写）。
     - `match /visual_studio_saves/{uid}/items/{docId}` → `visual-studio-hub` 专属画板/图表云存档（仅本人 `request.auth.uid == uid` 可读写）。
     - 其余未匹配路径默认拒绝（default-deny）。

---

## 3. 各前端源码溯源与子路由详情

| 服务 | 上游开源源码 | 子路径路由 | 备注与已修复项 |
| --- | --- | --- | --- |
| `acg-stage` | `culdo/web-mmd` + `moeru-ai/airi` (`@proj-airi/stage-web`) | `/` 门户；`/mmd/` 3D MMD 舞台；`/airi/` AIRI 看板娘；`/api/health` | `dist/mmd/` (14 MB) + `dist/airi/`；配置 `Cross-Origin-Opener-Policy: same-origin-allow-popups` 与 `.wasm`/`.vrm`/`.moc3` MIME |
| `visual-studio-hub` | `Abrar74774/FossFLOW` + `excalidraw/excalidraw` + `chartdb/chartdb` | `/` 门户；`/fossflow/`；`/excalidraw/`；`/chartdb/`；`/api/health` | `stan-smith/FossFLOW` 不可访问，已切至活跃公开源 `Abrar74774/FossFLOW`；三前端全部静态打包并修正子路径 `base` |
| `afilmory-gallery` | `Afilmory/afilmory` + `Afilmory/demo-photos` | `/` WebGL/WebGPU 画廊；`/api/health` | 内置 11 张演示图 + EXIF/Live Photo/PWA，读取 `config.json`（`FX Visual Gallery · UE & Photography`） |
| `pairdrop-cloud` | `schlagmichdoch/pairdrop` (v1.11.5) | `/` PairDrop P2P 传文件；`/api/health` | 修正 Node 22 下 `ua-parser-js` v2 ESM 导入问题（`import {UAParser as parser}`）与默认入口 `server/index.js` |

---

## 4. 部署方式、脱离 Antigravity 更新与 Starter Tier 边界

### 4.1 免费 Starter Tier 实测硬性边界
1. **无 Cloud Build / 无 IAM / 无 WIF**：免费 Starter Tier 默认禁用 `iam.googleapis.com`、`iamcredentials.googleapis.com`、`sts.googleapis.com`、`cloudbuild.googleapis.com`、`artifactregistry.googleapis.com`。因此**未绑卡前无法使用 GitHub Actions WIF / Service Account 无人值守自动部署**。
2. **部署指令差异**：Starter Tier 采用源码直传无构建模式（`--no-build --base-image=nodejs22 --run-upload --max=1 --no-cpu-boost`）。
3. **健康检查路径**：Google 前端（GFE）在外网拦截保留路径 `/healthz` 并返回 404，因此所有服务统一使用 `/api/health` 作为公网健康探针。
4. **短域名命名限制**：`.cloud.run` 子域名禁止包含 `cloud`、`api`、`gcp`、`google`、`admin`、`auth`、`prod`、`www` 等保留词。

### 4.2 脱离 Antigravity 配额的零成本本地一键更新（已部署在 `FXMacM4`）
为避免 Antigravity 账号降级 Free 或配额耗尽导致无法更新，已在 `FXMacM4` 外置盘安装独立 `gcloud` CLI（`/Volumes/SamSung1T/google-cloud-sdk`，版本 `596.0.2` + `alpha 2026.12.23`，不占内置 SSD）并配置好默认项目与区域：

```zsh
# 1. 首次授权（只需执行一次，浏览器登录 fransicfxus@gmail.com）
source ~/.zshrc && gcloud auth login

# 2. 以后随时一行命令更新任意 Cloud Run 服务（完全不经过 Antigravity）
/Volumes/SamSung1T/Ugit/deploy-starter.sh <服务名> <代码目录>
# 示例：
/Volumes/SamSung1T/Ugit/deploy-starter.sh pairdrop-cloud /Volumes/SamSung1T/Ugit/pairdrop-cloud
```

### 4.3 升级标准计费版开启真正 `git push` 自动部署（可选）
每个仓库均已预置 `.github/workflows/deploy-cloud-run.yml`。如未来在 [Google Cloud 控制台](https://console.cloud.google.com/welcome?project=totemic-phalanx-54flp) 为 `totemic-phalanx-54flp` 绑定结算账号（原有 5 个服务与 Firestore 数据全部保留，Cloud Run 仍享每月 200 万次免费额度），只需开启 IAM/WIF 与 Cloud Build，并将以下两个变量写入 GitHub 仓库 `Settings → Secrets and variables → Actions → Variables` 即可实现 `git push` 全自动发布：
- `GCP_WIF_PROVIDER`：`projects/188109041401/locations/global/workloadIdentityPools/github-actions-pool/providers/github-oidc`
- `GCP_SA_EMAIL`：`github-cloudrun-deployer@totemic-phalanx-54flp.iam.gserviceaccount.com`

---

## 5. 当前进度总表

- [x] 清理 `FXMacM4` 临时构建缓存（4.5 GB），建立纯轻量模板体系
- [x] 槽位 1：`zbra-portal` (`zbra-studio.cloud.run`) 保持零改动稳定运行
- [x] 槽位 2：`pairdrop-cloud` 部署上线，释放演示板并绑定 `pairdrop-share.cloud.run`（HTTP 200 实测通过）
- [x] 槽位 3：`visual-studio-hub` (`visual-studio-hub.cloud.run`) 三合一上线 + Firestore `visual_studio_saves` 5/5 审计发布
- [x] 槽位 4：`acg-stage` (`acg-stage.cloud.run`) `web-mmd` + `AIRI` 上线 + Firestore `acg_stage_presets` 5/5 审计发布 + Firebase Auth 授权域名完成
- [x] 槽位 5：`afilmory-gallery` (`afilmory-gallery.cloud.run`) WebGL/WebGPU 画廊上线（11 张演示图）
- [x] 清理演示服务 `antigravity-demo-board` 与 `remote-agents-board.cloud.run`，腾回服务槽位（当前 5/10）
- [x] `FXMacM4` 外置盘安装 `gcloud` CLI 并生成 `/Volumes/SamSung1T/Ugit/deploy-starter.sh`
- [x] 4 个新前端服务全部纳入 `fxusnode7d3a` GitHub 版本控制并提交架构与部署文档
- [ ] 在 `FXMacM4` 终端执行一次 `gcloud auth login` 完成本地脱离 Antigravity 授权闭环
- [ ] （可选）规划剩余 5 个 Cloud Run 服务槽位（如槽位 6：极客 AI / 代码 / 云端 MCP 面板）

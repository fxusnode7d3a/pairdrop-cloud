# `pairdrop-cloud` 部署与版本状态文档

- **线上短域名**：https://pairdrop-share.cloud.run/
- **默认 Cloud Run 地址**：https://pairdrop-cloud-a5dh776sia-wl.a.run.app/
- **健康检查**：https://pairdrop-share.cloud.run/api/health → `{"ok":true,"service":"pairdrop-cloud"}`
- **GCP 项目 / 区域**：`totemic-phalanx-54flp` / `us-west2`（Starter Tier 槽位 2/10，短域 5/5）
- **GitHub 仓库**：https://github.com/fxusnode7d3a/pairdrop-cloud
- **上游源码**：https://github.com/schlagmichdoch/pairdrop (v1.11.5)

## 部署记录与要点
- 已在云端使用 Starter Tier `--no-build --base-image=nodejs22 --run-upload` 部署并验证 `/` (`HTTP 200`, 62,404 B) 与 `/api/health` (`HTTP 200`)。
- 已修复 Node 22 下 `ua-parser-js` v2 ESM 导入问题（`import {UAParser as parser} from "ua-parser-js"`）；注意 PairDrop 服务端入口为 `server/index.js`。
- 已删除原演示服务 `antigravity-demo-board` 与 `remote-agents-board.cloud.run`，将短域名槽位绑定至 `pairdrop-share.cloud.run`。
- 完整跨项目拓扑与本地 `gcloud` 一键更新说明见同目录 [`CLOUD_RUN_AND_ZBRA_ARCHITECTURE.md`](./CLOUD_RUN_AND_ZBRA_ARCHITECTURE.md)。

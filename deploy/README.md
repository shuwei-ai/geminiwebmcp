# GemBridge 部署（Docker）

本目录提供 GemBridge 的单机生产部署：网关跑在容器里，通过 Cloudflare Named Tunnel 暴露到公网 HTTPS，nginx 仅做本机反代（SSE 友好）。

## 拓扑

```
Cloudflare (公网 HTTPS) -> cloudflared Named Tunnel -> edge-nginx:80 -> gembridge:8787 (容器内 0.0.0.0)
默认仅把 127.0.0.1:8787 映射到宿主机
```

- `gembridge`：核心 MCP + 任务网关，监听容器内 `8787`。
- `edge-nginx`：可选（`edge` profile），反代到 `gembridge:8787`，关闭缓冲以支持 SSE。
- `cloudflared`：可选（`edge` profile），用 `tunnel.env` 里的 token 建立 Named Tunnel。

## 前置条件

- Docker 20.10+ 与 Compose v2（`docker compose`）。
- 如需公网 HTTPS：Cloudflare 账号 + 一个 Named Tunnel 的 Token。
- 如需自定义域名：把 Cloudflare 面板该主机名 Service 指向 `http://edge-nginx:80`，并改 `nginx/conf.d/10-gembridge.conf` 的 `server_name`。

## 快速开始

```bash
cp .env.example .env          # 按需改端口 / 公网地址 / 数据目录
docker compose up -d --build  # 仅网关，发布到 127.0.0.1:8787
```

带公网反代与隧道：

```bash
cp tunnel.env.example tunnel.env   # 填入真实 TUNNEL_TOKEN（已被 .gitignore 忽略）
docker compose --profile edge up -d --build
```

- 网关安全模式由 `GB_PROFILE` 控制：`power`（默认，含 shell）/ `standard` / `readonly`。
- 数据目录（容器 `/data/home`，含 `gateway.env` 与 Token）与工作区（`/workspaces`）通过宿主机目录持久化。

## 关键环境变量（deploy/.env）

| 变量 | 说明 |
| :--- | :--- |
| `GB_PROFILE` | 权限档位：`power` / `standard` / `readonly` |
| `TASK_GATEWAY_PUBLIC_URL` | 对外宣告的 HTTPS 地址（隧道域名） |
| `GB_PORT` | 宿主机发布端口（默认 `8787`，仅绑定 `127.0.0.1`） |
| `GB_DATA_DIR` | 宿主机数据目录（挂到 `/data/home`） |
| `GB_WORKSPACE_DIR` | 宿主机工作区目录（挂到 `/workspaces`） |

## 反向代理 / SSE

`nginx/conf.d/10-gembridge.conf` 已针对 MCP 做好关键设置：`proxy_buffering off`、`proxy_request_buffering off`、长 `proxy_read_timeout` 与 `Upgrade` 头透传，保证 SSE / 流式响应不被截断。`Host` 头必须透传，否则 `/ui` 会被判为代理访问并返回 404。

## 更新

```bash
git pull
docker compose up -d --build
```

## 排障

- 容器起来但 404：检查是否只访问了 `/`（实际入口为 `/mcp` 与 `/ui`）。
- 公网 502：确认 `cloudflared` 正常、`edge-nginx` 的 `server_name` 与 Cloudflare 主机名一致。
- `/ui` 打不开：需通过隧道域名访问（非本机回环时由 nginx 透传 `Host`），或本机用 SSH 端口转发到 `127.0.0.1:8787/ui`。

## 安全

- 切勿提交 `deploy/tunnel.env`、`deploy/.env` 或真实 `gateway.env`。
- 默认端口只发布到 `127.0.0.1`，公网入口走隧道/反代。

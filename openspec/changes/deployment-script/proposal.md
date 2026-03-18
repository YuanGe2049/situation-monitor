## Why

当前项目缺乏自动化部署方案，每次部署需要手动执行多个步骤（拉取代码、安装依赖、构建、启动服务），效率低下且容易出错。需要一个标准化的部署脚本，支持一键部署到生产环境 `/opt` 目录，并以后台服务方式运行。

## What Changes

- 新增 `deploy.sh` 部署脚本，支持完整的自动化部署流程
- 支持将项目克隆/更新到 `/opt/situation-monitor` 目录
- 自动安装依赖并构建生产版本
- 使用 PM2 或 systemd 管理后台服务
- 支持部署前检查（依赖工具验证）
- 支持增量更新（已部署时仅拉取更新并重启）

## Capabilities

### New Capabilities

- `deployment-automation`: 自动化部署能力，包含项目克隆、依赖安装、构建、服务启动的完整流程
- `service-management`: 服务管理能力，支持后台运行、状态查看、日志查看、重启等操作

### Modified Capabilities

无（这是新增功能，不修改现有能力）

## Impact

- **新增文件**: `deploy.sh`（项目根目录）
- **新增文件**: `ecosystem.config.js`（PM2 配置文件，可选）
- **依赖工具**: 
  - Node.js 18+（运行时）
  - npm 或 pnpm（包管理）
  - PM2（进程管理，可选，也可使用 systemd）
- **目标目录**: `/opt/situation-monitor`
- **服务端口**: 默认 4173（Vite preview 默认端口）

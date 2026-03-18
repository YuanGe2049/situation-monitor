#!/bin/bash
#
# Situation Monitor 部署脚本
# 用法: ./deploy.sh [选项]
#
# 选项:
#   --help       显示帮助信息
#   --version    显示版本信息
#   --status     查看服务状态
#   --logs       查看服务日志
#   --stop       停止服务
#   --restart    重启服务
#   --port PORT  指定服务端口 (默认: 4173)
#
# 使用示例：
# sudo ./deploy.sh 首次部署

# sudo ./deploy.sh --port 8080 指定端口部署

# ./deploy.sh --status 查看服务状态

# ./deploy.sh --logs 100 查看日志

# ./deploy.sh --restart 重启服务

# ./deploy.sh --rollback 回滚到上一版本


set -e

# ==================== 配置 ====================
APP_NAME="situation-monitor"
DEPLOY_DIR="/opt/${APP_NAME}"
DEFAULT_PORT=4173
MIN_NODE_VERSION=18
MIN_DISK_SPACE_MB=500
LOG_FILE="${DEPLOY_DIR}/deploy.log"
BACKUP_DIR="${DEPLOY_DIR}/backups"

# ==================== 颜色输出 ====================
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# ==================== 日志函数 ====================
log() {
    local timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    echo -e "${BLUE}[${timestamp}]${NC} $1"
    if [[ -d "$(dirname "$LOG_FILE")" ]]; then
        echo "[${timestamp}] $1" >> "$LOG_FILE"
    fi
}

log_success() {
    echo -e "${GREEN}✓${NC} $1"
    if [[ -d "$(dirname "$LOG_FILE")" ]]; then
        echo "[SUCCESS] $1" >> "$LOG_FILE"
    fi
}

log_error() {
    echo -e "${RED}✗${NC} $1"
    if [[ -d "$(dirname "$LOG_FILE")" ]]; then
        echo "[ERROR] $1" >> "$LOG_FILE"
    fi
}

log_warn() {
    echo -e "${YELLOW}⚠${NC} $1"
    if [[ -d "$(dirname "$LOG_FILE")" ]]; then
        echo "[WARN] $1" >> "$LOG_FILE"
    fi
}

# ==================== 帮助信息 ====================
show_help() {
    cat << EOF
Situation Monitor 部署脚本 v1.0.0

用法: $0 [选项]

选项:
  --help           显示此帮助信息
  --version        显示版本信息
  --status         查看服务状态
  --logs [N]       查看最近 N 行日志 (默认: 50)
  --stop           停止服务
  --restart        重启服务
  --port PORT      指定服务端口 (默认: ${DEFAULT_PORT})
  --rollback       回滚到上一版本

示例:
  $0                     # 完整部署
  $0 --port 8080         # 使用 8080 端口部署
  $0 --status            # 查看服务状态
  $0 --logs 100          # 查看最近 100 行日志
  $0 --restart           # 重启服务
  $0 --rollback          # 回滚到上一版本

部署目录: ${DEPLOY_DIR}
日志文件: ${LOG_FILE}
EOF
    exit 0
}

show_version() {
    echo "deploy.sh version 1.0.0"
    exit 0
}

# ==================== 环境检查 ====================
check_node_version() {
    log "检查 Node.js 版本..."
    
    if ! command -v node &> /dev/null; then
        log_error "未安装 Node.js，请先安装 Node.js ${MIN_NODE_VERSION}+"
        exit 1
    fi
    
    local node_version=$(node -v | cut -d 'v' -f 2 | cut -d '.' -f 1)
    
    if [[ "$node_version" -lt "$MIN_NODE_VERSION" ]]; then
        log_error "Node.js 版本过低 (当前: $(node -v)，要求: ${MIN_NODE_VERSION}+)"
        exit 1
    fi
    
    log_success "Node.js 版本: $(node -v)"
}

check_required_tools() {
    log "检查必需工具..."
    local tools=("npm" "rsync")
    local missing=()
    
    for tool in "${tools[@]}"; do
        if ! command -v "$tool" &> /dev/null; then
            missing+=("$tool")
        fi
    done
    
    if [[ ${#missing[@]} -gt 0 ]]; then
        log_error "缺少必需工具: ${missing[*]}"
        exit 1
    fi
    
    log_success "必需工具已安装"
}

check_pm2() {
    if ! command -v pm2 &> /dev/null; then
        log_warn "未安装 PM2，正在安装..."
        npm install -g pm2
        if [[ $? -ne 0 ]]; then
            log_error "PM2 安装失败"
            exit 1
        fi
        log_success "PM2 安装成功"
    fi
}

check_disk_space() {
    log "检查磁盘空间..."
    
    local available_mb=$(df -m "/opt" 2>/dev/null | awk 'NR==2 {print $4}')
    
    if [[ -z "$available_mb" ]]; then
        log_warn "无法检查 /opt 目录磁盘空间"
        return
    fi
    
    if [[ "$available_mb" -lt "$MIN_DISK_SPACE_MB" ]]; then
        log_error "磁盘空间不足 (可用: ${available_mb}MB，要求: ${MIN_DISK_SPACE_MB}MB)"
        exit 1
    fi
    
    log_success "磁盘空间充足: ${available_mb}MB"
}

check_permissions() {
    log "检查权限..."
    
    if [[ ! -w "/opt" ]] && [[ ! -d "$DEPLOY_DIR" ]]; then
        log_error "没有 /opt 目录的写入权限，请使用 sudo 运行"
        exit 1
    fi
    
    log_success "权限检查通过"
}

# ==================== 部署功能 ====================
copy_to_deploy() {
    log "复制项目到 ${DEPLOY_DIR}..."
    
    # 获取当前脚本所在目录（项目根目录）
    local source_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
    
    # 创建目标目录
    mkdir -p "$DEPLOY_DIR"
    
    # 复制项目文件（排除 node_modules 和不必要的文件）
    if rsync -av --delete \
        --exclude 'node_modules' \
        --exclude '.git' \
        --exclude 'backups' \
        --exclude '*.log' \
        --exclude '.env' \
        --exclude 'openspec' \
        --exclude 'test-api*.mjs' \
        "$source_dir/" "$DEPLOY_DIR/"; then
        log_success "项目复制成功"
    else
        log_error "项目复制失败"
        exit 1
    fi
}

update_repository() {
    log "更新项目文件..."
    
    # 获取当前脚本所在目录（项目根目录）
    local source_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
    
    # 复制项目文件（排除 node_modules 和不必要的文件）
    if rsync -av --delete \
        --exclude 'node_modules' \
        --exclude '.git' \
        --exclude 'backups' \
        --exclude '*.log' \
        --exclude '.env' \
        --exclude 'openspec' \
        --exclude 'test-api*.mjs' \
        "$source_dir/" "$DEPLOY_DIR/"; then
        log_success "项目更新成功"
    else
        log_error "项目更新失败"
        exit 1
    fi
}

install_dependencies() {
    log "安装依赖..."
    cd "$DEPLOY_DIR"
    
    if npm install; then
        log_success "依赖安装成功"
    else
        log_error "依赖安装失败"
        exit 1
    fi
}

backup_build() {
    if [[ -d "${DEPLOY_DIR}/build" ]]; then
        log "备份当前构建..."
        mkdir -p "$BACKUP_DIR"
        local backup_name="build_$(date '+%Y%m%d_%H%M%S')"
        cp -r "${DEPLOY_DIR}/build" "${BACKUP_DIR}/${backup_name}"
        
        # 只保留最近 3 个备份
        ls -t "${BACKUP_DIR}" | tail -n +4 | xargs -r -I {} rm -rf "${BACKUP_DIR}/{}"
        
        log_success "构建已备份: ${backup_name}"
    fi
}

build_production() {
    log "构建生产版本..."
    cd "$DEPLOY_DIR"
    
    # 先同步 SvelteKit 类型定义
    log "同步 SvelteKit 配置..."
    npx svelte-kit sync
    
    if npm run build; then
        log_success "构建成功"
    else
        log_error "构建失败"
        exit 1
    fi
}

rollback() {
    log "回滚到上一版本..."
    
    local latest_backup=$(ls -t "${BACKUP_DIR}" 2>/dev/null | head -n 1)
    
    if [[ -z "$latest_backup" ]]; then
        log_error "没有可用的备份版本"
        exit 1
    fi
    
    rm -rf "${DEPLOY_DIR}/build"
    cp -r "${BACKUP_DIR}/${latest_backup}" "${DEPLOY_DIR}/build"
    
    log_success "已回滚到: ${latest_backup}"
    restart_service
}

# ==================== 服务管理 ====================
start_service() {
    log "启动服务..."
    cd "$DEPLOY_DIR"
    
    # 先删除旧进程以加载新配置
    if pm2 list | grep -q "$APP_NAME"; then
        log "删除旧服务进程..."
        pm2 delete "$APP_NAME"
    fi
    
    pm2 start ecosystem.config.cjs
    pm2 save
    log_success "服务已启动"
}

stop_service() {
    log "停止服务..."
    
    if pm2 list | grep -q "$APP_NAME"; then
        pm2 stop "$APP_NAME"
        log_success "服务已停止"
    else
        log_warn "服务未运行"
    fi
    exit 0
}

restart_service() {
    log "重启服务..."
    
    if pm2 list | grep -q "$APP_NAME"; then
        pm2 restart "$APP_NAME"
        log_success "服务已重启"
    else
        start_service
    fi
}

show_status() {
    echo ""
    echo "服务状态:"
    echo "─────────────────────────────────────"
    pm2 list
    echo ""
    echo "部署目录: ${DEPLOY_DIR}"
    echo "日志文件: ${LOG_FILE}"
    exit 0
}

show_logs() {
    local lines=${1:-50}
    
    if pm2 list | grep -q "$APP_NAME"; then
        pm2 logs "$APP_NAME" --lines "$lines" --nostream
    else
        log_error "服务未运行"
    fi
    exit 0
}

# ==================== 主函数 ====================
main() {
    local port=$DEFAULT_PORT
    local action="deploy"
    
    # 解析命令行参数
    while [[ $# -gt 0 ]]; do
        case $1 in
            --help)
                show_help
                ;;
            --version)
                show_version
                ;;
            --status)
                show_status
                ;;
            --logs)
                show_logs "${2:-50}"
                ;;
            --stop)
                stop_service
                ;;
            --restart)
                restart_service
                exit 0
                ;;
            --rollback)
                rollback
                exit 0
                ;;
            --port)
                port="$2"
                shift
                ;;
            *)
                log_error "未知选项: $1"
                show_help
                ;;
        esac
        shift
    done
    
    # 更新端口配置
    export PORT=$port
    
    log "=========================================="
    log "开始部署 ${APP_NAME}"
    log "=========================================="
    
    # 环境检查
    check_node_version
    check_required_tools
    check_pm2
    check_disk_space
    check_permissions
    
    # 部署逻辑
    if [[ -d "$DEPLOY_DIR" ]]; then
        update_repository
    else
        copy_to_deploy
    fi
    
    # 备份旧构建
    backup_build
    
    # 安装依赖并构建
    install_dependencies
    build_production
    
    # 启动服务
    start_service
    
    log "=========================================="
    log_success "部署完成！服务运行在端口 ${port}"
    log "=========================================="
    log "查看状态: $0 --status"
    log "查看日志: $0 --logs"
}

# 错误处理
trap 'log_error "部署过程中发生错误，请检查日志: ${LOG_FILE}"; exit 1' ERR

# 执行主函数
main "$@"

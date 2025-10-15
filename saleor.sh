#!/bin/bash

# SaleorGoat 管理脚本
# 使用方法: ./saleor.sh [命令]

set -e

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 打印带颜色的消息
print_info() {
    echo -e "${BLUE}ℹ️  $1${NC}"
}

print_success() {
    echo -e "${GREEN}✅ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠️  $1${NC}"
}

print_error() {
    echo -e "${RED}❌ $1${NC}"
}

# 显示帮助信息
show_help() {
    echo "SaleorGoat 管理脚本"
    echo ""
    echo "使用方法: ./saleor.sh [命令]"
    echo ""
    echo "可用命令:"
    echo "  start     启动所有服务"
    echo "  stop      停止所有服务"
    echo "  restart   重启所有服务"
    echo "  reset     完全重置（删除所有数据）"
    echo "  status    查看服务状态"
    echo "  logs      查看服务日志"
    echo "  shell     进入 API 容器 shell"
    echo "  help      显示此帮助信息"
    echo ""
    echo "示例:"
    echo "  ./saleor.sh start"
    echo "  ./saleor.sh logs api"
    echo "  ./saleor.sh shell"
}

# 启动服务
start_services() {
    print_info "启动 SaleorGoat 服务..."
    docker compose up -d
    print_success "服务启动完成！"
    print_info "访问地址:"
    echo "  - API: https://api.saleor.tattoogoat.com/"
    echo "  - Dashboard: https://dashboard.saleor.tattoogoat.com/"
    echo "  - Storefront: https://storefront.saleor.tattoogoat.com/"
}

# 停止服务
stop_services() {
    print_info "停止 SaleorGoat 服务..."
    docker compose down
    print_success "服务已停止！"
}

# 重启服务
restart_services() {
    print_info "重启 SaleorGoat 服务..."
    docker compose down
    docker compose up -d
    print_success "服务重启完成！"
}

# 查看服务状态
show_status() {
    print_info "服务状态:"
    docker compose ps
    echo ""
    print_info "网络状态:"
    docker network ls | grep saleorgoat
}

# 查看日志
show_logs() {
    local service=${1:-""}
    if [ -n "$service" ]; then
        print_info "查看 $service 服务日志..."
        docker compose logs -f "$service"
    else
        print_info "查看所有服务日志..."
        docker compose logs -f
    fi
}

# 完全重置
reset_all() {
    print_warning "⚠️  这将删除所有数据，包括数据库、媒体文件和缓存！"
    read -p "确定要继续吗？(y/N): " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        print_info "停止并删除所有容器和数据..."
        docker compose down -v
        
        print_info "重新构建并启动服务..."
        docker compose up --build -d
        
        print_info "等待服务就绪..."
        sleep 30
        
        print_info "运行数据库迁移..."
        docker compose exec api python3 manage.py migrate
        
        print_info "填充示例数据..."
        docker compose exec api python3 manage.py populatedb
        
        print_info "创建超级用户..."
        source backend.env
        docker compose exec -e DJANGO_SUPERUSER_EMAIL=${DJANGO_SUPERUSER_EMAIL} -e DJANGO_SUPERUSER_USERNAME=${DJANGO_SUPERUSER_USERNAME} -e DJANGO_SUPERUSER_PASSWORD=${DJANGO_SUPERUSER_PASSWORD} api python3 manage.py createsuperuser --noinput
        
        print_success "完全重置完成！"
        print_info "访问地址:"
        echo "  - API: https://api.saleor.tattoogoat.com/"
        echo "  - Dashboard: https://dashboard.saleor.tattoogoat.com/"
        echo "  - Storefront: https://storefront.saleor.tattoogoat.com/"
    else
        print_info "操作已取消"
    fi
}

# 进入容器 shell
enter_shell() {
    local service=${1:-"api"}
    print_info "进入 $service 容器..."
    docker compose exec "$service" /bin/bash
}

# 主函数
main() {
    case "${1:-help}" in
        "start")
            start_services
            ;;
        "stop")
            stop_services
            ;;
        "restart")
            restart_services
            ;;
        "reset")
            reset_all
            ;;
        "status")
            show_status
            ;;
        "logs")
            show_logs "$2"
            ;;
        "shell")
            enter_shell "$2"
            ;;
        "help"|"-h"|"--help")
            show_help
            ;;
        *)
            print_error "未知命令: $1"
            echo ""
            show_help
            exit 1
            ;;
    esac
}

# 执行主函数
main "$@"

# 🛍️ Saleor All-in-One Platform

一个完整的 Saleor 电商平台，包含前端商店、管理后台、API 和所有必要的服务。

## 🚀 快速开始

### 一键启动所有服务

```bash
./start-all.sh
```

这个脚本会自动：
- 停止现有容器
- 启动所有服务
- 运行数据库迁移
- 创建示例数据
- 创建管理员用户
- 构建并启动前端商店

### 手动启动

```bash
# 启动所有服务
docker compose up -d

# 运行迁移和创建数据
docker compose exec api python manage.py migrate
docker compose exec api python manage.py populatedb
docker compose exec api python manage.py createsuperuser --noinput --email web@tschenfeng.com --username doge
```

## 🏗️ 架构组件

### 核心服务

| 服务 | 端口 | 描述 | 访问地址 |
|------|------|------|----------|
| **API** | 8000 | GraphQL API 后端 | https://api.saleor.tattoogoat.com |
| **Dashboard** | 9000 | 管理后台 | https://dashboard.saleor.tattoogoat.com |
| **Storefront** | 3030 | 客户前端商店 | https://storefront.saleor.tattoogoat.com |
| **Database** | 5432 | PostgreSQL 数据库 | localhost:5432 |
| **Redis** | 6379 | 缓存和消息队列 | localhost:6379 |
| **Worker** | - | 后台任务处理器 | - |

### 辅助服务

| 服务 | 端口 | 描述 | 访问地址 |
|------|------|------|----------|
| **Jaeger** | 16686 | 分布式追踪 | http://localhost:16686 |
| **Mailpit** | 8025 | 邮件测试工具 | https://mailpit.saleor.tattoogoat.com |
| **NPM** | 81 | 反向代理管理 | http://localhost:81 |

## 🔧 配置说明

### 环境变量文件

- `backend.env` - 后端服务配置
- `common.env` - 通用配置
- `storefront.env` - 前端商店配置

### 主要配置项

```bash
# API 配置
API_URI=https://api.saleor.tattoogoat.com/graphql/
DASHBOARD_URL=https://dashboard.saleor.tattoogoat.com/
STOREFRONT_URL=https://storefront.saleor.tattoogoat.com/

# 数据库配置
POSTGRES_USER=doge
POSTGRES_PASSWORD=doge2010
POSTGRES_DB=dogesale

# Redis 配置
REDIS_PASSWORD=doge2010
```

## 🛠️ 开发指南

### 本地开发访问

```bash
# 管理后台
http://localhost:9000

# 客户商店
http://localhost:3030

# API 端点
http://localhost:8000/graphql/

# 邮件测试
http://localhost:8025
```

### 常用命令

```bash
# 查看服务状态
docker compose ps

# 查看日志
docker compose logs -f [service_name]

# 重启服务
docker compose restart [service_name]

# 停止所有服务
docker compose down

# 完全清理（包括数据）
docker compose down -v
```

### 数据库操作

```bash
# 进入数据库容器
docker compose exec db psql -U doge -d dogesale

# 备份数据库
docker compose exec db pg_dump -U doge dogesale > backup.sql

# 恢复数据库
docker compose exec -T db psql -U doge dogesale < backup.sql
```

## 🔐 默认管理员账户

```
Email:    web@tschenfeng.com
Username: doge
Password: doge.2010
```

## 📁 项目结构

```
saleor-platform-tschenfeng/
├── storefront/                 # Saleor 官方前端商店
│   ├── src/                   # 源代码
│   ├── Dockerfile             # 前端构建配置
│   └── package.json           # 依赖配置
├── docker-compose.yml         # 所有服务配置
├── backend.env               # 后端环境变量
├── common.env                # 通用环境变量
├── storefront.env            # 前端环境变量
├── start-all.sh              # 一键启动脚本
├── run.sh                    # 原始启动脚本
└── README.md                 # 项目文档
```

## 🌐 域名配置

项目使用以下域名（需要在 DNS 中配置）：

- `api.saleor.tattoogoat.com` - API 服务
- `dashboard.saleor.tattoogoat.com` - 管理后台
- `storefront.saleor.tattoogoat.com` - 客户商店
- `mailpit.saleor.tattoogoat.com` - 邮件服务

## 🔧 故障排除

### 常见问题

1. **服务启动失败**
   ```bash
   # 检查日志
   docker compose logs [service_name]
   
   # 重启服务
   docker compose restart [service_name]
   ```

2. **数据库连接问题**
   ```bash
   # 检查数据库状态
   docker compose ps db
   
   # 查看数据库日志
   docker compose logs db
   ```

3. **前端构建失败**
   ```bash
   # 重新构建前端
   docker compose build storefront
   docker compose up -d storefront
   ```

4. **端口冲突**
   ```bash
   # 检查端口占用
   netstat -tulpn | grep :8000
   
   # 修改 docker-compose.yml 中的端口映射
   ```

### 性能优化

1. **增加资源限制**
   ```yaml
   deploy:
     resources:
       limits:
         memory: 2G
         cpus: '1.0'
   ```

2. **启用 Redis 持久化**
   ```yaml
   volumes:
     - saleor-redis:/data
   command: redis-server --appendonly yes
   ```

## 📚 相关文档

- [Saleor 官方文档](https://docs.saleor.io/)
- [GraphQL API 文档](https://docs.saleor.io/docs/3.x/developer/graphql-api/)
- [前端开发指南](https://docs.saleor.io/docs/3.x/developer/storefront/)
- [部署指南](https://docs.saleor.io/docs/3.x/deployment/)

## 🤝 贡献

欢迎提交 Issue 和 Pull Request！

## 📄 许可证

本项目基于 MIT 许可证开源。

# Tuna Java 前后端分离项目

## 项目结构

```
tuna-java/
├── backend/          # 后端代码
│   ├── common/       # 公共模块（配置、数据库、模型、仓库）
│   ├── api/          # 用户端API模块（端口8912）
│   ├── admin/        # 管理端API模块（端口8913）
│   ├── sql/          # SQL初始化脚本
│   └── pom.xml       # Maven父POM
├── frontend/         # 前端页面
│   ├── user/         # 用户端页面
│   └── admin/        # 管理端页面
└── README.md
```

## 数据库配置

- Host: 127.0.0.1
- Port: 6666
- User: agile
- Password: agile
- Database: tuna
- Table: user_info_tab

## 初始化数据库

执行以下SQL命令创建数据库和表：

```bash
mysql -h 127.0.0.1 -P 6666 -u agile -pagile < backend/sql/init.sql
```

或者直接在MySQL客户端执行 `backend/sql/init.sql` 文件中的内容。

## 环境要求

- JDK 11 或更高版本
- Maven 3.6 或更高版本
- MySQL 5.7 或更高版本

## 编译项目

```bash
cd backend
mvn clean install
```

## 运行后端

### 运行API服务（用户端，端口8912）

```bash
cd backend/api
mvn spring-boot:run
```

或者：

```bash
cd backend
java -jar api/target/api-1.0.0.jar
```

### 运行Admin服务（管理端，端口8913）

```bash
cd backend/admin
mvn spring-boot:run
```

或者：

```bash
cd backend
java -jar admin/target/admin-1.0.0.jar
```

## 访问前端

- 用户端: 在浏览器中打开 `frontend/user/index.html`
- 管理端: 在浏览器中打开 `frontend/admin/index.html`

## API接口

### 用户端API (端口8912)

- `POST /api/submit` - 提交用户资料
  ```json
  {
    "name": "张三",
    "email": "zhangsan@example.com",
    "phone": "13800138000",
    "hobby": "阅读",
    "age": 25,
    "address": "北京市朝阳区"
  }
  ```

- `GET /api/health` - 健康检查

### 管理端API (端口8913)

- `GET /admin/users` - 获取所有用户列表
- `PUT /admin/users/:id/status` - 更新用户审核状态
  ```json
  {
    "status": "approved"  // 或 "rejected"
  }
  ```
- `DELETE /admin/users/:id` - 删除用户
- `GET /admin/health` - 健康检查

## 环境变量（可选）

可以通过环境变量覆盖默认配置：

- `DB_HOST` - 数据库主机（默认: 127.0.0.1）
- `DB_PORT` - 数据库端口（默认: 6666）
- `DB_USER` - 数据库用户名（默认: agile）
- `DB_PASSWORD` - 数据库密码（默认: agile）
- `DB_NAME` - 数据库名称（默认: tuna）
- `API_PORT` - API服务端口（默认: 8912）
- `ADMIN_PORT` - Admin服务端口（默认: 8913）

## 技术栈

- Spring Boot 2.7.14
- MySQL 8.0
- HikariCP（连接池）
- Maven


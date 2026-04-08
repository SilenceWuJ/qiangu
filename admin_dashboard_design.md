# 千古应用管理员后台设计

## 技术栈
- **前端**: React + TypeScript + Ant Design
- **后端**: Node.js + Express + MySQL
- **认证**: JWT + RBAC
- **图表**: ECharts / Chart.js
- **实时更新**: Socket.io

## 功能模块

### 1. 仪表板 (Dashboard)
#### 核心指标卡片
- 总用户数
- 今日活跃用户
- 新增用户（今日/本周/本月）
- 总消息数
- 今日消息数
- 平均响应时间
- 系统健康状态

#### 实时图表
- 用户增长趋势（日/周/月）
- 消息量趋势
- 活跃用户时段分布
- 热门Agent使用排行
- 用户地域分布

### 2. 用户管理
#### 用户列表
- 表格显示所有用户
- 搜索：邮箱、用户名、用户ID
- 筛选：注册时间、最后登录、状态
- 排序：注册时间、消息数、活跃度

#### 用户详情
- 基本信息：ID、邮箱、注册时间、最后登录
- 设备信息：使用的设备列表
- 聊天统计：总消息数、常用Agent
- 操作历史：登录记录、操作日志
- 管理操作：禁用/启用、重置密码、发送通知

### 3. 聊天记录管理
#### 会话列表
- 按用户查看所有会话
- 搜索：用户ID、Agent ID、关键词
- 筛选：时间范围、Agent类型
- 导出：JSON/CSV格式

#### 消息查看
- 完整的对话记录
- 消息类型筛选（文本/图片/语音）
- 敏感词检测和标记
- 批量删除/导出

### 4. Agent管理
#### Agent列表
- 所有Agent的基本信息
- 使用统计：使用次数、用户数、评分
- 状态管理：启用/禁用、推荐设置
- 配置编辑：系统提示词、参数设置

#### Agent创建/编辑
- 基本信息表单
- 系统提示词编辑器（支持Markdown）
- API配置
- 测试功能：实时测试Agent响应

### 5. 数据分析
#### 用户行为分析
- 用户留存率分析
- 用户活跃度分析
- 用户流失预警
- 用户价值分层（RFM模型）

#### 内容分析
- 热门话题分析
- 情感分析统计
- 消息长度分布
- 响应时间分析

#### 业务指标
- DAU/MAU/WAU
- 会话时长分布
- 消息转化率
- 用户满意度（评分）

### 6. 系统监控
#### 性能监控
- API响应时间监控
- 数据库性能监控
- 服务器资源使用（CPU/内存/磁盘）
- 错误率监控

#### 日志查看
- 实时日志流
- 错误日志筛选
- 操作审计日志
- 登录日志

### 7. 内容审核
#### 敏感词管理
- 敏感词库管理
- 自动审核规则
- 审核队列
- 人工审核界面

#### 举报处理
- 用户举报列表
- 举报内容查看
- 处理状态跟踪
- 处理结果反馈

### 8. 推送管理
#### 消息推送
- 推送目标选择（全体/分组/单个）
- 推送内容编辑
- 推送时间设置
- 推送效果统计

#### 通知模板
- 模板管理
- 变量支持
- 预览功能
- A/B测试

## 界面设计

### 布局结构
```
+---------------------------------------------------+
|  Logo | 搜索框 | 通知 | 用户头像                  |
+---------------------------------------------------+
| 菜单栏 |                                         |
|        |              主内容区                   |
|        |                                         |
|        |                                         |
+---------------------------------------------------+
```

### 菜单结构
```
- 仪表板
- 用户管理
  - 用户列表
  - 用户分组
  - 用户标签
- 聊天管理
  - 会话列表
  - 消息审核
  - 敏感词管理
- Agent管理
  - Agent列表
  - 创建Agent
  - 分类管理
- 数据分析
  - 用户分析
  - 内容分析
  - 业务报表
- 系统设置
  - 基本设置
  - 权限管理
  - 日志查看
- 推送管理
  - 消息推送
  - 模板管理
```

## 权限系统 (RBAC)

### 角色定义
1. **超级管理员**：所有权限
2. **运营管理员**：用户管理、内容审核、推送管理
3. **数据分析师**：数据分析、报表查看
4. **客服人员**：用户查看、消息查看
5. **开发人员**：系统监控、日志查看

### 权限列表
- `user:read` - 查看用户
- `user:write` - 编辑用户
- `user:delete` - 删除用户
- `chat:read` - 查看聊天记录
- `chat:delete` - 删除聊天记录
- `agent:read` - 查看Agent
- `agent:write` - 编辑Agent
- `analytics:read` - 查看分析数据
- `system:monitor` - 系统监控
- `push:send` - 发送推送
- `content:moderate` - 内容审核

## API接口

### 管理员认证
```http
POST /admin/auth/login
{
  "username": "admin",
  "password": "password"
}
```

### 获取统计数据
```http
GET /admin/stats/overview
GET /admin/stats/users
GET /admin/stats/messages
```

### 用户管理
```http
GET    /admin/users
GET    /admin/users/{id}
PUT    /admin/users/{id}
DELETE /admin/users/{id}
POST   /admin/users/{id}/disable
POST   /admin/users/{id}/enable
```

### 聊天记录
```http
GET    /admin/chats
GET    /admin/chats/{session_id}
DELETE /admin/chats/{session_id}
GET    /admin/chats/{session_id}/messages
```

### Agent管理
```http
GET    /admin/agents
POST   /admin/agents
PUT    /admin/agents/{id}
DELETE /admin/agents/{id}
```

## 数据库表（管理员相关）

```sql
-- 管理员用户表
CREATE TABLE admin_users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) UNIQUE NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    display_name VARCHAR(100),
    avatar_url VARCHAR(500),
    role_id INT NOT NULL,
    is_active BOOLEAN DEFAULT TRUE,
    last_login_at TIMESTAMP NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (role_id) REFERENCES admin_roles(id)
);

-- 管理员角色表
CREATE TABLE admin_roles (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(50) UNIQUE NOT NULL,
    description TEXT,
    permissions JSON NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 管理员操作日志表
CREATE TABLE admin_audit_logs (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    admin_user_id INT NOT NULL,
    action VARCHAR(100) NOT NULL,
    resource_type VARCHAR(50),
    resource_id VARCHAR(100),
    details JSON,
    ip_address VARCHAR(45),
    user_agent TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (admin_user_id) REFERENCES admin_users(id)
);

-- 系统设置表
CREATE TABLE system_settings (
    id INT AUTO_INCREMENT PRIMARY KEY,
    key VARCHAR(100) UNIQUE NOT NULL,
    value JSON NOT NULL,
    description TEXT,
    updated_by INT,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (updated_by) REFERENCES admin_users(id)
);

-- 推送记录表
CREATE TABLE push_records (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(200) NOT NULL,
    content TEXT NOT NULL,
    target_type ENUM('all', 'group', 'user') NOT NULL,
    target_ids JSON,
    sent_by INT NOT NULL,
    sent_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    delivered_count INT DEFAULT 0,
    opened_count INT DEFAULT 0,
    FOREIGN KEY (sent_by) REFERENCES admin_users(id)
);

-- 内容审核记录表
CREATE TABLE content_moderation (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    content_type ENUM('message', 'profile', 'comment') NOT NULL,
    content_id VARCHAR(100) NOT NULL,
    content TEXT NOT NULL,
    status ENUM('pending', 'approved', 'rejected', 'deleted') DEFAULT 'pending',
    reason TEXT,
    reviewed_by INT,
    reviewed_at TIMESTAMP NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_status (status),
    INDEX idx_content_type (content_type),
    FOREIGN KEY (reviewed_by) REFERENCES admin_users(id)
);
```

## 部署架构

### 开发环境
- 本地开发服务器
- 测试数据库
- 开发工具链

### 生产环境
```
+-------------------+     +-------------------+     +-------------------+
|   负载均衡器      |     |   负载均衡器      |     |   负载均衡器      |
|   (Nginx)         |     |   (Nginx)         |     |   (Nginx)         |
+-------------------+     +-------------------+     +-------------------+
         |                         |                         |
+-------------------+     +-------------------+     +-------------------+
|   Web服务器       |     |   API服务器       |     |   实时服务器      |
|   (React App)     |     |   (Node.js)       |     |   (Socket.io)     |
+-------------------+     +-------------------+     +-------------------+
         |                         |                         |
         +-------------------------+-------------------------+
                                   |
                        +-----------------------+
                        |       数据库集群       |
                        |   (MySQL + Redis)     |
                        +-----------------------+
```

### 监控告警
- **应用监控**: New Relic / Datadog
- **日志收集**: ELK Stack
- **错误追踪**: Sentry
- **性能测试**: JMeter
- **安全扫描**: OWASP ZAP

## 安全考虑

### 1. 认证安全
- 强制使用强密码
- 多因素认证（MFA）
- 登录失败锁定
- Session超时

### 2. 数据安全
- 数据传输加密（HTTPS）
- 数据存储加密
- 敏感信息脱敏
- 访问日志记录

### 3. 操作安全
- 操作确认对话框
- 危险操作二次验证
- 操作不可逆警告
- 操作记录审计

### 4. 网络安全
- IP白名单限制
- 请求频率限制
- SQL注入防护
- XSS/CSRF防护

## 开发计划

### 第一阶段（2周）
- 基础框架搭建
- 用户登录/权限系统
- 仪表板基础功能
- 用户列表查看

### 第二阶段（3周）
- 用户详情页面
- 聊天记录查看
- Agent管理
- 基础数据分析

### 第三阶段（2周）
- 内容审核系统
- 推送管理系统
- 系统设置
- 操作日志

### 第四阶段（1周）
- 性能优化
- 安全加固
- 文档编写
- 测试部署

## 维护计划

### 日常维护
- 每日备份检查
- 错误日志审查
- 性能监控
- 安全扫描

### 定期维护
- 每周数据清理
- 每月系统更新
- 每季度安全审计
- 每年架构评审

## 成本估算

### 基础设施
- 服务器费用：$200/月
- 数据库费用：$100/月
- CDN费用：$50/月
- 监控服务：$50/月

### 开发成本
- 前端开发：2人 × 4周
- 后端开发：2人 × 4周
- 测试部署：1人 × 2周

### 维护成本
- 日常维护：0.5人/月
- 紧急响应：按需

这个管理员后台系统将为您提供完整的数据可视化管理能力，让您能够：
1. 实时监控应用状态
2. 管理用户和内容
3. 分析用户行为
4. 优化AI助手性能
5. 确保系统安全稳定
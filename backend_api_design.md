# 千古应用后端API设计

## 基础信息
- **基础URL**: `https://api.qiangu.com/v1`
- **认证方式**: JWT Token
- **数据格式**: JSON
- **编码**: UTF-8

## 认证API

### 1. Apple登录
```http
POST /auth/apple
Content-Type: application/json

请求体:
{
  "identity_token": "apple_identity_token",
  "authorization_code": "authorization_code",
  "user_identifier": "user_identifier",
  "email": "user@example.com",
  "full_name": {
    "given_name": "张",
    "family_name": "三"
  }
}

响应:
{
  "success": true,
  "data": {
    "user": {
      "id": "user_123",
      "email": "user@example.com",
      "display_name": "张三",
      "avatar_url": null
    },
    "token": "jwt_token_here",
    "refresh_token": "refresh_token_here",
    "expires_in": 3600
  }
}
```

### 2. 微信登录
```http
POST /auth/wechat
Content-Type: application/json

请求体:
{
  "code": "wechat_auth_code",
  "encrypted_data": "encrypted_user_data",
  "iv": "encryption_iv"
}
```

### 3. 手机号登录
```http
POST /auth/phone
Content-Type: application/json

请求体:
{
  "phone": "+8613800138000",
  "verification_code": "123456"
}
```

### 4. 刷新Token
```http
POST /auth/refresh
Content-Type: application/json

请求体:
{
  "refresh_token": "refresh_token_here"
}
```

## 用户API

### 1. 获取用户信息
```http
GET /users/me
Authorization: Bearer {token}

响应:
{
  "success": true,
  "data": {
    "id": "user_123",
    "auth_provider": "apple",
    "email": "user@example.com",
    "phone": null,
    "display_name": "张三",
    "avatar_url": "https://example.com/avatar.jpg",
    "is_verified": true,
    "last_login_at": "2024-04-07T12:00:00Z",
    "created_at": "2024-01-01T00:00:00Z",
    "profile": {
      "gender": "male",
      "birth_date": "1990-01-01",
      "location": "北京",
      "bio": "喜欢学习和探索新事物",
      "education_level": "硕士",
      "occupation": "软件工程师"
    },
    "preferences": {
      "theme": "dark",
      "language": "zh",
      "notification_enabled": true,
      "auto_play_voice": false
    }
  }
}
```

### 2. 更新用户信息
```http
PUT /users/me
Authorization: Bearer {token}
Content-Type: application/json

请求体:
{
  "display_name": "新名字",
  "avatar_url": "https://new-avatar.com/image.jpg"
}
```

### 3. 更新用户资料
```http
PUT /users/me/profile
Authorization: Bearer {token}
Content-Type: application/json

请求体:
{
  "gender": "male",
  "birth_date": "1990-01-01",
  "location": "上海",
  "bio": "更新后的个人简介",
  "education_level": "博士",
  "occupation": "AI研究员"
}
```

### 4. 更新用户偏好
```http
PUT /users/me/preferences
Authorization: Bearer {token}
Content-Type: application/json

请求体:
{
  "theme": "dark",
  "language": "en",
  "notification_enabled": false,
  "auto_play_voice": true
}
```

## Agent API

### 1. 获取Agent列表
```http
GET /agents
Authorization: Bearer {token}

查询参数:
- category: 按分类筛选
- featured: 只获取推荐Agent
- search: 搜索关键词
- page: 页码（默认1）
- limit: 每页数量（默认20）

响应:
{
  "success": true,
  "data": {
    "agents": [
      {
        "id": "zhangxuefeng",
        "name": "张雪峰",
        "description": "考研指导专家...",
        "avatar_url": "https://...",
        "greeting_message": "你好！我是张雪峰...",
        "category": "education",
        "tags": ["教育", "考研", "职业规划"],
        "temperature": 0.7,
        "is_featured": true,
        "usage_count": 1500,
        "average_rating": 4.8
      }
    ],
    "pagination": {
      "total": 5,
      "page": 1,
      "limit": 20,
      "total_pages": 1
    }
  }
}
```

### 2. 获取单个Agent详情
```http
GET /agents/{agent_id}
Authorization: Bearer {token}
```

### 3. 搜索Agent
```http
GET /agents/search
Authorization: Bearer {token}

查询参数:
- q: 搜索关键词
- categories: 分类，多个用逗号分隔
```

## 聊天会话API

### 1. 获取会话列表
```http
GET /chat/sessions
Authorization: Bearer {token}

查询参数:
- agent_id: 按Agent筛选
- active: 只获取活跃会话
- pinned: 只获取置顶会话
- page: 页码
- limit: 每页数量

响应:
{
  "success": true,
  "data": {
    "sessions": [
      {
        "id": "session_123",
        "agent_id": "zhangxuefeng",
        "agent_name": "张雪峰",
        "title": "关于考研选择的讨论",
        "last_message": "我觉得计算机专业前景很好...",
        "message_count": 15,
        "is_active": true,
        "is_pinned": false,
        "last_activity_at": "2024-04-07T14:30:00Z",
        "created_at": "2024-04-07T10:00:00Z"
      }
    ]
  }
}
```

### 2. 创建新会话
```http
POST /chat/sessions
Authorization: Bearer {token}
Content-Type: application/json

请求体:
{
  "agent_id": "zhangxuefeng",
  "title": "考研咨询"
}

响应:
{
  "success": true,
  "data": {
    "session": {
      "id": "new_session_id",
      "agent_id": "zhangxuefeng",
      "title": "考研咨询",
      "is_active": true,
      "created_at": "2024-04-07T15:00:00Z"
    },
    "greeting": "你好！我是张雪峰，关于考研、专业选择、职业规划的问题都可以问我。"
  }
}
```

### 3. 更新会话
```http
PUT /chat/sessions/{session_id}
Authorization: Bearer {token}
Content-Type: application/json

请求体:
{
  "title": "更新后的标题",
  "is_pinned": true
}
```

### 4. 删除会话
```http
DELETE /chat/sessions/{session_id}
Authorization: Bearer {token}
```

## 消息API

### 1. 获取会话消息
```http
GET /chat/sessions/{session_id}/messages
Authorization: Bearer {token}

查询参数:
- before: 获取此时间之前的消息
- after: 获取此时间之后的消息
- limit: 消息数量（默认50，最大200）

响应:
{
  "success": true,
  "data": {
    "messages": [
      {
        "id": "msg_123",
        "content": "你好，我想咨询考研问题",
        "message_type": "text",
        "is_user_message": true,
        "sent_at": "2024-04-07T10:05:00Z",
        "read_at": "2024-04-07T10:05:30Z"
      },
      {
        "id": "msg_124",
        "content": "你好！我是张雪峰，很高兴为你解答考研问题。",
        "message_type": "text",
        "is_user_message": false,
        "agent_id": "zhangxuefeng",
        "model_used": "gpt-4",
        "tokens_used": 45,
        "sent_at": "2024-04-07T10:05:30Z"
      }
    ],
    "has_more": true,
    "next_cursor": "timestamp_20240407100400"
  }
}
```

### 2. 发送消息
```http
POST /chat/sessions/{session_id}/messages
Authorization: Bearer {token}
Content-Type: application/json

请求体:
{
  "content": "计算机专业的前景如何？",
  "message_type": "text"
}

响应:
{
  "success": true,
  "data": {
    "user_message": {
      "id": "msg_125",
      "content": "计算机专业的前景如何？",
      "is_user_message": true,
      "sent_at": "2024-04-07T10:06:00Z"
    },
    "ai_response": {
      "id": "msg_126",
      "content": "计算机专业目前前景非常好...",
      "is_user_message": false,
      "agent_id": "zhangxuefeng",
      "model_used": "gpt-4",
      "tokens_used": 120,
      "sent_at": "2024-04-07T10:06:05Z"
    }
  }
}
```

### 3. 流式响应（SSE）
```http
GET /chat/sessions/{session_id}/stream
Authorization: Bearer {token}
Accept: text/event-stream

事件流:
event: message
data: {"type": "chunk", "content": "计算机"}

event: message
data: {"type": "chunk", "content": "专业"}

event: message
data: {"type": "complete", "message_id": "msg_126", "tokens_used": 120}
```

### 4. 编辑消息
```http
PUT /chat/messages/{message_id}
Authorization: Bearer {token}
Content-Type: application/json

请求体:
{
  "content": "修正后的消息内容"
}
```

### 5. 删除消息
```http
DELETE /chat/messages/{message_id}
Authorization: Bearer {token}
```

## 同步API

### 1. 注册设备
```http
POST /sync/devices
Authorization: Bearer {token}
Content-Type: application/json

请求体:
{
  "device_id": "ios_device_123",
  "device_type": "ios",
  "device_model": "iPhone 15 Pro",
  "os_version": "17.4",
  "app_version": "1.0.0",
  "push_token": "apns_token_here"
}
```

### 2. 获取同步状态
```http
GET /sync/status
Authorization: Bearer {token}

响应:
{
  "success": true,
  "data": {
    "last_sync_at": "2024-04-07T12:00:00Z",
    "devices": [
      {
        "device_id": "ios_device_123",
        "device_type": "ios",
        "last_sync_at": "2024-04-07T12:00:00Z",
        "sync_status": "online"
      }
    ],
    "pending_changes": {
      "messages": 5,
      "sessions": 1
    }
  }
}
```

### 3. 上传本地数据
```http
POST /sync/upload
Authorization: Bearer {token}
Content-Type: application/json

请求体:
{
  "device_id": "ios_device_123",
  "sync_type": "full",
  "data": {
    "sessions": [
      {
        "local_id": "local_session_1",
        "agent_id": "zhangxuefeng",
        "title": "本地会话",
        "last_message": "最后一条消息",
        "message_count": 10,
        "last_activity_at": "2024-04-07T11:00:00Z",
        "created_at": "2024-04-07T10:00:00Z"
      }
    ],
    "messages": [
      {
        "local_id": "local_msg_1",
        "session_local_id": "local_session_1",
        "content": "本地消息",
        "is_user_message": true,
        "sent_at": "2024-04-07T10:05:00Z"
      }
    ]
  }
}
```

### 4. 下载服务器数据
```http
GET /sync/download
Authorization: Bearer {token}

查询参数:
- since: 从此时间之后的数据
- device_id: 设备ID

响应:
{
  "success": true,
  "data": {
    "sessions": [...],
    "messages": [...],
    "sync_timestamp": "2024-04-07T12:00:00Z",
    "has_more": false
  }
}
```

## 统计API

### 1. 获取用户统计
```http
GET /stats/user
Authorization: Bearer {token}

查询参数:
- period: day/week/month/year
- start_date: 开始日期
- end_date: 结束日期

响应:
{
  "success": true,
  "data": {
    "summary": {
      "total_messages_sent": 150,
      "total_messages_received": 150,
      "total_usage_minutes": 1250,
      "most_used_agent": "zhangxuefeng",
      "most_used_agent_count": 85
    },
    "daily_stats": [
      {
        "date": "2024-04-07",
        "messages_sent": 15,
        "messages_received": 15,
        "usage_minutes": 45
      }
    ],
    "agent_usage": [
      {
        "agent_id": "zhangxuefeng",
        "agent_name": "张雪峰",
        "message_count": 85,
        "usage_minutes": 650
      }
    ]
  }
}
```

### 2. 获取应用总体统计（管理员）
```http
GET /stats/overview
Authorization: Bearer {admin_token}

响应:
{
  "success": true,
  "data": {
    "users": {
      "total": 1000,
      "active_today": 150,
      "new_today": 25,
      "growth_rate": "2.5%"
    },
    "messages": {
      "total": 50000,
      "today": 1500,
      "avg_per_user": 50
    },
    "agents": {
      "most_popular": "zhangxuefeng",
      "total_sessions": 3000,
      "avg_rating": 4.7
    },
    "revenue": {
      "today": 1500.00,
      "month": 45000.00
    }
  }
}
```

## 管理API（管理员）

### 1. 获取所有用户
```http
GET /admin/users
Authorization: Bearer {admin_token}

查询参数:
- search: 搜索邮箱/名称
- status: active/inactive
- page: 页码
- limit: 每页数量
```

### 2. 获取用户详情
```http
GET /admin/users/{user_id}
Authorization: Bearer {admin_token}
```

### 3. 获取用户聊天记录
```http
GET /admin/users/{user_id}/chats
Authorization: Bearer {admin_token}
```

### 4. 管理Agent
```http
POST /admin/agents
Authorization: Bearer {admin_token}
Content-Type: application/json

请求体:
{
  "id": "new_agent",
  "name": "新助手",
  "description": "助手描述",
  "category": "education",
  "system_prompt": "你是一个专业的助手",
  "temperature": 0.7,
  "is_active": true
}
```

## WebSocket实时通信

### 连接URL
```
wss://api.qiangu.com/v1/ws?token={jwt_token}
```

### 事件类型
1. **message_received** - 收到新消息
2. **session_updated** - 会话更新
3. **typing_indicator** - 对方正在输入
4. **presence** - 用户在线状态
5. **sync_notification** - 同步通知

### 消息格式
```json
{
  "event": "message_received",
  "data": {
    "session_id": "session_123",
    "message": {
      "id": "msg_127",
      "content": "新消息内容",
      "is_user_message": false,
      "sent_at": "2024-04-07T15:00:00Z"
    }
  },
  "timestamp": "2024-04-07T15:00:00Z"
}
```

## 错误处理

### 错误响应格式
```json
{
  "success": false,
  "error": {
    "code": "INVALID_TOKEN",
    "message": "Token无效或已过期",
    "details": "Token格式错误",
    "timestamp": "2024-04-07T12:00:00Z"
  }
}
```

### 常见错误码
- `AUTH_REQUIRED`: 需要认证
- `INVALID_TOKEN`: Token无效
- `TOKEN_EXPIRED`: Token过期
- `PERMISSION_DENIED`: 权限不足
- `RESOURCE_NOT_FOUND`: 资源不存在
- `VALIDATION_ERROR`: 参数验证失败
- `RATE_LIMIT_EXCEEDED`: 请求频率超限
- `SERVER_ERROR`: 服务器内部错误

## 速率限制

- 认证API: 10次/分钟
- 用户API: 60次/分钟
- 聊天API: 120次/分钟
- 同步API: 30次/分钟

## 数据备份策略

### 自动备份
- 每日全量备份: 凌晨2点
- 每小时增量备份
- 备份保留: 30天

### 数据导出
- 用户可导出个人数据
- 格式: JSON/CSV
- 包含: 个人信息、聊天记录、偏好设置

## 监控和日志

### 监控指标
- API响应时间
- 错误率
- 活跃用户数
- 消息处理延迟
- 数据库连接池状态

### 日志级别
- ERROR: 系统错误
- WARN: 警告信息
- INFO: 常规操作
- DEBUG: 调试信息

## 部署架构

### 技术栈建议
- **后端框架**: Node.js (Express/NestJS) 或 Python (FastAPI/Django)
- **数据库**: MySQL 8.0 + Redis缓存
- **消息队列**: RabbitMQ/Kafka
- **对象存储**: AWS S3/MinIO
- **实时通信**: Socket.io/WebSocket
- **容器化**: Docker + Kubernetes
- **监控**: Prometheus + Grafana
- **日志**: ELK Stack (Elasticsearch, Logstash, Kibana)

### 高可用架构
- 多区域部署
- 数据库主从复制
- 负载均衡
- 自动扩缩容
- 故障自动转移
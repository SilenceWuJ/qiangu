-- 千古应用数据库设计
-- 版本: 1.0
-- 作者: Qiangu Team

-- 创建数据库
CREATE DATABASE IF NOT EXISTS qiangu_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE qiangu_db;

-- 用户表
CREATE TABLE users (
    id VARCHAR(64) PRIMARY KEY COMMENT '用户唯一ID（Apple ID/微信ID等）',
    auth_provider ENUM('apple', 'wechat', 'phone', 'email') NOT NULL COMMENT '认证提供商',
    email VARCHAR(255) UNIQUE COMMENT '邮箱',
    phone VARCHAR(20) UNIQUE COMMENT '手机号',
    display_name VARCHAR(100) COMMENT '显示名称',
    avatar_url VARCHAR(500) COMMENT '头像URL',
    
    -- Apple登录特有字段
    apple_user_id VARCHAR(255) UNIQUE COMMENT 'Apple用户ID',
    
    -- 微信登录特有字段
    wechat_openid VARCHAR(255) UNIQUE COMMENT '微信OpenID',
    wechat_unionid VARCHAR(255) COMMENT '微信UnionID',
    
    -- 状态字段
    is_active BOOLEAN DEFAULT TRUE COMMENT '是否激活',
    is_verified BOOLEAN DEFAULT FALSE COMMENT '是否已验证',
    last_login_at TIMESTAMP NULL COMMENT '最后登录时间',
    
    -- 元数据
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    
    INDEX idx_email (email),
    INDEX idx_phone (phone),
    INDEX idx_apple_user_id (apple_user_id),
    INDEX idx_wechat_openid (wechat_openid),
    INDEX idx_created_at (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='用户表';

-- 用户资料表
CREATE TABLE user_profiles (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id VARCHAR(64) NOT NULL COMMENT '用户ID',
    
    -- 个人信息
    gender ENUM('male', 'female', 'other', 'prefer_not_to_say') COMMENT '性别',
    birth_date DATE COMMENT '出生日期',
    location VARCHAR(100) COMMENT '位置',
    bio TEXT COMMENT '个人简介',
    
    -- 教育/职业
    education_level VARCHAR(50) COMMENT '教育程度',
    occupation VARCHAR(100) COMMENT '职业',
    company VARCHAR(100) COMMENT '公司',
    
    -- 社交链接
    website_url VARCHAR(500) COMMENT '个人网站',
    linkedin_url VARCHAR(500) COMMENT 'LinkedIn',
    github_url VARCHAR(500) COMMENT 'GitHub',
    
    -- 元数据
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    UNIQUE KEY uk_user_id (user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='用户资料表';

-- 用户偏好设置表
CREATE TABLE user_preferences (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id VARCHAR(64) NOT NULL COMMENT '用户ID',
    
    -- 应用设置
    theme ENUM('light', 'dark', 'auto') DEFAULT 'light' COMMENT '主题',
    language VARCHAR(10) DEFAULT 'zh' COMMENT '语言',
    notification_enabled BOOLEAN DEFAULT TRUE COMMENT '是否启用通知',
    auto_play_voice BOOLEAN DEFAULT FALSE COMMENT '自动播放语音',
    
    -- 聊天设置
    message_sound_enabled BOOLEAN DEFAULT TRUE COMMENT '消息提示音',
    vibration_enabled BOOLEAN DEFAULT TRUE COMMENT '振动反馈',
    typing_indicator_enabled BOOLEAN DEFAULT TRUE COMMENT '显示输入指示器',
    
    -- 隐私设置
    data_sync_enabled BOOLEAN DEFAULT TRUE COMMENT '启用数据同步',
    analytics_enabled BOOLEAN DEFAULT TRUE COMMENT '启用分析',
    
    -- 元数据
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    UNIQUE KEY uk_user_id (user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='用户偏好设置表';

-- Agent表
CREATE TABLE agents (
    id VARCHAR(50) PRIMARY KEY COMMENT 'Agent ID',
    name VARCHAR(100) NOT NULL COMMENT 'Agent名称',
    description TEXT COMMENT '描述',
    avatar_url VARCHAR(500) COMMENT '头像URL',
    greeting_message TEXT COMMENT '欢迎消息',
    system_prompt TEXT COMMENT '系统提示词',
    api_endpoint VARCHAR(500) COMMENT 'API端点',
    
    -- 分类和标签
    category VARCHAR(50) COMMENT '分类',
    tags JSON COMMENT '标签数组',
    
    -- 配置
    temperature DECIMAL(3,2) DEFAULT 0.7 COMMENT '温度参数',
    max_tokens INT DEFAULT 2000 COMMENT '最大token数',
    is_active BOOLEAN DEFAULT TRUE COMMENT '是否激活',
    is_featured BOOLEAN DEFAULT FALSE COMMENT '是否推荐',
    
    -- 统计
    usage_count INT DEFAULT 0 COMMENT '使用次数',
    average_rating DECIMAL(3,2) DEFAULT 0 COMMENT '平均评分',
    
    -- 元数据
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    INDEX idx_category (category),
    INDEX idx_is_featured (is_featured),
    INDEX idx_usage_count (usage_count)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='AI助手表';

-- 聊天会话表
CREATE TABLE chat_sessions (
    id VARCHAR(64) PRIMARY KEY COMMENT '会话ID',
    user_id VARCHAR(64) NOT NULL COMMENT '用户ID',
    agent_id VARCHAR(50) NOT NULL COMMENT 'Agent ID',
    
    -- 会话信息
    title VARCHAR(200) COMMENT '会话标题',
    last_message TEXT COMMENT '最后一条消息',
    message_count INT DEFAULT 0 COMMENT '消息数量',
    
    -- 状态
    is_active BOOLEAN DEFAULT TRUE COMMENT '是否活跃',
    is_pinned BOOLEAN DEFAULT FALSE COMMENT '是否置顶',
    
    -- 时间信息
    started_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '开始时间',
    last_activity_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '最后活动时间',
    ended_at TIMESTAMP NULL COMMENT '结束时间',
    
    -- 元数据
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (agent_id) REFERENCES agents(id) ON DELETE CASCADE,
    INDEX idx_user_id (user_id),
    INDEX idx_agent_id (agent_id),
    INDEX idx_last_activity_at (last_activity_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='聊天会话表';

-- 消息表
CREATE TABLE messages (
    id VARCHAR(64) PRIMARY KEY COMMENT '消息ID',
    session_id VARCHAR(64) NOT NULL COMMENT '会话ID',
    user_id VARCHAR(64) NOT NULL COMMENT '用户ID',
    
    -- 消息内容
    content TEXT NOT NULL COMMENT '消息内容',
    message_type ENUM('text', 'image', 'audio', 'file') DEFAULT 'text' COMMENT '消息类型',
    is_user_message BOOLEAN NOT NULL COMMENT '是否是用户消息',
    
    -- AI相关
    agent_id VARCHAR(50) COMMENT 'Agent ID',
    model_used VARCHAR(100) COMMENT '使用的模型',
    tokens_used INT COMMENT '消耗的token数',
    
    -- 状态
    is_edited BOOLEAN DEFAULT FALSE COMMENT '是否编辑过',
    is_deleted BOOLEAN DEFAULT FALSE COMMENT '是否删除',
    
    -- 时间信息
    sent_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '发送时间',
    delivered_at TIMESTAMP NULL COMMENT '送达时间',
    read_at TIMESTAMP NULL COMMENT '阅读时间',
    
    -- 元数据
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (session_id) REFERENCES chat_sessions(id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (agent_id) REFERENCES agents(id) ON DELETE SET NULL,
    INDEX idx_session_id (session_id),
    INDEX idx_user_id (user_id),
    INDEX idx_sent_at (sent_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='消息表';

-- 用户设备表（用于多设备同步）
CREATE TABLE user_devices (
    id VARCHAR(64) PRIMARY KEY COMMENT '设备ID',
    user_id VARCHAR(64) NOT NULL COMMENT '用户ID',
    
    -- 设备信息
    device_type ENUM('ios', 'android', 'web', 'desktop') NOT NULL COMMENT '设备类型',
    device_model VARCHAR(100) COMMENT '设备型号',
    os_version VARCHAR(50) COMMENT '系统版本',
    app_version VARCHAR(50) COMMENT '应用版本',
    
    -- 推送信息
    push_token VARCHAR(255) COMMENT '推送token',
    push_enabled BOOLEAN DEFAULT TRUE COMMENT '是否启用推送',
    
    -- 同步信息
    last_sync_at TIMESTAMP NULL COMMENT '最后同步时间',
    sync_status ENUM('online', 'offline', 'syncing') DEFAULT 'online' COMMENT '同步状态',
    
    -- 状态
    is_active BOOLEAN DEFAULT TRUE COMMENT '是否活跃',
    
    -- 元数据
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    INDEX idx_user_id (user_id),
    INDEX idx_device_type (device_type),
    UNIQUE KEY uk_push_token (push_token) WHERE push_token IS NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='用户设备表';

-- 数据同步记录表
CREATE TABLE sync_records (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    user_id VARCHAR(64) NOT NULL COMMENT '用户ID',
    device_id VARCHAR(64) NOT NULL COMMENT '设备ID',
    
    -- 同步信息
    sync_type ENUM('full', 'incremental') NOT NULL COMMENT '同步类型',
    sync_direction ENUM('upload', 'download') NOT NULL COMMENT '同步方向',
    
    -- 数据统计
    messages_synced INT DEFAULT 0 COMMENT '同步的消息数',
    sessions_synced INT DEFAULT 0 COMMENT '同步的会话数',
    
    -- 状态
    status ENUM('pending', 'processing', 'completed', 'failed') DEFAULT 'pending' COMMENT '状态',
    error_message TEXT COMMENT '错误信息',
    
    -- 时间信息
    started_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '开始时间',
    completed_at TIMESTAMP NULL COMMENT '完成时间',
    
    -- 性能指标
    duration_ms INT COMMENT '持续时间(毫秒)',
    
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (device_id) REFERENCES user_devices(id) ON DELETE CASCADE,
    INDEX idx_user_id (user_id),
    INDEX idx_status (status),
    INDEX idx_started_at (started_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='数据同步记录表';

-- 用户统计表
CREATE TABLE user_statistics (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id VARCHAR(64) NOT NULL COMMENT '用户ID',
    date DATE NOT NULL COMMENT '统计日期',
    
    -- 使用统计
    login_count INT DEFAULT 0 COMMENT '登录次数',
    session_count INT DEFAULT 0 COMMENT '会话次数',
    total_messages_sent INT DEFAULT 0 COMMENT '发送消息总数',
    total_messages_received INT DEFAULT 0 COMMENT '接收消息总数',
    total_chars_sent INT DEFAULT 0 COMMENT '发送字符总数',
    total_chars_received INT DEFAULT 0 COMMENT '接收字符总数',
    
    -- 时间统计
    total_usage_minutes INT DEFAULT 0 COMMENT '总使用分钟数',
    avg_session_minutes DECIMAL(5,2) DEFAULT 0 COMMENT '平均会话分钟数',
    
    -- Agent使用统计
    most_used_agent_id VARCHAR(50) COMMENT '最常使用的Agent',
    most_used_agent_count INT DEFAULT 0 COMMENT '最常使用Agent的次数',
    
    -- 设备统计
    devices_used INT DEFAULT 0 COMMENT '使用的设备数',
    
    -- 元数据
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (most_used_agent_id) REFERENCES agents(id) ON DELETE SET NULL,
    UNIQUE KEY uk_user_date (user_id, date),
    INDEX idx_date (date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='用户统计表';

-- 创建视图：用户活跃度视图
CREATE VIEW user_activity_view AS
SELECT 
    u.id as user_id,
    u.display_name,
    u.email,
    u.last_login_at,
    COUNT(DISTINCT cs.id) as active_sessions,
    COUNT(m.id) as total_messages,
    MAX(cs.last_activity_at) as last_chat_activity,
    DATEDIFF(NOW(), u.last_login_at) as days_since_last_login
FROM users u
LEFT JOIN chat_sessions cs ON u.id = cs.user_id AND cs.is_active = TRUE
LEFT JOIN messages m ON cs.id = m.session_id
WHERE u.is_active = TRUE
GROUP BY u.id, u.display_name, u.email, u.last_login_at;

-- 创建视图：Agent使用统计视图
CREATE VIEW agent_usage_view AS
SELECT 
    a.id as agent_id,
    a.name as agent_name,
    a.category,
    COUNT(DISTINCT cs.user_id) as unique_users,
    COUNT(cs.id) as total_sessions,
    COUNT(m.id) as total_messages,
    AVG(LENGTH(m.content)) as avg_message_length,
    SUM(m.tokens_used) as total_tokens_used,
    a.average_rating
FROM agents a
LEFT JOIN chat_sessions cs ON a.id = cs.agent_id
LEFT JOIN messages m ON cs.id = m.session_id AND m.is_user_message = FALSE
WHERE a.is_active = TRUE
GROUP BY a.id, a.name, a.category, a.average_rating;

-- 初始化一些示例Agent数据
INSERT INTO agents (id, name, description, greeting_message, category, is_featured) VALUES
('zhangxuefeng', '张雪峰', '考研指导专家，帮你规划学业和职业发展', '你好！我是张雪峰，关于考研、专业选择、职业规划的问题都可以问我。', 'education', TRUE),
('career-advisor', '职业规划师', '专业职业发展建议，帮你找到理想工作', '你好！我是职业规划师，可以帮你分析职业方向、简历优化、面试技巧等。', 'career', TRUE),
('mental-health', '心理健康顾问', '提供心理健康支持和情绪管理建议', '你好！我是心理健康顾问，如果你感到压力、焦虑或需要情绪支持，我在这里倾听。', 'health', FALSE),
('language-tutor', '语言学习导师', '帮助你学习外语，提高语言能力', '你好！我是语言学习导师，可以帮你练习口语、纠正发音、学习语法等。', 'education', FALSE),
('tech-mentor', '技术导师', '编程和技术问题解答', '你好！我是技术导师，关于编程、软件开发、技术架构的问题都可以问我。', 'technology', TRUE);

-- 创建存储过程：清理过期会话
DELIMITER //
CREATE PROCEDURE cleanup_inactive_sessions(IN days_threshold INT)
BEGIN
    UPDATE chat_sessions 
    SET is_active = FALSE, ended_at = NOW()
    WHERE is_active = TRUE 
    AND last_activity_at < DATE_SUB(NOW(), INTERVAL days_threshold DAY);
END //
DELIMITER ;

-- 创建触发器：更新会话最后活动时间
DELIMITER //
CREATE TRIGGER update_session_activity
AFTER INSERT ON messages
FOR EACH ROW
BEGIN
    UPDATE chat_sessions 
    SET last_activity_at = NEW.sent_at,
        message_count = message_count + 1,
        last_message = LEFT(NEW.content, 200)
    WHERE id = NEW.session_id;
END //
DELIMITER ;

-- 创建触发器：更新用户最后登录时间
DELIMITER //
CREATE TRIGGER update_user_last_login
AFTER UPDATE ON users
FOR EACH ROW
BEGIN
    IF NEW.last_login_at IS NOT NULL AND OLD.last_login_at IS NULL THEN
        INSERT INTO user_statistics (user_id, date, login_count)
        VALUES (NEW.id, CURDATE(), 1)
        ON DUPLICATE KEY UPDATE 
            login_count = login_count + 1,
            updated_at = NOW();
    END IF;
END //
DELIMITER ;

-- 创建事件：每日统计汇总
DELIMITER //
CREATE EVENT daily_statistics_summary
ON SCHEDULE EVERY 1 DAY
STARTS CURRENT_TIMESTAMP
DO
BEGIN
    -- 这里可以添加每日统计汇总的逻辑
    -- 例如：生成日报、清理临时数据等
    CALL cleanup_inactive_sessions(30); -- 清理30天未活动的会话
END //
DELIMITER ;

COMMIT;
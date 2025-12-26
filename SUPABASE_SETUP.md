# Supabase 集成设置指南

## 1. 添加 Supabase Swift SDK 依赖

### 在 Xcode 中添加 Swift Package：

1. **打开项目**
   - 在 Xcode 中打开 `VitalLoopNative.xcodeproj`

2. **添加 Package Dependency**
   - 点击菜单栏：`File` → `Add Package Dependencies...`
   - 或者：`File` → `Add Packages...`（取决于 Xcode 版本）

3. **输入 Package URL**
   - 在搜索框中输入：`https://github.com/supabase-community/supabase-swift`
   - 点击 `Add Package`

4. **选择版本**
   - 选择最新版本（或特定版本）
   - 点击 `Add Package`

5. **选择目标**
   - 确保 `VitalLoopNative` 目标被选中
   - 点击 `Add Package`

## 2. 配置 Supabase 凭证

### 方法 1：使用 Info.plist（推荐用于开发）

1. 在 Xcode 项目导航器中找到 `Info.plist`（如果没有，需要创建一个）
2. 添加以下键值对：
   - `SUPABASE_URL`: 你的 Supabase 项目 URL（例如：`https://xxxxx.supabase.co`）
   - `SUPABASE_ANON_KEY`: 你的 Supabase Anon Key

### 方法 2：在代码中直接配置（仅用于开发测试）

在 `SupabaseManager.swift` 中，你可以直接在 `init()` 方法中配置：

```swift
self.client = SupabaseClient(
    supabaseURL: URL(string: "https://your-project.supabase.co")!,
    supabaseKey: "your-anon-key"
)
```

⚠️ **注意**：生产环境应使用环境变量或安全的配置管理方式。

## 3. 在 Supabase 中创建数据库表

你需要在 Supabase Dashboard 中创建 `training_logs` 表。运行以下 SQL：

```sql
CREATE TABLE training_logs (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  exercise_id TEXT NOT NULL,
  exercise_name TEXT NOT NULL,
  sets INTEGER NOT NULL,
  reps INTEGER NOT NULL,
  weight DOUBLE PRECISION,
  duration DOUBLE PRECISION,
  date TIMESTAMP WITH TIME ZONE NOT NULL,
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 创建索引以提高查询性能
CREATE INDEX idx_training_logs_user_id ON training_logs(user_id);
CREATE INDEX idx_training_logs_date ON training_logs(date);

-- 启用 Row Level Security (RLS)
ALTER TABLE training_logs ENABLE ROW LEVEL SECURITY;

-- 创建策略：用户只能访问自己的数据
CREATE POLICY "Users can view own training logs"
  ON training_logs FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can insert own training logs"
  ON training_logs FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update own training logs"
  ON training_logs FOR UPDATE
  USING (auth.uid() = user_id);

CREATE POLICY "Users can delete own training logs"
  ON training_logs FOR DELETE
  USING (auth.uid() = user_id);
```

## 4. 使用说明

### 认证功能

`AuthViewModel` 提供了以下功能：
- `signIn(email:password:)` - 登录
- `signUp(email:password:)` - 注册
- `signOut()` - 登出
- `isAuthenticated` - 检查认证状态
- `currentUser` - 获取当前用户信息

### 同步功能

`SyncManager` 提供了以下功能：
- `syncTrainingLogs(userId:)` - 将本地未同步的训练日志推送到 Supabase
- `pullTrainingLogs(userId:)` - 从 Supabase 拉取最新数据
- `performFullSync(userId:)` - 执行完整的双向同步

应用会在启动时自动检查并执行同步（如果用户已登录）。

## 5. 测试

1. 确保 Supabase 项目已正确配置
2. 运行应用
3. 使用 `AuthViewModel` 进行登录/注册
4. 创建一些训练日志
5. 检查同步是否正常工作

## 故障排除

- **Supabase 未配置错误**：检查 `SupabaseManager` 中的配置
- **同步失败**：检查网络连接和用户认证状态
- **数据库错误**：确保 Supabase 表结构正确，RLS 策略已设置


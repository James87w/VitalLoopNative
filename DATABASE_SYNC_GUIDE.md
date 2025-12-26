# 数据库同步指南

## 概述

代码已重构为从 Supabase 数据库动态加载运动类别和肌肉数据，而不是使用硬编码值。这确保了代码与数据库保持同步。

## 架构变更

### 1. 新增文件

- **`DatabaseModels.swift`**: 定义了数据库 DTO 结构
  - `ExerciseCategoryDTO`: 运动类别数据库模型
  - `MuscleDTO`: 肌肉数据库模型

- **`DatabaseDataLoader.swift`**: 从 Supabase 加载数据的加载器
  - `loadExerciseCategories()`: 加载所有类别
  - `loadMuscles()`: 加载所有肌肉

### 2. 重构的文件

- **`ExerciseCategory.swift`**: 
  - 从枚举改为结构体 + 管理器模式
  - `ExerciseCategoryManager`: 管理类别数据，从数据库加载
  - `ExerciseCategory`: 结构体，包含 id、name、emoji
  - 支持动态加载，有默认值作为后备

- **`TargetMuscle`**: 
  - 从静态字典改为管理器模式
  - `TargetMuscleManager`: 管理肌肉数据，从数据库加载
  - `Muscle`: 结构体，包含 id、name
  - 支持动态加载，有默认值作为后备

## 数据库表结构要求

### `exercise_categories` 表

```sql
CREATE TABLE exercise_categories (
  id INTEGER PRIMARY KEY,
  name TEXT NOT NULL,
  emoji TEXT,
  icon TEXT
);
```

**必需字段**:
- `id`: INTEGER - 类别 ID（必须与代码中的 categoryId 匹配）
- `name`: TEXT - 类别显示名称

**可选字段**:
- `emoji`: TEXT - emoji 图标
- `icon`: TEXT - 图标名称（如果 emoji 为空则使用）

### `muscles` 表

```sql
CREATE TABLE muscles (
  id INTEGER PRIMARY KEY,
  name TEXT NOT NULL
);
```

**必需字段**:
- `id`: INTEGER - 肌肉 ID（必须与代码中的 targetMuscleIds 匹配）
- `name`: TEXT - 肌肉显示名称

## 验证数据库数据

### 使用 Supabase Dashboard

1. 登录 Supabase Dashboard
2. 导航到 Table Editor
3. 检查 `exercise_categories` 表：
   ```sql
   SELECT * FROM exercise_categories ORDER BY id;
   ```
4. 检查 `muscles` 表：
   ```sql
   SELECT * FROM muscles ORDER BY id;
   ```

### 使用 MCP 工具（如果可用）

```swift
// 查询类别
SELECT id, name, emoji, icon FROM exercise_categories ORDER BY id;

// 查询肌肉
SELECT id, name FROM muscles ORDER BY id;
```

## 应用启动流程

应用启动时会自动：

1. **加载运动数据**（从本地 JSON）
2. **加载类别数据**（从 Supabase 数据库）
3. **加载肌肉数据**（从 Supabase 数据库）
4. **设置同步机制**（如果用户已登录）

如果数据库加载失败，应用会使用默认值继续运行。

## 代码使用示例

### 获取类别

```swift
// 获取所有类别
let categories = ExerciseCategoryManager.shared.allCategories

// 根据 ID 获取类别
if let category = ExerciseCategoryManager.shared.category(for: exerciseId) {
    print(category.name)
    print(category.emoji)
}
```

### 获取肌肉

```swift
// 获取所有肌肉
let muscles = TargetMuscleManager.shared.allMuscles

// 根据 ID 获取肌肉名称
let muscleName = TargetMuscleManager.shared.name(for: muscleId)

// 根据 ID 获取肌肉对象
if let muscle = TargetMuscleManager.shared.muscle(for: muscleId) {
    print(muscle.name)
}
```

## 手动更新代码（如果数据库结构不同）

如果数据库表名或字段名不同，需要更新：

1. **`DatabaseModels.swift`**: 更新 `CodingKeys` 以匹配数据库字段
2. **`DatabaseDataLoader.swift`**: 更新表名（如果不同）

例如，如果表名是 `exercise_category` 而不是 `exercise_categories`：

```swift
.from("exercise_category")  // 更新表名
```

## 故障排除

### 问题：类别/肌肉数据未加载

1. 检查 Supabase 配置是否正确
2. 检查网络连接
3. 检查表名和字段名是否正确
4. 查看控制台日志中的错误信息

### 问题：ID 不匹配

确保数据库中的 `id` 值与代码中使用的 `categoryId` 和 `targetMuscleIds` 匹配。

### 问题：默认值显示不正确

如果数据库加载失败，应用会使用硬编码的默认值。检查：
- Supabase 连接配置
- 表是否存在
- RLS（Row Level Security）策略是否允许读取

## 下一步

1. **验证数据库表结构**：确保表存在且字段正确
2. **测试数据加载**：运行应用并检查控制台日志
3. **验证数据同步**：确保显示的类别和肌肉名称与数据库一致
4. **更新数据库数据**：如果需要，在 Supabase Dashboard 中更新类别和肌肉数据


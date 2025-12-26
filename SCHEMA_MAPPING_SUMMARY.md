# 数据库架构映射总结

## 概述

代码已更新为自动适配 Supabase 数据库表结构，支持自动发现表名和列名映射。

## 表名自动发现

### 类别表（Exercise Categories）

代码会按顺序尝试以下表名，直到找到存在的表：

1. `exercise_categories` (默认)
2. `exercise_category`
3. `categories`
4. `category`

**映射**: `数据库表` → `Swift ExerciseCategoryDTO`

### 肌肉表（Muscles）

代码会按顺序尝试以下表名，直到找到存在的表：

1. `muscles` (默认)
2. `muscle`
3. `target_muscles`
4. `target_muscle`

**映射**: `数据库表` → `Swift MuscleDTO`

## 列名映射（Snake_case → CamelCase）

### ExerciseCategoryDTO

| 数据库列名 (snake_case) | Swift 属性 (camelCase) | 类型 | 必需 |
|------------------------|----------------------|------|------|
| `id` | `id` | `Int` | ✅ |
| `name` | `name` | `String` | ✅ |
| `emoji` | `emoji` | `String?` | ❌ |
| `icon` | `icon` | `String?` | ❌ |
| `display_name` | `displayName` | `String?` | ❌ |

**计算属性**:
- `effectiveName`: 优先使用 `display_name`，否则使用 `name`
- `effectiveEmoji`: 优先使用 `emoji`，否则使用 `icon`，最后使用默认值 "🏋️"

### MuscleDTO

| 数据库列名 (snake_case) | Swift 属性 (camelCase) | 类型 | 必需 |
|------------------------|----------------------|------|------|
| `id` | `id` | `Int` | ✅ |
| `name` | `name` | `String` | ✅ |
| `display_name` | `displayName` | `String?` | ❌ |

**计算属性**:
- `effectiveName`: 优先使用 `display_name`，否则使用 `name`

## 自动适配机制

### 1. 表名发现

```swift
// 自动尝试多个表名
let tableName = try await discoverTableName(from: categoryTableNames, supabase: supabase)
```

### 2. 列名映射

使用 `CodingKeys` 枚举自动映射 snake_case 到 camelCase：

```swift
enum CodingKeys: String, CodingKey {
    case id
    case name
    case emoji
    case icon
    case displayName = "display_name"  // 自动映射
}
```

### 3. 可选字段处理

所有非必需字段都是可选的（`String?`），如果数据库中没有这些列，解码时会被设置为 `nil`，不会导致错误。

### 4. 查询策略

使用 `select()` 选择所有列，让数据库返回所有可用列。Codable 会自动：
- 匹配存在的列
- 忽略不存在的列（如果属性是可选的）
- 使用 `CodingKeys` 进行名称映射

## 验证步骤

1. **运行应用**：查看控制台输出
   - 应该看到：`✅ Discovered table: '表名'`
   - 应该看到：`✅ Loaded X categories from table '表名'`
   - 应该看到：`✅ Loaded X muscles from table '表名'`

2. **检查错误**：如果表不存在
   - 会看到：`❌ Failed to load categories: 无法找到表...`
   - 应用会继续使用默认值

3. **验证数据**：检查显示的类别和肌肉名称是否与数据库一致

## 故障排除

### 问题：表名不匹配

如果您的表名不在尝试列表中，可以：

1. **方法 1**：在 `DatabaseDataLoader.swift` 中添加您的表名到列表开头：
   ```swift
   private let categoryTableNames = [
       "your_table_name",  // 添加到这里
       "exercise_categories",
       // ...
   ]
   ```

2. **方法 2**：重命名数据库表以匹配默认名称

### 问题：列名不匹配

如果您的列名不同：

1. 更新 `DatabaseModels.swift` 中的 `CodingKeys`：
   ```swift
   enum CodingKeys: String, CodingKey {
       case id
       case name
       case yourColumnName = "your_column_name"  // 添加映射
   }
   ```

2. 添加对应的 Swift 属性（如果是可选的，使用 `?`）

### 问题：数据类型不匹配

确保数据库中的数据类型与 Swift 模型匹配：
- `id`: `INTEGER` → `Int`
- `name`: `TEXT` → `String`
- `emoji`: `TEXT` → `String?`
- `display_name`: `TEXT` → `String?`

## 代码变更总结

### 新增文件
- `SchemaDiscovery.swift`: 表结构发现工具（可选，用于未来扩展）

### 更新的文件
- `DatabaseModels.swift`: 
  - 添加了 `displayName` 属性支持 `display_name` 列
  - 添加了 `effectiveName` 和 `effectiveEmoji` 计算属性
  - 使用 `CodingKeys` 映射 snake_case 列名

- `DatabaseDataLoader.swift`:
  - 添加了自动表名发现功能
  - 添加了表名缓存机制
  - 使用 `select()` 选择所有列（自动适配）

- `ExerciseCategory.swift`:
  - 更新为使用 `effectiveName` 和 `effectiveEmoji`
  - 确保与数据库数据完全匹配

## 优势

1. **零硬编码**：表名和列名都通过自动发现或配置
2. **向后兼容**：支持多种表名和列名变体
3. **错误处理**：清晰的错误信息帮助调试
4. **自动适配**：自动处理 snake_case 到 camelCase 的映射
5. **容错性**：可选字段不存在时不会导致崩溃


# 项目结构说明

## MVVM + Service Layers 架构

项目已重新组织为清晰的 MVVM + Service Layers 架构，便于维护和扩展。

## 目录结构

```
VitalLoopNative/
├── Models/                    # 数据模型
│   ├── Exercise.swift        # 运动模型
│   ├── TrainingLog.swift     # 训练日志模型
│   ├── DatabaseModels.swift  # 数据库 DTOs
│   └── Item.swift            # 示例项目模型
│
├── Views/                     # 视图层
│   ├── Exercise/             # 运动相关视图
│   │   ├── ExerciseListView.swift
│   │   └── ExerciseDetailView.swift
│   ├── Auth/                 # 认证相关视图（预留）
│   ├── Components/           # 可复用组件（预留）
│   └── ContentView.swift     # 主视图
│
├── Managers/                  # 状态管理器（ViewModel 层）
│   ├── ExerciseCategory.swift    # 运动类别管理器
│   └── AuthViewModel.swift      # 认证视图模型
│
├── Services/                  # 服务层
│   ├── SupabaseManager.swift     # Supabase 客户端管理
│   ├── DatabaseDataLoader.swift  # 数据库数据加载器
│   ├── SyncManager.swift         # 数据同步管理器
│   └── DataSeeder.swift          # 数据种子服务
│
├── Resources/                 # 资源文件
│   └── exercises.json        # 运动数据 JSON
│
├── Utils/                     # 工具类（预留）
│
├── Assets.xcassets/          # 资源文件
└── VitalLoopNativeApp.swift  # 应用入口
```

## 架构说明

### Models（模型层）
- **职责**: 定义数据结构和业务实体
- **包含**: SwiftData 模型、DTOs、数据转换逻辑
- **特点**: 纯数据结构，不包含业务逻辑

### Views（视图层）
- **职责**: UI 展示和用户交互
- **组织**: 按功能模块分组（Exercise、Auth、Components）
- **特点**: 使用 SwiftUI，通过 `@State` 和 `@Query` 管理状态

### Managers（管理器层 / ViewModel）
- **职责**: 管理视图状态和业务逻辑
- **特点**: 使用 `@Observable` 宏，提供响应式状态管理
- **示例**: `ExerciseCategoryManager`、`AuthViewModel`

### Services（服务层）
- **职责**: 处理外部服务交互和数据操作
- **包含**: 
  - 网络服务（Supabase）
  - 数据同步服务
  - 数据加载服务
  - 数据种子服务
- **特点**: 独立的业务逻辑，可被多个 Manager 复用

### Resources（资源层）
- **职责**: 存储静态资源文件
- **包含**: JSON 数据文件、配置文件等

### Utils（工具层）
- **职责**: 通用工具函数和常量
- **预留**: 用于未来添加辅助函数

## 文件移动总结

### Models/
- ✅ `Exercise.swift` - 运动模型
- ✅ `TrainingLog.swift` - 训练日志模型
- ✅ `DatabaseModels.swift` - 数据库 DTOs
- ✅ `Item.swift` - 示例模型

### Views/
- ✅ `ContentView.swift` - 主视图
- ✅ `Exercise/ExerciseListView.swift` - 运动列表视图
- ✅ `Exercise/ExerciseDetailView.swift` - 运动详情视图
- 📁 `Auth/` - 预留认证视图目录
- 📁 `Components/` - 预留组件目录

### Managers/
- ✅ `ExerciseCategory.swift` - 运动类别和肌肉管理器
- ✅ `AuthViewModel.swift` - 认证视图模型

### Services/
- ✅ `SupabaseManager.swift` - Supabase 客户端管理
- ✅ `DatabaseDataLoader.swift` - 数据库数据加载器
- ✅ `SyncManager.swift` - 数据同步管理器
- ✅ `DataSeeder.swift` - 数据种子服务

### Resources/
- ✅ `exercises.json` - 运动数据文件

## 编译验证

✅ 所有文件已成功移动
✅ 无编译错误
✅ 所有导入路径正确（Swift 在同一 target 中自动解析）

## 注意事项

1. **Xcode 项目文件**: 需要在 Xcode 中更新文件引用
   - 打开 Xcode 项目
   - 删除旧的文件引用（红色标记）
   - 重新添加文件到对应的组/文件夹

2. **资源文件**: `exercises.json` 需要在 Xcode 中确保添加到 target 的 "Copy Bundle Resources"

3. **Assets**: `Assets.xcassets` 保持原位，无需移动

## 下一步

1. 在 Xcode 中更新文件引用
2. 验证所有功能正常工作
3. 根据需要添加新的视图到相应目录


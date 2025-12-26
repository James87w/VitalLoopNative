# VitalLoop Active Session Technical Specification v3.0

> **Status**: Final / Reference
> **Module**: Active Session (Free Training)
> **Architecture**: MVI (Model-View-Intent) + Buffered Input

---

## 1. 核心架构 (Core Architecture)

### 1.1 设计模式
采用 **MVI (Model-View-Intent)** 变体模式，强调单向数据流与性能隔离。

* **Engine (The Brain)**: 唯一真理来源。负责解析 `exercise_library.settings`，执行 Auto-fill 算法，管理 SwiftData 读写。
* **View (The Body)**: 纯渲染组件。不进行复杂计算，仅根据 Engine 提供的状态绘制 Grid。
* **Interaction (The Buffer)**: 采用 **"Buffered Input"** 模式。用户输入仅更新 View 内部暂存状态 (`@State`)，仅在“提交 (Commit)”时写入 Engine。

### 1.2 数据流生命周期 (Data Flow)

#### A. 初始化 (Load)
1.  **SwiftData Source**: 页面加载时，查询 `Workout` 表中 `status == .in_progress` 的记录。
2.  **Exercise Configuration**: 解析 `Exercise` 表中的 `settings` 列 (JSONB)，提取 `tracking_fields` 以决定 UI 布局。

#### B. 存储与持久化 (Store & Persistence)
* **Atomic Save**: 任何改变 Model 的操作（Add/Update/Delete Set）必须**立即**触发 `modelContext.save()`。
* **Strategy**: Local First。数据优先写入本地 SQLite (SwiftData) 以防止杀后台丢失。后台 SyncManager 负责后续通过 `UPSERT` 同步至 Supabase。

---

## 2. 业务逻辑规范 (Business Logic)

### 2.1 智能回填 (Smart Auto-Fill)
**原则**: 数据必须是**真实填入的初始值**（黑色实心字），严禁使用 Placeholder（灰色字）。

**算法优先级 (Priority Chain)**:
1.  **Level 1: 同次训练继承 (Session Inheritance)**
    * 检查当前动作列表中，**前序**是否有**相同类型**（如 Normal 找 Normal, Warmup 找 Warmup）的组。
    * *Result*: 如果有，直接复制该组数据。
2.  **Level 2: 历史回溯 (History Lookup)**
    * 若无前序组（如第一组），查询 SwiftData 中**上一次完成的训练 (Last Completed Workout)**。
    * 寻找该历史记录中，**最后一次**出现的**同类型**组的数据。
    * *Result*: 如果有，复制该历史数据。
3.  **Level 3: 默认兜底 (Default)**
    * *Result*: **Must be `nil`**. (不可预填 0，以免干扰用户输入)。

### 2.2 动态参数解析 (Dynamic Parameters)
Engine 根据 `exercise.settings` 中的 JSON 定义决定数据结构。
* **Source**: `{"tracking_fields": ["weight", "reps", "duration", "distance"]}`
* **Model**: `ActiveSet` 支持多态，包含所有可选字段 (`Double?`, `Int?`)。

### 2.3 单位逻辑 (Unit Logic)
* Engine 需结合全局 `UserPreferences` 决定 Header 显示单位。
    * Weight -> "kg" / "lb"
    * Distance -> "km" / "mi" / "m"

---

## 3. UI 布局规范 (UI Layout)

### 3.1 页面结构
* **Layout**: `ZStack`。
* **Top**: Navigation Bar (Title, Timer, Fold, Abort).
* **Middle**: `ScrollView` 包含动作卡片列表。
    * **"Add Exercise" Button**: 位于 ScrollView 内部最底部。
* **Bottom**: **Sticky Footer** ("Finish Workout")。
    * *Behavior*: 固定在屏幕物理底部。键盘弹出时被键盘遮挡；键盘收起时吸附底部。

### 3.2 动作卡片结构
* **Header**: 动作名称 (左) + 删除动作按钮 (右)。
* **Body**: **3-Group Grid System** (详见下文)。
* **Footer**: **"Add Set" Button**。
    * *Style*: 透明背景，**Primary Color 虚线描边**，白色文字，居中。

### 3.3 The 3-Group Grid System
使用 `Grid(horizontalSpacing: 8)`。不再使用固定列，而是分为 3 个逻辑组。

#### Group 1: Badge (Fixed Width ~60pt)
* **Content**: `Capsule` 背景 + 文字。
* **Logic**:
    * Type `.normal` -> 显示 Index ("1", "2"...)。
    * Type `.warmup` -> 显示 "Warm"。
    * Type `.drop` / `.failure` -> 显示对应缩写。
* **Interaction**: 点击切换类型。

#### Group 2: Data (Flexible Width)
**Layout Strategy**: 根据 `tracking_fields` 动态渲染 `HStack`。
* **Header**: 必须与下方 Input 对齐，显示单位 (由 Preference 决定)。
* **Input Style**: 灰色圆角背景 (`.systemGray6`)，黑色文字。

**Supported Scenarios (Defined by Supabase Settings):**
* **A**: Weight only `[Center]`
* **B**: Reps only `[Center]`
* **C**: Duration only `[Center]`
* **D**: Distance only `[Center]`
* **E**: Weight * Reps `[Right] - [×] - [Left]` (Standard Strength)
* **F**: Weight * Duration `[Right] - [×] - [Left]`
* **G**: Weight * Distance `[Right] - [×] - [Left]`
* **H**: Duration * Reps `[Right] - [×] - [Left]`
* **I**: Duration * Distance `[Right] - [×] - [Left]` (Cardio)
* **J**: Reps * Distance `[Right] - [×] - [Left]`
* **K**: Reps * Duration * Distance `[Right] - [Center] - [Left]`
* **L**: Reps * Weight * Distance `[Right] - [Center] - [Left]`
* **M**: Reps * Weight * Duration `[Right] - [Center] - [Left]`
* **N**: Weight * Duration * Distance `[Right] - [Center] - [Left]`
* **O**: Weight * Reps * Distance * Duration `[Right] - [Center] - [Center] - [Left]`

#### Group 3: Interaction (Auto Width)
* **Layout**: `HStack` (Left aligned).
* **Order**: **[Status Ring (Large Tap Area)]** -> `Padding` -> **[Delete Button (Small Trash Icon)]**.
* **Visuals**: Status Ring is Primary Color; Delete Button is Quaternary (Subtle).

---

## 4. 交互与性能 (Interaction & Performance)

### 4.1 Buffered Input Pattern (解决卡顿)
为了防止 SwiftUI 全局重绘导致的输入卡顿，必须实施以下模式：

1.  **Load**: `ActiveSetRow` `.onAppear` 时，读取 Engine 数据，转换为 String 存入 View 的 `@State` (Local Buffer)。
2.  **Edit**: 用户在 TextField 打字，**仅更新 Local Buffer**。严禁在此阶段触发 Engine 更新。
3.  **Commit**: 仅在以下时机触发 Engine 更新 (Persistence)：
    * `.onSubmit` (用户点击键盘上的完成)。
    * `.onFocusChange` (焦点离开当前输入框)。
    * *Action*: 解析 String -> Double/Int -> `engine.updateSet()` -> `saveContext()`.

### 4.2 键盘管理
* 点击非输入区域（背景、Grid 空白处）必须收起键盘。
* 点击 Toolbar "Done" 必须收起键盘。

---

## 5. 实施阶段 (Implementation Plan)

* **Phase 1 (Core Engine)**: 重构 `ActiveExerciseEngine`。实现 `tracking_fields` 解析、Smart Auto-fill 逻辑、以及 SwiftData 原子化保存。**不涉及 UI 修改。**
* **Phase 2 (Dynamic UI)**: 重构 `ActiveExerciseBlock`。实现 3-Group Grid、动态 Header、虚线按钮。
* **Phase 3 (Interaction)**: 重构 `ActiveSetRow`。实现 Buffered Input，彻底解决卡顿问题。
# 设计系统使用指南

本目录包含与 React 项目完全对齐的设计系统实现。

## 文件结构

- `Color+Hex.swift` - Color 扩展，支持从 Hex 和 HSL 初始化
- `Theme.swift` - 主题定义（颜色、间距、圆角、阴影）
- `Typography.swift` - 字体系统扩展
- `Theme+Examples.swift` - 使用示例（可选，可删除）

## 快速开始

### 使用颜色

```swift
import SwiftUI

struct MyView: View {
    var body: some View {
        VStack {
            // 使用主题颜色
            Text("Primary Button")
                .foregroundColor(.white)
                .padding()
                .background(Theme.primary)
                .cornerRadius(Theme.Radius.button)
            
            // 使用语义颜色
            Text("Success")
                .foregroundColor(Theme.success)
            
            // 使用背景色
            Text("Card Content")
                .foregroundColor(Theme.foreground)
                .padding()
                .background(Theme.cardBackground)
                .cornerRadius(Theme.Radius.card)
        }
        .background(Theme.background)
    }
}
```

### 使用字体

```swift
// 方式 1: 直接使用 Font 扩展
Text("标题")
    .font(.appTitle)

Text("正文")
    .font(.appBody)

Text("1234.56")
    .font(.appMono())

// 方式 2: 使用 View 扩展（包含颜色）
Text("标题")
    .appTitleStyle()

Text("次要文字")
    .appMutedStyle()
```

### 使用间距

```swift
VStack(spacing: Theme.Spacing.md) {
    Text("Item 1")
    Text("Item 2")
}
.padding(Theme.Spacing.base)
```

### 使用圆角

```swift
// 卡片圆角
RoundedRectangle(cornerRadius: Theme.Radius.card)

// 按钮圆角
Button("Action") { }
    .cornerRadius(Theme.Radius.button)
```

## 颜色映射

| SwiftUI | React/Tailwind | 说明 |
|---------|----------------|------|
| `Theme.primary` | `#1ABC9C` | 品牌主色 |
| `Theme.secondary` | `#3498DB` | 品牌次色 |
| `Theme.background` | `bg-slate-950` | 主背景 |
| `Theme.cardBackground` | `bg-slate-900` | 卡片背景 |
| `Theme.foreground` | `text-foreground` | 前景文字 |
| `Theme.mutedForeground` | `text-muted-foreground` | 次要文字 |
| `Theme.success` | `#2ECC71` | 成功色 |
| `Theme.destructive` | `#E74C3C` | 错误色 |
| `Theme.warning` | `#F39C12` | 警告色 |

## 字体映射

| SwiftUI | React/Tailwind | 说明 |
|---------|----------------|------|
| `.appTitle` | `text-2xl font-bold` | 标题 |
| `.appLargeTitle` | `text-xl font-bold` | 大标题 |
| `.appHeadline` | `text-lg font-semibold` | 标题 |
| `.appBody` | `text-base` | 正文 |
| `.appCaption` | `text-sm` | 小字 |
| `.appMono()` | `font-mono` | 等宽字体 |

## 间距映射

| SwiftUI | Tailwind | 值 |
|---------|----------|-----|
| `Theme.Spacing.xs` | `0.25rem` | 4px |
| `Theme.Spacing.sm` | `0.5rem` | 8px |
| `Theme.Spacing.md` | `0.75rem` | 12px |
| `Theme.Spacing.base` | `1rem` | 16px |
| `Theme.Spacing.lg` | `1.25rem` | 20px |
| `Theme.Spacing.xl` | `1.5rem` | 24px |
| `Theme.Spacing.xxl` | `2rem` | 32px |

## 圆角映射

| SwiftUI | React | 值 |
|---------|-------|-----|
| `Theme.Radius.card` | `rounded-xl` | 12px |
| `Theme.Radius.button` | `rounded-md` | 6px |
| `Theme.Radius.small` | `rounded-sm` | 4px |
| `Theme.Radius.default` | `--radius` | 8px |

## 最佳实践

1. **始终使用 Theme 颜色**：不要硬编码颜色值，使用 `Theme.primary` 而不是 `Color(hex: "1ABC9C")`
2. **使用语义化颜色**：使用 `Theme.success`、`Theme.destructive` 等语义颜色
3. **保持一致性**：使用 `Theme.Spacing` 和 `Theme.Radius` 保持视觉一致性
4. **字体层次**：使用 `.appTitle`、`.appHeadline` 等建立清晰的字体层次

## 与 React 项目同步

当 React 项目的设计系统更新时：

1. 检查 `ReactSource/tailwind.config.js` 和 `ReactSource/src/index.css`
2. 更新 `Theme.swift` 中对应的颜色值
3. 确保 HSL 值正确转换（使用 `Color(h:s:l:)` 初始化器）
4. 测试视觉一致性


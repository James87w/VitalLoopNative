Role: Senior iOS Engineer & SwiftUI Expert
Context:
We are performing the FINAL REFACTOR of the Active Session module.
Previous builds failed due to `FocusState` type mismatches ("Type 'Hashable' has no member 'weight'") and logic bugs.
**Files have been cleared.** We need to regenerate them from scratch with strict adherence to the fixes below.

**Task: Implement the Active Session Module (4 Files)**

---

### 1. `ActiveSetRow.swift` (The Interaction Layer)
**Critical Fixes**:
* **Global Enum**: Define `enum WorkoutFocusField: Hashable { case weight(UUID), reps(UUID), distance(UUID), time(UUID) }` **outside** the struct (Top Level).
* **Focus Binding**: Must use `@FocusState.Binding var focusedField: WorkoutFocusField?` (NOT `@Binding`).
* **Buffered Input**: Use local `@State` (strings) for inputs. Only commit to Engine on blur/submit.
* **Data Protection**: In `syncFromModel()`, **DO NOT** overwrite local buffers if the specific field is currently focused.

**Structure**:
```swift
import SwiftUI

// 1. Global Enum
enum WorkoutFocusField: Hashable {
    case weight(UUID), reps(UUID), distance(UUID), time(UUID)
    var setId: UUID { ... }
}

struct ActiveSetRow: View {
    @Binding var set: ActiveSet
    // ... params ...
    // 2. Correct Focus Binding Type
    @FocusState.Binding var focusedField: WorkoutFocusField?
    
    // 3. Local Buffers
    @State private var weightBuffer: String = ""
    // ...

    var body: some View {
        Group {
            // Badge Cell (60pt)
            // Data Cell (Flexible) -> Inputs use .focused($focusedField, equals: .weight(set.id))
            // Interaction Cell (Fixed) -> Status Ring + Delete
        }
        .onAppear { syncFromModel() }
        .onChange(of: set) { _, _ in syncFromModel() }
        .onChange(of: focusedField) { ... } // Commit on blur
    }
}
```

### 2. `ActiveExerciseBlock.swift` (The Container)
**Critical Fixes:**
* **Focus State**: Define `@FocusState private var focusedField: WorkoutFocusField?` here.
* **Binding Passing**: Pass it to Row as `focusedField: $focusedField`.
* **Layout**: Use `Grid(horizontalSpacing: 8)` with 3 columns (Badge, Data, Interaction).
* **Header Alignment**: Headers must strictly match the Row's layout.

### 3. `ActiveExerciseEngine.swift` (The Logic)
**Critical Fixes:**
* **Auto-Fill Algorithm**: In `resolveInitialValues`:
    1.  Find `previousSets` in current session.
    2.  Filter by `type` (e.g. Warmup).
    3.  Take the **LAST** match. (Fixes "Copying wrong set" bug).
    4.  If none in session, query `fetchHistoryValues`.
* **Persistence**: Call `saveContext()` (SwiftData) immediately after any add/update/delete.

### 4. `WorkoutSessionManager.swift` (The Manager)
**Critical Fixes:**
* **Session Restore**: Add `func restoreActiveSession()`.
    * On init/appear, check `Workout` table for `status == "in_progress"`.
    * If found, reconstruct `ActiveExerciseEngine`s from the saved `WorkoutItem`s.
    * This fixes the "Kill Switch" data loss.

---

**Implementation Constraints:**
* **No Compiler Timeouts**: Keep `Binding` logic in `ActiveExerciseBlock` simple.
* **Nil Handling**: Display empty string `""` for nil values, never "0.0".
* **Performance**: Input typing must update ONLY local state (zero lag).

**Action**: Provide the full, compilable code for these 4 files.
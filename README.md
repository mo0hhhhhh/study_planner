# Study Planner
* **Group:** 31
* **Seat Numbers:**
  * 26812/2024
  * 27592/2024
  * 27098/2024
## Phase 1 Screenshot
![Phase 1 Screenshot](screenshots/phase1.png)
## Phase 2
- Dynamic goals state (`_goals`) with toggle completion (`Checkbox` + `onTap`) and strikethrough (`lineThrough`, `decorationColor`, `decorationThickness`).
- Add sample goal (`+`) and delete goal (`IconButton`).
- Unified Phase 1 UI and Phase 2 logic in `lib/main.dart` with `STATIC`, `LOGIC`, and `CONNECTION` comments.
### Phase 2 Screenshots
![Phase 2 Before](screenshots/phase_2_before.png)
![Phase 2 After](screenshots/phase_2_after.png)
## Phase 3 — Statistics & Cards
- Added a top three-card summary row (`_StatCard`) inside `Row` + `Expanded` for **Total hours**, **Completed goals**, and **Remaining goals**.
- Computed statistics using `fold()` and `where()` getters, updating dynamically on add, toggle, and delete.
- Added an empty-state view when `_goals` is empty.
### Screenshots
![Phase 3 Before](screenshots/phase_3_before.png)
![Phase 3 Added](screenshots/phase_3_added.png)
![Phase 3 Empty](screenshots/phase_3_empty.png)
## Phase 5 — Database Persistence
- Implemented local persistence with `sqflite` (`goals.db`, `goals` table: `id`, `subject`, `hours`, `done`) and `DatabaseHelper` (`initDatabase`, `insertGoal`, `getGoals`, `updateGoal`, `deleteGoal`).
- Refactored `lib/main.dart` for async loading, database-backed CRUD operations, and state retention across restarts.
### Screenshots
![Phase 5 Goals Done](screenshots/phase_5_goals_done.png)
![Phase 5 App Closed](screenshots/phase_5_app_closed.png)
![Phase 5 After Restart](screenshots/phase_5_after_restart.png)
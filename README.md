# Canvas Studio

A professional-grade, reactive canvas editor built with Flutter and Clean Architecture. This application allows users to place, move, and configure various widgets on a canvas, with full support for undo/redo and persistent storage.

## Design Overview
This project follows **Clean Architecture** principles to ensure a clear separation of concerns, testability, and maintainability. By decoupling the UI, business logic (BLoC), and data sources, the codebase remains modular and scalable.

---

## 1. Widget Registration & Schema Definitions
Widgets are managed via a centralized `WidgetRegistry`.
* **Registration:** Each widget type is defined as an enum or constant type, and the `WidgetRegistry` maps these types to their default configurations.
* **Schema Definition:** Default properties (e.g., `text` for a TextWidget, `color` for a Container) are stored in a schema defined within the `WidgetRegistry`.
* **Dynamic Instantiation:** When adding a widget, the UI sends a type identifier to the BLoC, which fetches the corresponding default properties from the registry to initialize the `WidgetInstance`.

## 2. BLoC & Editor State Management
The `EditorBloc` acts as the single source of truth for the application state.
* **Event-Driven:** Every user interaction (Add, Move, Delete, Update, Clear) is dispatched as an `EditorEvent`.
* **History Management:** The state maintains a `history` list and a `historyIndex` pointer. 
    * Every modification creates a new entry in the history, effectively enabling an undo/redo stack.
    * We use a `_pushToHistory` helper to ensure that "future" states are truncated when a user performs a new action after an undo, maintaining a consistent timeline.
* **Immutability:** The state uses `copyWith` to generate new instances, ensuring Flutter's reactive UI updates are triggered correctly.

## 3. Layout JSON Persistence
Persistence is handled through a dedicated Data Layer.
* **Serialization:** The layout (a list of `WidgetInstance` objects) is serialized to JSON.
* **Storage:** We use `SharedPreferences` as the local storage mechanism.
* **Persistence Flow:** The BLoC triggers a `SaveCanvasEvent` on every state change. This event calls the `SaveLayoutUseCase`, which abstracts the storage implementation details from the business logic.

## 4. Clean Architecture & Dependency Injection
The project is organized into three distinct layers:
* **Domain Layer:** Contains core `entities` (`WidgetInstance`) and `usecases` (`SaveLayoutUseCase`, `LoadLayoutUseCase`). This layer has no dependencies on the UI or Data layers.
* **Data Layer:** Implements the `repositories` defined in the Domain layer, handling JSON conversion and storage logic.
* **Presentation Layer:** Contains the Flutter UI and `EditorBloc`. 
* **Injection:** Dependency injection is used to provide the `SaveLayoutUseCase` and `LoadLayoutUseCase` instances to the BLoC constructor, enabling easy mocking during tests.

---

## 5. Running the Project

### Prerequisites
* Flutter SDK installed.
* An editor like VS Code or Android Studio.

### Setup
1. Clone the repository:
   ```bash
   git clone https://github.com/varuniyer1299/canvas_studio.git
   cd canvas_studio
   ```
2. Install dependencies
```bash
   flutter pub get
```
3. Run the application
```bash
   flutter run
```
## 6. Testing
To run the comprehensive test suite (Unit and BLoC tests):
```bash
   flutter test
```

## Design Decisions & Tradeoffs
## 1. State Management & History
* **Decision:** Implemented a Command-History pattern for Undo/Redo.
* **Tradeoff:** Storing full snapshots ensures total state consistency but increases memory usage. I chose to prioritize data integrity over minimal memory footprint.
* **Linearity:** The history is truncated upon new actions while in an undone state to maintain a predictable, linear timeline.
## 2. Drag-and-Drop Architecture
* **Decision:** Centralized DragTarget receiver for both new palette items and existing canvas widgets.Tradeoff: I currently use defensive checks (isExisting) to prevent duplicates. 
* **Evolution:** I have identified a path toward intent-based routing, where the system distinguishes between "Type" payloads (for Add events) and "ID" payloads (for Move events) to eliminate ambiguity.
## 3. Performance Optimization
* **Decision:** Moved business logic (such as searching for selected widgets) out of the UI build() methods.
* **Tradeoff:** Added small amounts of logic to EditorState (computed getters).Result: Significantly improved frame consistency by avoiding O(n) search operations during UI rebuilds.


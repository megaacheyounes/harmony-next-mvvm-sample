# 📖 Building Dynamic UIs with MVVM Architecture in HarmonyOS Next

This a tutorial on implementing the **Model-View-ViewModel (MVVM)** architecture pattern in HarmonyOS Next, This guide will help you build maintainable, scalable applications with dynamic UIs that can easily integrate with real APIs.

## Why Avoid Hardcoded UIs?

Many developers start by hardcoding values directly in their UI components:

```typescript
// ❌ Bad: Hardcoded values
Text("Pizza Margherita");
Text("$25");
Text("Delivered");
```

**Problems with this approach:**

- Difficult to maintain and update
- No separation of concerns
- Hard to test
- Slow API integration
- Requires major refactoring when adding real data

**✅ solution:** Dynamic UI with MVVM pattern that renders data from a repository.

## 📱 App Screenshots

| Loading State                                           | Normal State                                           | Error State                                           |
| ------------------------------------------------------- | ------------------------------------------------------ | ----------------------------------------------------- |
| <img src=".screenshots/loading_state.PNG" width="250"/> | <img src=".screenshots/normal_state.PNG" width="250"/> | <img src=".screenshots/error_state.PNG" width="250"/> |

## MVVM data flow Overview

Here's how data flows through this MVVM based app, taking the `MainScreen` as an example

```mermaid
sequenceDiagram
    participant V as  View
    participant VM as  ViewModel
    participant US as UI State
    participant R as  Repository
    participant API as  Data Source

    V->>VM: 1. aboutToAppear()
    VM->>VM: 2. loadOrders()
    VM->>US: 3. loading = true
    US-->>V: 4. UI shows loading
    VM->>R: 5. getFoodOrders()
    R->>API: 6. fetch data
    API-->>R: 7. return data
    R-->>VM: 8. return orders
    VM->>US: 9. orders = data
    VM->>US: 10. loading = false
    US-->>V: 11. UI updates with data

    Note over V,API: All state changes automatically trigger UI updates!
```

## Step-by-Step Implementation

### Step 1: Define Your Data Model

First, create a data model that represents your business entity:

```typescript
// entry/src/main/ets/models/FoodOrder.ets
export default interface FoodOrder {
  id: number;
  title: string;
  price: number;
  status: string;
}
```

### Step 2: Create a Repository for Data Management

The Repository pattern abstracts your data source, making it easy to switch between fake data and real APIs:

```typescript
// entry/src/main/ets/data/FakeRepository.ets
import FoodOrder from "../models/FoodOrder";
import { delay } from "../utils/Utils";

export class FakeRepository {
  private mockData: Array<FoodOrder> = [
    {
      id: 1,
      title: "Pizza Margherita",
      price: 25,
      status: "Delivered",
    },
    {
      id: 2,
      title: "Sushi Box",
      price: 40,
      status: "On the way",
    },
    {
      id: 3,
      title: "Burger Combo",
      price: 18,
      status: "Preparing",
    },
  ];

  async getFoodOrders(): Promise<Array<FoodOrder>> {
    // Simulate API call with delay
    await delay(1000);
    return this.mockData;
  }
}
```

**💡 Benefits:**

- Easy to replace with real API calls later
- Simplifies testing
- Provides consistent interface

### Step 3: Create UI State Management

Define an observable state class that the UI can react to:

```typescript
// entry/src/main/ets/presentation/main/MainUIState.ets
import FoodOrder from "../../models/FoodOrder";

@ObservedV2
export default class MainUIState {
  @Trace
  public loading: boolean = true;

  @Trace
  public error?: string;

  @Trace
  public orders: Array<FoodOrder> = new Array();
}
```

### Step 4: Implement the ViewModel

The ViewModel contains your business logic and manages the UI state:

```typescript
// entry/src/main/ets/presentation/main/MainViewModel.ets
import { FakeRepository } from "../../data/FakeRepository";
import MainUIState from "./MainUIState";

export default class MainViewModel {
  private repo: FakeRepository;

  // Reactive state (UI will re-render when this changes)
  public uiState: MainUIState = new MainUIState();
  constructor(repo: FakeRepository = new FakeRepository()) {
    this.repo = repo
  }

  async loadOrders() {
    try {
      this.uiState.loading = true;
      this.uiState.error = undefined;

      // Simulate potential errors
      // throw new Error("No Internet connection!")

      const orders = await this.repo.getFoodOrders();
      this.uiState.orders = orders;
    } catch (e) {
      this.uiState.error = (e as Error).message;
    } finally {
      this.uiState.loading = false;
    }
  }
}
```

**ViewModel responsibilities:**

- Fetches data from repository
- Handles business logic
- Manages UI state transitions
- Error handling

### Step 5: Create Reusable UI Components

Build modular components that accept data as params:

```typescript
// entry/src/main/ets/presentation/main/components/OrderItem.ets
import FoodOrder from "../../../models/FoodOrder";

@ComponentV2
export struct OrderItem {
  @Param order: FoodOrder = {
    id: 0,
    title: "",
    price: 0,
    status: ""
  };

  build() {
    Column({ space: 10 }) {
      Text(this.order.title)
        .width("100%")
        .fontSize(16)
        .textAlign(TextAlign.Start)
        .fontWeight(FontWeight.Bold)

      Row() {
        Text(`$${this.order.price}`)
          .fontSize(14)
          .fontColor(Color.Gray)

        Text(this.order.status)
          .fontSize(14)
          .fontColor(this.order.status === "Delivered" ? Color.Green : Color.Orange)
          .alignSelf(ItemAlign.End)
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween)
    }
    .width('100%')
    .constraintSize({ minHeight: 50 })
    .padding(12)
    .backgroundColor('#1E1E1E')
    .borderRadius(12)
    .margin({ bottom: 8 })
  }
}
```

**Component benefits:**

- Reusable across different screens
- Accepts dynamic data via `@Param`
- Encapsulates styling and behavior
- Easy to test and maintain

### Step 6: Wire Everything Together in the View

Finally, create your main view layer and wire it from the route page:

```typescript
// entry/src/main/ets/presentation/main/MainScreen.ets
import MainViewModel from './MainViewModel';
import { OrderItem } from './components/OrderItem';
import FoodOrder from '../../models/FoodOrder';
import MainUIState from './MainUIState';

@ComponentV2
export struct MainScreen {
  viewModel: MainViewModel = new MainViewModel();
  @Local uiState: MainUIState = this.viewModel.uiState

  async aboutToAppear() {
    await this.viewModel.loadOrders();
  }

  build() {
    Stack() {
      // Loading overlay
      if (this.uiState.loading) {
        this.renderLoadingOverlay()
      }

      // Error overlay
      if (this.uiState.error) {
        this.renderErrorOverlay()
      }

      // Main content
      Scroll() {
        this.mainContent()
      }
      .height('100%')
      .width('100%')
    }
    .backgroundColor('#121212')
    .height('100%')
    .width('100%')
  }

  @Builder
  renderLoadingOverlay() {
    Stack() {
      LoadingProgress()
        .width(50)
        .height(50)
    }
    .width('100%')
    .height('100%')
    .align(Alignment.Center)
    .zIndex(99)
    .background($r("app.color.bg_backdrop"))
  }

  @Builder
  renderErrorOverlay() {
    Stack() {
      Text(this.uiState.error)
        .fontSize(16)
        .fontColor(Color.Red)
        .fontWeight(FontWeight.Bold)
    }
    .width('100%')
    .height('100%')
    .align(Alignment.Center)
    .zIndex(99)
    .background($r("app.color.bg_backdrop"))
  }

  @Builder
  mainContent() {
    Column({ space: 8 }) {
      Text("My Orders")
        .fontSize(22)
        .fontWeight(FontWeight.Bold)
        .margin({ bottom: 12 })

      // Dynamic list rendering - no hardcoded values
      ForEach(this.uiState.orders,
        (order: FoodOrder) => {
          OrderItem({ order: order })
        },
        (order: FoodOrder) => order.id.toString())
    }
    .constraintSize({ minHeight: '100%' })
    .width('100%')
    .padding(16)
    .alignItems(HorizontalAlign.Center)
  }
}
```

```typescript
// entry/src/main/ets/pages/Main.ets
import { MainScreen } from '../presentation/main/MainScreen'

@Entry
@ComponentV2
struct Main {
  build() {
    MainScreen()
  }
}
```

## Benefits of This Architecture

### 1. **Separation of Concerns**

- **View**: Only handles UI rendering and user interactions
- **ViewModel**: Manages business logic and state
- **Model**: Defines data structures
- **Repository**: Handles data operations

### 2. **Easy API Integration**

When you're ready to connect to a real API, simply update your repository:

```typescript
// Replace fake data with real API calls
async getFoodOrders(): Promise<Array<FoodOrder>> {
  const response = await fetch('/api/orders');
  return await response.json();
}
```

### 3. **Testability**

Each layer can be tested independently:

- Mock the repository for ViewModel tests
- Mock the ViewModel for View tests
- Test business logic without UI dependencies

### 4. **Maintainability**

- Changes to data structure only affect the model
- UI changes don't affect business logic
- Easy to add new features without breaking existing code

## Running the Project

### Prerequisites

- DevEco Studio installed
- HarmonyOS Next SDK

### Steps

1. Clone the repository:

```bash
git clone https://github.com/megaacheyounes/harmony-next-mvvm-sample.git
```

2. Open the project in DevEco Studio

3. Run on simulator or device

## Additional Resources

- [ArkTS](https://developer.huawei.com/consumer/en/doc/harmonyos-guides/arkts-overview)
- [ArkUI - UI development](https://developer.huawei.com/consumer/en/doc/harmonyos-guides/arkts-ui-development-overview)
- [State Management - MVVM](https://developer.huawei.com/consumer/en/doc/harmonyos-guides/arkts-mvvm)

---

> **Good architecture today saves hours of refactoring tomorrow!**

import MainViewModel from './MainViewModel';
import { OrderItem } from './components/OrderItem';
import FoodOrder from '../../models/FoodOrder';
import MainUIState from './MainUIState';
import hilog from '@ohos.hilog';

const TAG = 'MainScreen'

@ComponentV2
export struct MainScreen {
  //params
  @Param exampleParam: Optional<string> = undefined
  //state
  viewModel: MainViewModel = new MainViewModel();
  @Local uiState: MainUIState = this.viewModel.uiState

  async aboutToAppear() {
    hilog.info(0, TAG, 'MainScreen received parameter: %{public}s', this.exampleParam ?? 'undefined')
    await this.viewModel.loadOrders();
  }

  build() {
    Stack() {
      if (this.uiState.loading) {
        this.renderLoadingOverlay()
      }

      if (this.uiState.error) {
        this.renderErrorOverlay()
      }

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

      // Render list dynamically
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


import { MainScreen } from '../presentation/main/MainScreen'

export interface MainPageParams {
  example: string
}

@Entry
@ComponentV2
struct Main {
  @Local params: Optional<MainPageParams> = undefined

  aboutToAppear(): void {
    this.params = this.getUIContext().getRouter().getParams() as MainPageParams
  }

  build() {
    Stack() {
      MainScreen({ exampleParam: this.params?.example })
    }.width('100%')
    .height('100%')
  }
}

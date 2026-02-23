import Routes from '../Routes'

@Entry
@ComponentV2
struct Index {
  aboutToAppear() {
    this.getUIContext()
      .getRouter()
      .pushUrl({ url: Routes.Main, params: { example: 'hello world' } })
  }

  build() {
    Stack() {
      Image($r("app.media.startIcon"))
        .height("20%")
        .width("20%")
        .objectFit(ImageFit.Contain)
    }
    .alignContent(Alignment.Center)
    .backgroundColor($r("app.color.background"))
    .height('100%')
    .width('100%')

  }
}


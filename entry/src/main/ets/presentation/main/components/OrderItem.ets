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

import FoodOrder from "../../models/FoodOrder";

@ObservedV2
export default class MainUIState {
  @Trace
  public loading: boolean = true
  @Trace
  public error?: string
  @Trace
  public orders: Array<FoodOrder> = new Array()
}

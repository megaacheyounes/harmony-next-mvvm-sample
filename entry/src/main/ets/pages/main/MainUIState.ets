import FoodOrder from "../../models/FoodOrder";

@Observed
export default class MainUIState {
  @Track
  public loading: boolean = true
  @Track
  public error?: string
  @Track
  public orders: Array<FoodOrder> = new Array()
}

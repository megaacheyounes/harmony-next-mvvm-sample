import FoodOrder from "../models/FoodOrder";
import { delay } from "../utils/Utils";

export class FakeRepository {
  private mockData: Array<FoodOrder> = [
    {
      id: 1,
      title: "Pizza Margherita",
      price: 25,
      status: "Delivered"
    },
    {
      id: 2,
      title: "Sushi Box",
      price: 40,
      status: "On the way"
    },
    {
      id: 3,
      title: "Burger Combo",
      price: 18,
      status: "Preparing"
    },
  ];

  async getFoodOrders(): Promise<Array<FoodOrder>> {
    // Simulate API call with delay
    await delay(1000)

    return this.mockData
  }
}

import { FakeRepository } from "../../data/FakeRepository";
import MainUIState from "./MainUIState";

export default class MainViewModel {
  private repo: FakeRepository = new FakeRepository();

  // Reactive state (UI will re-render when this changes)
  public uiState: MainUIState = new MainUIState();

  async loadOrders() {
    try {
      this.uiState.loading = true;

      //simulate error
      // throw new Error("No Internet connection!")

      console.log("isLoading:", this.uiState.loading)
      const orders = await this.repo.getFoodOrders();
      console.log("orders:", this.uiState.orders)
      this.uiState.orders = orders;
    } catch (e) {
      this.uiState.error = (e as Error).message;
    } finally {
      this.uiState.loading = false;
    }
    console.log("isLoading:", this.uiState.loading)
  }
}

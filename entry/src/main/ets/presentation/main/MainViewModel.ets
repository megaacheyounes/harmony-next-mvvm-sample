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
      this.uiState.error = undefined

      //simulate error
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

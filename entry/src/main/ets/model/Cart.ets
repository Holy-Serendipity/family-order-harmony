import { OrderItem } from './OrderItem';

export class Cart {
  userId: string;
  familyId: string;
  items: OrderItem[];       // Items in cart
  lastUpdated: number;
  pendingOrderId?: string;  // If cart has been converted to pending order (offline)

  constructor(init?: Partial<Cart>) {
    if (init) {
      Object.assign(this, init);
    }
  }

  static createEmpty(userId: string, familyId: string): Cart {
    return new Cart({
      userId,
      familyId,
      items: [],
      lastUpdated: Date.now()
    });
  }

  addItem(menuItem: any, quantity: number = 1): void {
    const existingIndex = this.items.findIndex(item => item.itemId === menuItem.itemId);
    if (existingIndex > -1) {
      // Update existing item quantity
      this.items[existingIndex].updateQuantity(this.items[existingIndex].quantity + quantity);
    } else {
      // Add new item
      this.items.push(OrderItem.createFromMenuItem(menuItem, quantity));
    }
    this.lastUpdated = Date.now();
  }

  removeItem(itemId: string): void {
    const index = this.items.findIndex(item => item.itemId === itemId);
    if (index > -1) {
      this.items.splice(index, 1);
      this.lastUpdated = Date.now();
    }
  }

  updateQuantity(itemId: string, newQuantity: number): void {
    const item = this.items.find(item => item.itemId === itemId);
    if (item) {
      if (newQuantity <= 0) {
        this.removeItem(itemId);
      } else {
        item.updateQuantity(newQuantity);
        this.lastUpdated = Date.now();
      }
    }
  }

  clear(): void {
    this.items = [];
    this.lastUpdated = Date.now();
  }

  getTotal(): number {
    return this.items.reduce((sum, item) => sum + item.subtotal, 0);
  }

  getItemCount(): number {
    return this.items.reduce((count, item) => count + item.quantity, 0);
  }

  isEmpty(): boolean {
    return this.items.length === 0;
  }

  toDBObject(): any {
    return {
      userId: this.userId,
      familyId: this.familyId,
      items: this.items.map(item => item.toDBObject()),
      lastUpdated: this.lastUpdated,
      pendingOrderId: this.pendingOrderId || ''
    };
  }

  static fromDBObject(dbObject: any): Cart {
    return new Cart({
      userId: dbObject.userId,
      familyId: dbObject.familyId,
      items: dbObject.items.map((item: any) => OrderItem.fromDBObject(item)),
      lastUpdated: dbObject.lastUpdated,
      pendingOrderId: dbObject.pendingOrderId || undefined
    });
  }
}
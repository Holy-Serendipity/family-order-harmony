export class OrderItem {
  itemId: string;
  name: string;
  quantity: number;
  price: number;
  subtotal: number;

  constructor(init?: Partial<OrderItem>) {
    if (init) {
      Object.assign(this, init);
    }
  }

  static createFromMenuItem(menuItem: any, quantity: number): OrderItem {
    return new OrderItem({
      itemId: menuItem.itemId,
      name: menuItem.name,
      quantity,
      price: menuItem.price,
      subtotal: menuItem.price * quantity
    });
  }

  updateQuantity(newQuantity: number): void {
    this.quantity = newQuantity;
    this.subtotal = this.price * newQuantity;
  }

  toDBObject(): any {
    return {
      itemId: this.itemId,
      name: this.name,
      quantity: this.quantity,
      price: this.price,
      subtotal: this.subtotal
    };
  }

  static fromDBObject(dbObject: any): OrderItem {
    return new OrderItem({
      itemId: dbObject.itemId,
      name: dbObject.name,
      quantity: dbObject.quantity,
      price: dbObject.price,
      subtotal: dbObject.subtotal
    });
  }
}
import { OrderItem } from './OrderItem';

export class Order {
  orderId: string;
  familyId: string;
  userId: string;           // Who placed the order
  items: OrderItem[];       // Array of ordered items
  totalAmount: number;
  status: 'pending' | 'preparing' | 'ready' | 'delivered' | 'cancelled';
  specialInstructions?: string;
  orderTime: number;
  estimatedReadyTime?: number;
  deliveredTime?: number;

  constructor(init?: Partial<Order>) {
    if (init) {
      Object.assign(this, init);
    }
  }

  static createNew(
    familyId: string,
    userId: string,
    items: OrderItem[],
    specialInstructions?: string
  ): Order {
    const now = Date.now();
    const totalAmount = items.reduce((sum, item) => sum + item.subtotal, 0);

    return new Order({
      orderId: `order_${now}_${Math.random().toString(36).substr(2, 9)}`,
      familyId,
      userId,
      items,
      totalAmount,
      status: 'pending',
      specialInstructions: specialInstructions || '',
      orderTime: now
    });
  }

  updateStatus(newStatus: 'pending' | 'preparing' | 'ready' | 'delivered' | 'cancelled'): void {
    this.status = newStatus;
    if (newStatus === 'delivered') {
      this.deliveredTime = Date.now();
    }
  }

  setEstimatedReadyTime(minutes: number): void {
    this.estimatedReadyTime = this.orderTime + (minutes * 60 * 1000);
  }

  toDBObject(): any {
    return {
      orderId: this.orderId,
      familyId: this.familyId,
      userId: this.userId,
      items: this.items.map(item => item.toDBObject()),
      totalAmount: this.totalAmount,
      status: this.status,
      specialInstructions: this.specialInstructions || '',
      orderTime: this.orderTime,
      estimatedReadyTime: this.estimatedReadyTime || 0,
      deliveredTime: this.deliveredTime || 0
    };
  }

  static fromDBObject(dbObject: any): Order {
    return new Order({
      orderId: dbObject.orderId,
      familyId: dbObject.familyId,
      userId: dbObject.userId,
      items: dbObject.items.map((item: any) => OrderItem.fromDBObject(item)),
      totalAmount: dbObject.totalAmount,
      status: dbObject.status,
      specialInstructions: dbObject.specialInstructions,
      orderTime: dbObject.orderTime,
      estimatedReadyTime: dbObject.estimatedReadyTime,
      deliveredTime: dbObject.deliveredTime
    });
  }
}
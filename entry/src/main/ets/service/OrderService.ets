import { Order } from '../model/Order';
import { OrderItem } from '../model/OrderItem';
import { Cart } from '../model/Cart';

export class OrderService {
  private static pendingOrders: Order[] = [];
  private static cart: Cart | null = null;

  // Place a new order
  static async placeOrder(
    familyId: string,
    userId: string,
    items: OrderItem[],
    specialInstructions?: string
  ): Promise<Order | null> {
    try {
      const order = Order.createNew(familyId, userId, items, specialInstructions);
      console.log('Placing order:', order.orderId);

      // Call cloud function to process order
      // await agconnect.cloud().callFunction({
      //   name: 'processOrder',
      //   data: order.toDBObject()
      // });

      // Save order locally for offline support
      this.pendingOrders.push(order);
      await this.savePendingOrders();

      return order;
    } catch (error) {
      console.error('Failed to place order:', error);

      // If online order fails, save as pending offline order
      const order = Order.createNew(familyId, userId, items, specialInstructions);
      order.updateStatus('pending');
      this.pendingOrders.push(order);
      await this.savePendingOrders();

      return order;
    }
  }

  // Get orders for a user
  static async getOrdersForUser(userId: string, familyId: string): Promise<Order[]> {
    try {
      // Fetch from Cloud DB
      console.log('Fetching orders for user:', userId);

      // Mock data for development
      const mockOrders: Order[] = [
        Order.createNew(familyId, userId, [
          OrderItem.createFromMenuItem({ itemId: 'item1', name: 'Grilled Chicken', price: 12.99 }, 2)
        ], 'Extra sauce please')
      ];

      // Combine with pending orders
      const userPendingOrders = this.pendingOrders.filter(
        order => order.userId === userId && order.familyId === familyId
      );

      return [...mockOrders, ...userPendingOrders];
    } catch (error) {
      console.error('Failed to get orders:', error);
      return [];
    }
  }

  // Get orders for a family
  static async getOrdersForFamily(familyId: string): Promise<Order[]> {
    try {
      console.log('Fetching orders for family:', familyId);

      // Mock data
      const mockOrders: Order[] = [
        Order.createNew(familyId, 'user1', [
          OrderItem.createFromMenuItem({ itemId: 'item1', name: 'Grilled Chicken', price: 12.99 }, 1)
        ], ''),
        Order.createNew(familyId, 'user2', [
          OrderItem.createFromMenuItem({ itemId: 'item2', name: 'Caesar Salad', price: 8.99 }, 2)
        ], 'No croutons')
      ];

      const familyPendingOrders = this.pendingOrders.filter(
        order => order.familyId === familyId
      );

      return [...mockOrders, ...familyPendingOrders];
    } catch (error) {
      console.error('Failed to get family orders:', error);
      return [];
    }
  }

  // Update order status
  static async updateOrderStatus(orderId: string, status: 'pending' | 'preparing' | 'ready' | 'delivered' | 'cancelled'): Promise<boolean> {
    try {
      console.log('Updating order status:', orderId, status);

      // Update in Cloud DB
      // await agconnect.cloud().db.collection('orders').doc(orderId).update({ status });

      // Update local pending orders if exists
      const pendingIndex = this.pendingOrders.findIndex(order => order.orderId === orderId);
      if (pendingIndex > -1) {
        this.pendingOrders[pendingIndex].updateStatus(status);
        await this.savePendingOrders();
      }

      return true;
    } catch (error) {
      console.error('Failed to update order status:', error);
      return false;
    }
  }

  // Get order by ID
  static async getOrderById(orderId: string): Promise<Order | null> {
    // Check pending orders first
    const pendingOrder = this.pendingOrders.find(order => order.orderId === orderId);
    if (pendingOrder) {
      return pendingOrder;
    }

    try {
      // Fetch from Cloud DB
      // const doc = await agconnect.cloud().db.collection('orders').doc(orderId).get();
      // return doc.exists ? Order.fromDBObject(doc.data()) : null;

      // Mock implementation
      return null;
    } catch (error) {
      console.error('Failed to get order:', error);
      return null;
    }
  }

  // Cart management
  static async getCart(userId: string, familyId: string): Promise<Cart> {
    if (!this.cart) {
      this.cart = Cart.createEmpty(userId, familyId);
      await this.loadCart();
    }
    return this.cart;
  }

  static async saveCart(cart: Cart): Promise<void> {
    this.cart = cart;
    await this.saveCartToStorage();
  }

  static async clearCart(): Promise<void> {
    if (this.cart) {
      this.cart.clear();
      await this.saveCartToStorage();
    }
  }

  // Sync pending orders (offline support)
  static async syncPendingOrders(): Promise<void> {
    if (this.pendingOrders.length === 0) {
      return;
    }

    console.log('Syncing', this.pendingOrders.length, 'pending orders');

    const successfulOrders: Order[] = [];

    for (const order of this.pendingOrders) {
      try {
        // Try to submit each pending order
        // await agconnect.cloud().callFunction({
        //   name: 'processOrder',
        //   data: order.toDBObject()
        // });

        // If successful, mark for removal
        successfulOrders.push(order);
      } catch (error) {
        console.error('Failed to sync order:', order.orderId, error);
      }
    }

    // Remove successfully synced orders
    this.pendingOrders = this.pendingOrders.filter(
      order => !successfulOrders.includes(order)
    );

    await this.savePendingOrders();
  }

  // Storage methods
  private static async savePendingOrders(): Promise<void> {
    // Implement using @ohos.data-storage
    console.log('Pending orders saved:', this.pendingOrders.length);
  }

  private static async loadCart(): Promise<void> {
    // Load cart from storage
    console.log('Loading cart from storage');
  }

  private static async saveCartToStorage(): Promise<void> {
    // Save cart to storage
    console.log('Cart saved to storage');
  }
}
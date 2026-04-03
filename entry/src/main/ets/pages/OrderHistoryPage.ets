import { OrderService } from '../service/OrderService';
import { AuthService } from '../service/AuthService';
import { Order } from '../model/Order';

@Entry
@Component
struct OrderHistoryPage {
  @State private orders: Order[] = [];
  @State private filteredOrders: Order[] = [];
  @State private statusFilter: string = 'all';
  @State private isLoading: boolean = true;
  @State private statusOptions: string[] = ['all', 'pending', 'preparing', 'ready', 'delivered', 'cancelled'];

  aboutToAppear() {
    this.loadOrders();
  }

  async loadOrders() {
    this.isLoading = true;

    try {
      const user = AuthService.getCurrentUser();
      if (!user || !user.familyId) {
        console.error('User not authenticated');
        return;
      }

      this.orders = await OrderService.getOrdersForUser(user.userId, user.familyId);
      this.filterOrders();
    } catch (error) {
      console.error('Failed to load orders:', error);
    } finally {
      this.isLoading = false;
    }
  }

  filterOrders() {
    if (this.statusFilter === 'all') {
      this.filteredOrders = this.orders;
    } else {
      this.filteredOrders = this.orders.filter(order => order.status === this.statusFilter);
    }

    // Sort by order time (newest first)
    this.filteredOrders.sort((a, b) => b.orderTime - a.orderTime);
  }

  onStatusFilterChange(status: string) {
    this.statusFilter = status;
    this.filterOrders();
  }

  onBackClick() {
    // router.back();
    console.log('Go back');
  }

  onRefresh() {
    this.loadOrders();
  }

  formatDate(timestamp: number): string {
    const date = new Date(timestamp);
    return date.toLocaleDateString('en-US', {
      month: 'short',
      day: 'numeric',
      year: 'numeric',
      hour: '2-digit',
      minute: '2-digit'
    });
  }

  getStatusColor(status: string): ResourceColor {
    const colors: Record<string, ResourceColor> = {
      'pending': $r('app.color.warning_color'),
      'preparing': $r('app.color.primary_color'),
      'ready': $r('app.color.success_color'),
      'delivered': $r('app.color.secondary_color'),
      'cancelled': $r('app.color.error_color')
    };
    return colors[status] || $r('app.color.text_secondary');
  }

  build() {
    Column({ space: 0 }) {
      // Header
      Row({ space: 15 }) {
        Button($r('app.media.ic_back'), { type: ButtonType.Circle })
          .width(40)
          .height(40)
          .backgroundColor(Color.TRANSPARENT)
          .onClick(() => this.onBackClick())

        Text($r('app.string.order_history_title'))
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
          .layoutWeight(1)

        // Refresh button
        Button($r('app.media.ic_refresh'), { type: ButtonType.Circle })
          .width(40)
          .height(40)
          .backgroundColor(Color.TRANSPARENT)
          .onClick(() => this.onRefresh())
          .enabled(!this.isLoading)
      }
      .width('100%')
      .padding({ top: 20, left: 15, right: 15 })

      // Status filters
      Scroll(.horizontal) {
        Row({ space: 10 }) {
          ForEach(this.statusOptions, (status: string) => {
            Button(status === 'all' ? 'All Orders' : this.formatStatus(status), {
              type: ButtonType.Capsule
            })
              .padding({ left: 20, right: 20 })
              .height(40)
              .backgroundColor(
                this.statusFilter === status
                  ? this.getStatusColor(status)
                  : $r('app.color.card_background')
              )
              .fontColor(
                this.statusFilter === status
                  ? Color.White
                  : $r('app.color.text_primary')
              )
              .onClick(() => this.onStatusFilterChange(status))
          })
        }
        .padding({ left: 15, right: 15 })
      }
      .margin({ top: 15 })
      .width('100%')

      // Orders list
      if (this.isLoading) {
        Column() {
          LoadingProgress()
            .color($r('app.color.primary_color'))
            .width(50)
            .height(50)

          Text('Loading orders...')
            .fontSize(14)
            .fontColor($r('app.color.text_secondary'))
            .margin({ top: 10 })
        }
        .width('100%')
        .height('60%')
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)
      } else if (this.filteredOrders.length === 0) {
        Column() {
          Image($r('app.media.ic_empty_orders'))
            .width(150)
            .height(150)
            .margin({ bottom: 20 })

          Text('No orders found')
            .fontSize(18)
            .fontColor($r('app.color.text_secondary'))
            .margin({ bottom: 10 })

          if (this.statusFilter !== 'all') {
            Button('Show All Orders', { type: ButtonType.Normal })
              .width(150)
              .height(45)
              .onClick(() => this.onStatusFilterChange('all'))
          } else {
            Text('Your order history will appear here')
              .fontSize(14)
              .fontColor($r('app.color.text_secondary').opacity(0.7))
          }
        }
        .width('100%')
        .height('60%')
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)
      } else {
        List({ space: 15 }) {
          ForEach(this.filteredOrders, (order: Order) => {
            ListItem() {
              this.orderCard(order)
            }
          })
        }
        .layoutWeight(1)
        .padding({ top: 20, left: 15, right: 15, bottom: 20 })
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.background_color'))
  }

  @Builder
  orderCard(order: Order) {
    Column({ space: 12 }) {
      // Header with order ID and status
      Row({ space: 10 }) {
        Column({ space: 3 }) {
          Text(`Order #${order.orderId.substring(0, 8)}`)
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.text_primary'))

          Text(this.formatDate(order.orderTime))
            .fontSize(12)
            .fontColor($r('app.color.text_secondary'))
        }
        .layoutWeight(1)

        // Status badge
        Text(this.formatStatus(order.status))
          .fontSize(12)
          .fontColor(Color.White)
          .backgroundColor(this.getStatusColor(order.status))
          .padding({ left: 12, right: 12, top: 6, bottom: 6 })
          .borderRadius(15)
      }
      .width('100%')

      // Order items preview
      Column({ space: 5 }) {
        ForEach(order.items.slice(0, 2), (item, index) => {
          Row({ space: 10 }) {
            Text(`• ${item.quantity}x ${item.name}`)
              .fontSize(14)
              .fontColor($r('app.color.text_primary'))
              .layoutWeight(1)

            Text(`$${item.subtotal.toFixed(2)}`)
              .fontSize(14)
              .fontColor($r('app.color.text_primary'))
          }
        })

        if (order.items.length > 2) {
          Text(`...and ${order.items.length - 2} more items`)
            .fontSize(12)
            .fontColor($r('app.color.text_secondary'))
            .margin({ top: 5 })
        }
      }
      .width('100%')
      .padding({ top: 5, bottom: 5 })

      // Special instructions
      if (order.specialInstructions) {
        Row({ space: 10 }) {
          Text('Note:')
            .fontSize(12)
            .fontColor($r('app.color.text_secondary'))

          Text(order.specialInstructions)
            .fontSize(12)
            .fontColor($r('app.color.text_primary'))
            .layoutWeight(1)
            .maxLines(2)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
        }
        .width('100%')
        .padding({ top: 5, bottom: 5 })
      }

      // Footer with total
      Row({ space: 10 }) {
        Text('Total')
          .fontSize(14)
          .fontColor($r('app.color.text_secondary'))
          .layoutWeight(1)

        Text(`$${order.totalAmount.toFixed(2)}`)
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.primary_color'))
      }
      .width('100%')
      .padding({ top: 5 })
    }
    .padding(15)
    .backgroundColor($r('app.color.card_background'))
    .borderRadius(12)
    .width('100%')
  }

  formatStatus(status: string): string {
    const map: Record<string, string> = {
      'pending': 'Pending',
      'preparing': 'Preparing',
      'ready': 'Ready',
      'delivered': 'Delivered',
      'cancelled': 'Cancelled'
    };
    return map[status] || status;
  }
}
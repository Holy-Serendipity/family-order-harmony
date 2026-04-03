/**
 * Reusable Order Card component for order history
 */

import { Order } from '../model/Order';
import { DateFormatter } from '../utils/DateFormatter';

@Component
export struct OrderCard {
  private order: Order;
  private onCardClick: (order: Order) => void = () => {};
  private compact: boolean = false;

  build() {
    Column({ space: this.compact ? 8 : 12 }) {
      // Header with order ID and status
      Row({ space: 10 }) {
        Column({ space: 3 }) {
          Text(`Order #${this.order.orderId.substring(0, 8)}`)
            .fontSize(this.compact ? 14 : 16)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.text_primary'))

          Text(DateFormatter.formatDateTime(this.order.orderTime))
            .fontSize(this.compact ? 10 : 12)
            .fontColor($r('app.color.text_secondary'))
        }
        .layoutWeight(1)

        // Status badge
        Text(this.formatStatus(this.order.status))
          .fontSize(this.compact ? 10 : 12)
          .fontColor(Color.White)
          .backgroundColor(this.getStatusColor(this.order.status))
          .padding({ left: 12, right: 12, top: 6, bottom: 6 })
          .borderRadius(15)
      }
      .width('100%')

      // Order items preview
      Column({ space: 5 }) {
        ForEach(this.order.items.slice(0, this.compact ? 1 : 2), (item, index) => {
          Row({ space: 10 }) {
            Text(`• ${item.quantity}x ${item.name}`)
              .fontSize(this.compact ? 12 : 14)
              .fontColor($r('app.color.text_primary'))
              .layoutWeight(1)

            Text(`$${item.subtotal.toFixed(2)}`)
              .fontSize(this.compact ? 12 : 14)
              .fontColor($r('app.color.text_primary'))
          }
        })

        if (this.order.items.length > (this.compact ? 1 : 2)) {
          Text(`...and ${this.order.items.length - (this.compact ? 1 : 2)} more items`)
            .fontSize(this.compact ? 10 : 12)
            .fontColor($r('app.color.text_secondary'))
            .margin({ top: 5 })
        }
      }
      .width('100%')
      .padding({ top: 5, bottom: 5 })

      // Special instructions
      if (this.order.specialInstructions && !this.compact) {
        Row({ space: 10 }) {
          Text('Note:')
            .fontSize(12)
            .fontColor($r('app.color.text_secondary'))

          Text(this.order.specialInstructions)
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
          .fontSize(this.compact ? 13 : 14)
          .fontColor($r('app.color.text_secondary'))
          .layoutWeight(1)

        Text(`$${this.order.totalAmount.toFixed(2)}`)
          .fontSize(this.compact ? 15 : 16)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.primary_color'))
      }
      .width('100%')
      .padding({ top: 5 })
    }
    .padding(this.compact ? 10 : 15)
    .backgroundColor($r('app.color.card_background'))
    .borderRadius(12)
    .width('100%')
    .onClick(() => this.onCardClick(this.order))
  }

  private formatStatus(status: string): string {
    const map: Record<string, string> = {
      'pending': 'Pending',
      'preparing': 'Preparing',
      'ready': 'Ready',
      'delivered': 'Delivered',
      'cancelled': 'Cancelled'
    };
    return map[status] || status;
  }

  private getStatusColor(status: string): ResourceColor {
    const colors: Record<string, ResourceColor> = {
      'pending': $r('app.color.warning_color'),
      'preparing': $r('app.color.primary_color'),
      'ready': $r('app.color.success_color'),
      'delivered': $r('app.color.secondary_color'),
      'cancelled': $r('app.color.error_color')
    };
    return colors[status] || $r('app.color.text_secondary');
  }
}
/**
 * Reusable Menu Item Card component
 */

import { MenuItem } from '../model/MenuItem';

@Component
export struct MenuItemCard {
  private item: MenuItem;
  private onAddToCart: (item: MenuItem) => void = () => {};
  private showAddButton: boolean = true;
  private compact: boolean = false;

  build() {
    Column({ space: this.compact ? 8 : 12 }) {
      // Item image and info row
      Row({ space: 15 }) {
        // Image placeholder
        Column()
          .width(this.compact ? 60 : 80)
          .height(this.compact ? 60 : 80)
          .backgroundColor($r('app.color.secondary_color').opacity(0.2))
          .borderRadius(8)
          .justifyContent(FlexAlign.Center)
          .alignItems(HorizontalAlign.Center)

        Column({ space: 5 }) {
          Row({ space: 10 }) {
            Text(this.item.name)
              .fontSize(this.compact ? 16 : 18)
              .fontWeight(FontWeight.Medium)
              .fontColor($r('app.color.text_primary'))
              .layoutWeight(1)

            Text(`$${this.item.price.toFixed(2)}`)
              .fontSize(this.compact ? 14 : 16)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.primary_color'))
          }
          .width('100%')

          Text(this.item.description)
            .fontSize(this.compact ? 12 : 14)
            .fontColor($r('app.color.text_secondary'))
            .maxLines(this.compact ? 1 : 2)
            .textOverflow({ overflow: TextOverflow.Ellipsis })

          // Category and availability
          Row({ space: 10 }) {
            Text(this.formatCategory(this.item.category))
              .fontSize(12)
              .fontColor($r('app.color.secondary_color'))
              .backgroundColor($r('app.color.secondary_color').opacity(0.1))
              .padding({ left: 8, right: 8, top: 4, bottom: 4 })
              .borderRadius(4)

            if (!this.item.available) {
              Text('Unavailable')
                .fontSize(12)
                .fontColor($r('app.color.error_color'))
                .backgroundColor($r('app.color.error_color').opacity(0.1))
                .padding({ left: 8, right: 8, top: 4, bottom: 4 })
                .borderRadius(4)
            }
          }
          .margin({ top: 5 })
        }
        .layoutWeight(1)
      }
      .width('100%')

      // Add to cart button (if enabled)
      if (this.showAddButton && this.item.available) {
        Button('Add to Cart', {
          type: ButtonType.Normal
        })
          .width('100%')
          .height(this.compact ? 35 : 40)
          .backgroundColor($r('app.color.primary_color'))
          .fontColor(Color.White)
          .margin({ top: this.compact ? 5 : 10 })
          .onClick(() => this.onAddToCart(this.item))
      }
    }
    .padding(this.compact ? 10 : 15)
    .backgroundColor($r('app.color.card_background'))
    .borderRadius(12)
    .width('100%')
  }

  private formatCategory(category: string): string {
    const map: Record<string, string> = {
      'main': 'Main Course',
      'side': 'Side Dish',
      'drink': 'Drink',
      'dessert': 'Dessert'
    };
    return map[category] || category;
  }
}
import { OrderService } from '../service/OrderService';
import { AuthService } from '../service/AuthService';
import { NotificationService } from '../service/NotificationService';
import { Cart } from '../model/Cart';
import { OrderItem } from '../model/OrderItem';

@Entry
@Component
struct CartPage {
  @State private cart: Cart | null = null;
  @State private isLoading: boolean = true;
  @State private isCheckingOut: boolean = false;
  @State private specialInstructions: string = '';
  @State private showCheckoutDialog: boolean = false;

  aboutToAppear() {
    this.loadCart();
  }

  async loadCart() {
    this.isLoading = true;

    try {
      const user = AuthService.getCurrentUser();
      if (!user || !user.familyId) {
        console.error('User not authenticated');
        return;
      }

      this.cart = await OrderService.getCart(user.userId, user.familyId);
    } catch (error) {
      console.error('Failed to load cart:', error);
    } finally {
      this.isLoading = false;
    }
  }

  async updateQuantity(itemId: string, newQuantity: number) {
    if (!this.cart) return;

    this.cart.updateQuantity(itemId, newQuantity);
    await OrderService.saveCart(this.cart);
    this.loadCart(); // Refresh
  }

  async removeItem(itemId: string) {
    if (!this.cart) return;

    this.cart.removeItem(itemId);
    await OrderService.saveCart(this.cart);
    this.loadCart(); // Refresh
  }

  async clearCart() {
    if (!this.cart) return;

    this.cart.clear();
    await OrderService.saveCart(this.cart);
    this.loadCart(); // Refresh
  }

  async onCheckout() {
    if (!this.cart || this.cart.isEmpty()) {
      console.error('Cart is empty');
      return;
    }

    this.showCheckoutDialog = true;
  }

  async confirmCheckout() {
    if (!this.cart || this.cart.isEmpty()) {
      return;
    }

    this.isCheckingOut = true;

    try {
      const user = AuthService.getCurrentUser();
      if (!user || !user.familyId) {
        throw new Error('User not authenticated');
      }

      // Place order
      const order = await OrderService.placeOrder(
        user.familyId,
        user.userId,
        this.cart.items,
        this.specialInstructions.trim() || undefined
      );

      if (order) {
        // Send notification to family admins
        await NotificationService.sendNewOrderNotification(
          user.familyId,
          order.orderId,
          user.displayName
        );

        // Clear cart
        await this.clearCart();

        // Show success message
        console.log('Order placed successfully:', order.orderId);

        // Navigate to order history
        // router.replaceUrl({ url: 'pages/OrderHistoryPage' });
      } else {
        throw new Error('Failed to place order');
      }
    } catch (error) {
      console.error('Checkout failed:', error);
    } finally {
      this.isCheckingOut = false;
      this.showCheckoutDialog = false;
      this.specialInstructions = '';
    }
  }

  onBackClick() {
    // router.back();
    console.log('Go back');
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

        Text($r('app.string.cart_title'))
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
          .layoutWeight(1)

        // Clear cart button
        if (this.cart && !this.cart.isEmpty()) {
          Button('Clear', { type: ButtonType.Normal })
            .height(35)
            .backgroundColor($r('app.color.error_color').opacity(0.1))
            .fontColor($r('app.color.error_color'))
            .fontSize(14)
            .onClick(() => this.clearCart())
        }
      }
      .width('100%')
      .padding({ top: 20, left: 15, right: 15 })

      // Cart content
      if (this.isLoading) {
        Column() {
          LoadingProgress()
            .color($r('app.color.primary_color'))
            .width(50)
            .height(50)

          Text('Loading cart...')
            .fontSize(14)
            .fontColor($r('app.color.text_secondary'))
            .margin({ top: 10 })
        }
        .width('100%')
        .height('60%')
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)
      } else if (!this.cart || this.cart.isEmpty()) {
        Column() {
          Image($r('app.media.ic_empty_cart'))
            .width(150)
            .height(150)
            .margin({ bottom: 20 })

          Text('Your cart is empty')
            .fontSize(18)
            .fontColor($r('app.color.text_secondary'))
            .margin({ bottom: 10 })

          Text('Add some delicious items from the menu!')
            .fontSize(14)
            .fontColor($r('app.color.text_secondary').opacity(0.7))
            .margin({ bottom: 30 })

          Button('Browse Menu', { type: ButtonType.Normal })
            .width(150)
            .height(45)
            .backgroundColor($r('app.color.primary_color'))
            .fontColor(Color.White)
            .onClick(() => {
              // router.pushUrl({ url: 'pages/MenuPage' });
              console.log('Navigate to Menu');
            })
        }
        .width('100%')
        .height('60%')
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)
      } else {
        Column({ space: 0 }) {
          // Cart items list
          List({ space: 10 }) {
            ForEach(this.cart.items, (item: OrderItem) => {
              ListItem() {
                this.cartItemCard(item)
              }
            })
          }
          .layoutWeight(1)
          .padding({ top: 20, left: 15, right: 15 })

          // Order summary
          Column({ space: 15 }) {
            Divider()
              .strokeWidth(1)
              .color($r('app.color.secondary_color').opacity(0.3))

            // Special instructions
            Column({ space: 8 }) {
              Text('Special Instructions (Optional)')
                .fontSize(14)
                .fontColor($r('app.color.text_primary'))
                .width('100%')

              TextInput({ placeholder: 'E.g., no onions, extra sauce, etc.' })
                .width('100%')
                .height(60)
                .backgroundColor(Color.White)
                .borderRadius(8)
                .padding(10)
                .onChange((value: string) => {
                  this.specialInstructions = value;
                })
            }
            .padding({ left: 15, right: 15 })

            // Total section
            Column({ space: 10 }) {
              Row({ space: 10 }) {
                Text('Subtotal')
                  .fontSize(16)
                  .fontColor($r('app.color.text_secondary'))
                  .layoutWeight(1)

                Text(`$${this.cart.getTotal().toFixed(2)}`)
                  .fontSize(16)
                  .fontColor($r('app.color.text_primary'))
                  .fontWeight(FontWeight.Medium)
              }

              Row({ space: 10 }) {
                Text('Tax (10%)')
                  .fontSize(16)
                  .fontColor($r('app.color.text_secondary'))
                  .layoutWeight(1)

                Text(`$${(this.cart.getTotal() * 0.1).toFixed(2)}`)
                  .fontSize(16)
                  .fontColor($r('app.color.text_primary'))
                  .fontWeight(FontWeight.Medium)
              }

              Divider()
                .strokeWidth(1)
                .color($r('app.color.secondary_color'))

              Row({ space: 10 }) {
                Text('Total')
                  .fontSize(18)
                  .fontColor($r('app.color.text_primary'))
                  .fontWeight(FontWeight.Bold)
                  .layoutWeight(1)

                Text(`$${(this.cart.getTotal() * 1.1).toFixed(2)}`)
                  .fontSize(20)
                  .fontColor($r('app.color.primary_color'))
                  .fontWeight(FontWeight.Bold)
              }
            }
            .padding({ left: 15, right: 15, top: 10, bottom: 10 })
            .backgroundColor($r('app.color.card_background'))
            .borderRadius(12)
            .margin({ left: 15, right: 15 })

            // Checkout button
            Button('Checkout', { type: ButtonType.Normal })
              .width('90%')
              .height(55)
              .backgroundColor($r('app.color.success_color'))
              .fontColor(Color.White)
              .fontSize(18)
              .fontWeight(FontWeight.Medium)
              .margin({ top: 10, bottom: 30 })
              .onClick(() => this.onCheckout())
          }
        }
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.background_color'))

    // Checkout confirmation dialog
    .bindSheet(
      $raw(this.showCheckoutDialog),
      this.checkoutDialog(),
      {
        height: 400,
        showClose: true,
        dragBar: true
      }
    )
  }

  @Builder
  cartItemCard(item: OrderItem) {
    Column({ space: 12 }) {
      Row({ space: 15 }) {
        Column({ space: 5 }) {
          Text(item.name)
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor($r('app.color.text_primary'))
            .width('100%')

          Text(`$${item.price.toFixed(2)} each`)
            .fontSize(14)
            .fontColor($r('app.color.text_secondary'))
        }
        .layoutWeight(1)

        // Quantity controls
        Row({ space: 10 }) {
          Button('-', { type: ButtonType.Circle })
            .width(35)
            .height(35)
            .backgroundColor($r('app.color.secondary_color').opacity(0.1))
            .fontColor($r('app.color.text_primary'))
            .enabled(item.quantity > 1)
            .onClick(() => this.updateQuantity(item.itemId, item.quantity - 1))

          Text(item.quantity.toString())
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor($r('app.color.text_primary'))
            .width(40)
            .textAlign(TextAlign.Center)

          Button('+', { type: ButtonType.Circle })
            .width(35)
            .height(35)
            .backgroundColor($r('app.color.primary_color').opacity(0.1))
            .fontColor($r('app.color.primary_color'))
            .onClick(() => this.updateQuantity(item.itemId, item.quantity + 1))
        }

        // Subtotal and remove
        Column({ space: 5 }) {
          Text(`$${item.subtotal.toFixed(2)}`)
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.primary_color'))

          Button('Remove', { type: ButtonType.Normal })
            .width(70)
            .height(25)
            .backgroundColor($r('app.color.error_color').opacity(0.1))
            .fontColor($r('app.color.error_color'))
            .fontSize(12)
            .onClick(() => this.removeItem(item.itemId))
        }
      }
      .width('100%')
    }
    .padding(15)
    .backgroundColor($r('app.color.card_background'))
    .borderRadius(12)
    .width('100%')
  }

  @Builder
  checkoutDialog() {
    Column({ space: 20 }) {
      Text('Confirm Order')
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
        .width('100%')
        .textAlign(TextAlign.Center)

      Text('Please review your order before confirming:')
        .fontSize(14)
        .fontColor($r('app.color.text_secondary'))
        .width('100%')
        .textAlign(TextAlign.Center)
        .padding({ left: 20, right: 20 })

      Divider()
        .strokeWidth(1)
        .color($r('app.color.secondary_color'))

      // Order summary
      if (this.cart) {
        Column({ space: 10 }) {
          ForEach(this.cart.items.slice(0, 3), (item: OrderItem) => {
            Row({ space: 10 }) {
              Text(`${item.quantity}x ${item.name}`)
                .fontSize(14)
                .fontColor($r('app.color.text_primary'))
                .layoutWeight(1)

              Text(`$${item.subtotal.toFixed(2)}`)
                .fontSize(14)
                .fontColor($r('app.color.text_primary'))
            }
          })

          if (this.cart.items.length > 3) {
            Text(`...and ${this.cart.items.length - 3} more items`)
              .fontSize(12)
              .fontColor($r('app.color.text_secondary'))
              .width('100%')
              .textAlign(TextAlign.Center)
              .margin({ top: 5 })
          }

          Divider()
            .strokeWidth(1)
            .color($r('app.color.secondary_color').opacity(0.3))
            .margin({ top: 10 })

          Row({ space: 10 }) {
            Text('Total')
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.text_primary'))
              .layoutWeight(1)

            Text(`$${(this.cart.getTotal() * 1.1).toFixed(2)}`)
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.primary_color'))
          }
          .margin({ top: 10 })
        }
        .width('100%')
        .padding(15)
        .backgroundColor($r('app.color.background_color'))
        .borderRadius(8)
      }

      // Special instructions preview
      if (this.specialInstructions.trim()) {
        Column({ space: 8 }) {
          Text('Special Instructions:')
            .fontSize(14)
            .fontColor($r('app.color.text_secondary'))
            .width('100%')

          Text(this.specialInstructions)
            .fontSize(14)
            .fontColor($r('app.color.text_primary'))
            .width('100%')
            .padding(10)
            .backgroundColor($r('app.color.background_color'))
            .borderRadius(8)
        }
        .width('100%')
      }

      // Buttons
      Row({ space: 15 }) {
        Button('Cancel', { type: ButtonType.Normal })
          .width('50%')
          .height(45)
          .backgroundColor($r('app.color.secondary_color').opacity(0.1))
          .fontColor($r('app.color.text_primary'))
          .onClick(() => {
            this.showCheckoutDialog = false;
          })

        Button('Confirm Order', { type: ButtonType.Normal })
          .width('50%')
          .height(45)
          .backgroundColor($r('app.color.success_color'))
          .fontColor(Color.White)
          .onClick(() => this.confirmCheckout())
          .enabled(!this.isCheckingOut)
      }
      .width('100%')
      .margin({ top: 10 })
    }
    .width('100%')
    .padding(20)
  }
}
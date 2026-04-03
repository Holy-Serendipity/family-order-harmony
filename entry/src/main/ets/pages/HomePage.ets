import { AuthService } from '../service/AuthService';
import { FamilyService } from '../service/FamilyService';
import { OrderService } from '../service/OrderService';
import { MenuService } from '../service/MenuService';

@Entry
@Component
struct HomePage {
  @State private userName: string = '';
  @State private familyName: string = '';
  @State private todaysOrderCount: number = 0;
  @State private menuItemCount: number = 0;
  @State private isAdmin: boolean = false;
  @State private isLoading: boolean = true;

  aboutToAppear() {
    this.loadHomeData();
  }

  async loadHomeData() {
    this.isLoading = true;

    try {
      const user = AuthService.getCurrentUser();
      if (!user) {
        // Redirect to login
        // router.replaceUrl({ url: 'pages/LoginPage' });
        return;
      }

      this.userName = user.displayName;
      this.isAdmin = user.role === 'admin';

      const family = FamilyService.getCurrentFamily();
      if (family) {
        this.familyName = family.familyName;
      }

      // Load today's orders
      const orders = await OrderService.getOrdersForUser(user.userId, user.familyId);
      const today = new Date().toDateString();
      this.todaysOrderCount = orders.filter(order => {
        const orderDate = new Date(order.orderTime).toDateString();
        return orderDate === today;
      }).length;

      // Load menu item count
      const menuItems = await MenuService.getMenuForFamily(user.familyId);
      this.menuItemCount = menuItems.length;

    } catch (error) {
      console.error('Failed to load home data:', error);
    } finally {
      this.isLoading = false;
    }
  }

  onMenuClick() {
    // router.pushUrl({ url: 'pages/MenuPage' });
    console.log('Navigate to Menu');
  }

  onCartClick() {
    // router.pushUrl({ url: 'pages/CartPage' });
    console.log('Navigate to Cart');
  }

  onOrderHistoryClick() {
    // router.pushUrl({ url: 'pages/OrderHistoryPage' });
    console.log('Navigate to Order History');
  }

  onProfileClick() {
    // router.pushUrl({ url: 'pages/ProfilePage' });
    console.log('Navigate to Profile');
  }

  onAdminClick() {
    // router.pushUrl({ url: 'pages/AdminPage' });
    console.log('Navigate to Admin');
  }

  onLogoutClick() {
    AuthService.signOut();
    // router.replaceUrl({ url: 'pages/LoginPage' });
    console.log('Logged out');
  }

  build() {
    Column({ space: 20 }) {
      // Header with user info
      Row({ space: 15 }) {
        Column({ space: 5 }) {
          Text('Welcome back,')
            .fontSize(16)
            .fontColor($r('app.color.text_secondary'))

          Text(this.userName || 'Family Member')
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.text_primary'))

          if (this.familyName) {
            Text(this.familyName)
              .fontSize(14)
              .fontColor($r('app.color.primary_color'))
              .margin({ top: 5 })
          }
        }
        .layoutWeight(1)

        // Profile icon
        Button($r('app.media.ic_profile'), { type: ButtonType.Circle })
          .width(50)
          .height(50)
          .backgroundColor($r('app.color.primary_color'))
          .onClick(() => this.onProfileClick())
      }
      .width('100%')
      .padding({ top: 20, left: 20, right: 20 })

      // Stats cards
      Row({ space: 15 }) {
        // Today's orders
        Column({ space: 8 }) {
          Text(this.todaysOrderCount.toString())
            .fontSize(28)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.primary_color'))

          Text("Today's Orders")
            .fontSize(12)
            .fontColor($r('app.color.text_secondary'))
            .textAlign(TextAlign.Center)
        }
        .padding(15)
        .backgroundColor($r('app.color.card_background'))
        .borderRadius(12)
        .width('50%')
        .alignItems(HorizontalAlign.Center)

        // Menu items
        Column({ space: 8 }) {
          Text(this.menuItemCount.toString())
            .fontSize(28)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.success_color'))

          Text('Menu Items')
            .fontSize(12)
            .fontColor($r('app.color.text_secondary'))
            .textAlign(TextAlign.Center)
        }
        .padding(15)
        .backgroundColor($r('app.color.card_background'))
        .borderRadius(12)
        .width('50%')
        .alignItems(HorizontalAlign.Center)
      }
      .width('100%')
      .padding({ left: 20, right: 20 })

      // Quick actions
      Column({ space: 15 }) {
        Text('Quick Actions')
          .fontSize(18)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.text_primary'))
          .width('100%')
          .padding({ left: 20 })

        // Action buttons
        Column({ space: 10 }) {
          // Order food button
          Button('Order Food', { type: ButtonType.Normal })
            .width('90%')
            .height(55)
            .backgroundColor($r('app.color.primary_color'))
            .fontColor(Color.White)
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .onClick(() => this.onMenuClick())

          Row({ space: 10 }) {
            // View cart button
            Button('View Cart', { type: ButtonType.Normal })
              .width('50%')
              .height(50)
              .backgroundColor($r('app.color.secondary_color'))
              .fontColor(Color.White)
              .fontSize(14)
              .onClick(() => this.onCartClick())

            // Order history button
            Button('Order History', { type: ButtonType.Normal })
              .width('50%')
              .height(50)
              .backgroundColor($r('app.color.secondary_color'))
              .fontColor(Color.White)
              .fontSize(14)
              .onClick(() => this.onOrderHistoryClick())
          }
          .width('90%')

          // Admin panel (only for admins)
          if (this.isAdmin) {
            Button('Admin Panel', { type: ButtonType.Normal })
              .width('90%')
              .height(50)
              .backgroundColor($r('app.color.warning_color'))
              .fontColor(Color.White)
              .fontSize(14)
              .onClick(() => this.onAdminClick())
          }
        }
        .width('100%')
        .alignItems(HorizontalAlign.Center)
      }
      .width('100%')
      .margin({ top: 20 })

      // Spacer
      Blank()
        .layoutWeight(1)

      // Bottom logout button
      Button('Logout', { type: ButtonType.Normal })
        .width('90%')
        .height(45)
        .backgroundColor($r('app.color.error_color'))
        .fontColor(Color.White)
        .margin({ bottom: 30 })
        .onClick(() => this.onLogoutClick())
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.background_color'))

    // Loading overlay
    if (this.isLoading) {
      Column() {
        LoadingProgress()
          .color($r('app.color.primary_color'))
          .width(50)
          .height(50)

        Text('Loading...')
          .fontSize(14)
          .fontColor($r('app.color.text_secondary'))
          .margin({ top: 10 })
      }
      .width('100%')
      .height('100%')
      .justifyContent(FlexAlign.Center)
      .alignItems(HorizontalAlign.Center)
      .backgroundColor(Color.Black.opacity(0.2))
    }
  }
}
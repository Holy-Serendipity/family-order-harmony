import { MenuService } from '../service/MenuService';
import { OrderService } from '../service/OrderService';
import { AuthService } from '../service/AuthService';
import { MenuItem } from '../model/MenuItem';

@Entry
@Component
struct MenuPage {
  @State private menuItems: MenuItem[] = [];
  @State private filteredItems: MenuItem[] = [];
  @State private categories: string[] = [];
  @State private selectedCategory: string = 'all';
  @State private searchQuery: string = '';
  @State private isLoading: boolean = true;
  @State private cartItemCount: number = 0;

  aboutToAppear() {
    this.loadMenu();
    this.updateCartCount();
  }

  async loadMenu() {
    this.isLoading = true;

    try {
      const user = AuthService.getCurrentUser();
      if (!user || !user.familyId) {
        console.error('User not authenticated or no family');
        return;
      }

      this.menuItems = await MenuService.getMenuForFamily(user.familyId);
      this.categories = ['all', ...MenuService.getCategories()];
      this.filterMenu();
    } catch (error) {
      console.error('Failed to load menu:', error);
    } finally {
      this.isLoading = false;
    }
  }

  async updateCartCount() {
    try {
      const user = AuthService.getCurrentUser();
      if (!user || !user.familyId) {
        return;
      }

      const cart = await OrderService.getCart(user.userId, user.familyId);
      this.cartItemCount = cart.getItemCount();
    } catch (error) {
      console.error('Failed to update cart count:', error);
    }
  }

  filterMenu() {
    let filtered = this.menuItems;

    // Filter by category
    if (this.selectedCategory !== 'all') {
      filtered = filtered.filter(item => item.category === this.selectedCategory);
    }

    // Filter by search query
    if (this.searchQuery.trim()) {
      const query = this.searchQuery.toLowerCase();
      filtered = filtered.filter(item =>
        item.name.toLowerCase().includes(query) ||
        item.description.toLowerCase().includes(query)
      );
    }

    this.filteredItems = filtered;
  }

  onCategorySelect(category: string) {
    this.selectedCategory = category;
    this.filterMenu();
  }

  onSearchChange(value: string) {
    this.searchQuery = value;
    this.filterMenu();
  }

  async onAddToCart(item: MenuItem) {
    try {
      const user = AuthService.getCurrentUser();
      if (!user || !user.familyId) {
        console.error('User not authenticated');
        return;
      }

      const cart = await OrderService.getCart(user.userId, user.familyId);
      cart.addItem(item, 1);
      await OrderService.saveCart(cart);

      // Update cart count
      this.cartItemCount = cart.getItemCount();

      // Show success feedback
      console.log('Added to cart:', item.name);
    } catch (error) {
      console.error('Failed to add to cart:', error);
    }
  }

  onCartClick() {
    // router.pushUrl({ url: 'pages/CartPage' });
    console.log('Navigate to Cart');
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

        Text($r('app.string.menu_title'))
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
          .layoutWeight(1)

        // Cart icon with badge
        Stack() {
          Button($r('app.media.ic_cart'), { type: ButtonType.Circle })
            .width(40)
            .height(40)
            .backgroundColor(Color.TRANSPARENT)
            .onClick(() => this.onCartClick())

          if (this.cartItemCount > 0) {
            Text(this.cartItemCount.toString())
              .fontSize(10)
              .fontColor(Color.White)
              .backgroundColor($r('app.color.error_color'))
              .padding({ left: 6, right: 6, top: 2, bottom: 2 })
              .borderRadius(10)
              .position({ x: '70%', y: '0%' })
          }
        }
      }
      .width('100%')
      .padding({ top: 20, left: 15, right: 15 })

      // Search bar
      Row({ space: 10 }) {
        TextInput({ placeholder: 'Search menu items...' })
          .layoutWeight(1)
          .height(45)
          .backgroundColor(Color.White)
          .borderRadius(8)
          .padding({ left: 15, right: 15 })
          .onChange((value: string) => this.onSearchChange(value))

        Button($r('app.media.ic_search'), { type: ButtonType.Circle })
          .width(45)
          .height(45)
          .backgroundColor($r('app.color.primary_color'))
      }
      .width('100%')
      .padding({ top: 15, left: 15, right: 15 })

      // Category tabs
      Scroll(.horizontal) {
        Row({ space: 10 }) {
          ForEach(this.categories, (category: string) => {
            Button(category === 'all' ? 'All' : this.formatCategory(category), {
              type: ButtonType.Capsule
            })
              .padding({ left: 20, right: 20 })
              .height(40)
              .backgroundColor(
                this.selectedCategory === category
                  ? $r('app.color.primary_color')
                  : $r('app.color.card_background')
              )
              .fontColor(
                this.selectedCategory === category
                  ? Color.White
                  : $r('app.color.text_primary')
              )
              .onClick(() => this.onCategorySelect(category))
          })
        }
        .padding({ left: 15, right: 15 })
      }
      .margin({ top: 15 })
      .width('100%')

      // Menu items list
      if (this.isLoading) {
        Column() {
          LoadingProgress()
            .color($r('app.color.primary_color'))
            .width(50)
            .height(50)

          Text('Loading menu...')
            .fontSize(14)
            .fontColor($r('app.color.text_secondary'))
            .margin({ top: 10 })
        }
        .width('100%')
        .height('60%')
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)
      } else if (this.filteredItems.length === 0) {
        Column() {
          Image($r('app.media.ic_empty_menu'))
            .width(100)
            .height(100)
            .margin({ bottom: 20 })

          Text('No menu items found')
            .fontSize(16)
            .fontColor($r('app.color.text_secondary'))
            .margin({ bottom: 10 })

          if (this.searchQuery || this.selectedCategory !== 'all') {
            Button('Clear Filters', { type: ButtonType.Normal })
              .width(120)
              .height(40)
              .onClick(() => {
                this.searchQuery = '';
                this.selectedCategory = 'all';
                this.filterMenu();
              })
          }
        }
        .width('100%')
        .height('60%')
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)
      } else {
        List({ space: 15 }) {
          ForEach(this.filteredItems, (item: MenuItem) => {
            ListItem() {
              this.menuItemCard(item)
            }
          })
        }
        .width('100%')
        .layoutWeight(1)
        .padding({ top: 15, left: 15, right: 15, bottom: 20 })
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.background_color'))
  }

  @Builder
  menuItemCard(item: MenuItem) {
    Column({ space: 12 }) {
      // Item image and info row
      Row({ space: 15 }) {
        // Image placeholder
        Column()
          .width(80)
          .height(80)
          .backgroundColor($r('app.color.secondary_color').opacity(0.2))
          .borderRadius(8)
          .justifyContent(FlexAlign.Center)
          .alignItems(HorizontalAlign.Center)

        Column({ space: 5 }) {
          Row({ space: 10 }) {
            Text(item.name)
              .fontSize(18)
              .fontWeight(FontWeight.Medium)
              .fontColor($r('app.color.text_primary'))
              .layoutWeight(1)

            Text(`$${item.price.toFixed(2)}`)
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.primary_color'))
          }
          .width('100%')

          Text(item.description)
            .fontSize(14)
            .fontColor($r('app.color.text_secondary'))
            .maxLines(2)
            .textOverflow({ overflow: TextOverflow.Ellipsis })

          // Category and availability
          Row({ space: 10 }) {
            Text(this.formatCategory(item.category))
              .fontSize(12)
              .fontColor($r('app.color.secondary_color'))
              .backgroundColor($r('app.color.secondary_color').opacity(0.1))
              .padding({ left: 8, right: 8, top: 4, bottom: 4 })
              .borderRadius(4)

            if (!item.available) {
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

      // Add to cart button
      Button(item.available ? 'Add to Cart' : 'Currently Unavailable', {
        type: ButtonType.Normal
      })
        .width('100%')
        .height(40)
        .backgroundColor(
          item.available
            ? $r('app.color.primary_color')
            : $r('app.color.secondary_color')
        )
        .fontColor(Color.White)
        .enabled(item.available)
        .onClick(() => this.onAddToCart(item))
    }
    .padding(15)
    .backgroundColor($r('app.color.card_background'))
    .borderRadius(12)
    .width('100%')
  }

  formatCategory(category: string): string {
    const map: Record<string, string> = {
      'main': 'Main Course',
      'side': 'Side Dish',
      'drink': 'Drink',
      'dessert': 'Dessert'
    };
    return map[category] || category;
  }
}
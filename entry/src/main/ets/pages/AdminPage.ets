import { MenuService } from '../service/MenuService';
import { AuthService } from '../service/AuthService';
import { MenuItem } from '../model/MenuItem';

@Entry
@Component
struct AdminPage {
  @State private menuItems: MenuItem[] = [];
  @State private isLoading: boolean = true;
  @State private showAddDialog: boolean = false;
  @State private editingItem: MenuItem | null = null;
  @State private newItemName: string = '';
  @State private newItemDescription: string = '';
  @State private newItemPrice: string = '';
  @State private newItemCategory: string = 'main';
  @State private newItemAvailable: boolean = true;

  aboutToAppear() {
    this.loadMenuItems();
  }

  async loadMenuItems() {
    this.isLoading = true;

    try {
      const user = AuthService.getCurrentUser();
      if (!user || !user.familyId) {
        console.error('User not authenticated');
        return;
      }

      this.menuItems = await MenuService.getMenuForFamily(user.familyId);
    } catch (error) {
      console.error('Failed to load menu items:', error);
    } finally {
      this.isLoading = false;
    }
  }

  async onAddItem() {
    if (!this.validateForm()) {
      return;
    }

    try {
      const user = AuthService.getCurrentUser();
      if (!user || !user.familyId) {
        throw new Error('User not authenticated');
      }

      const price = parseFloat(this.newItemPrice);
      if (isNaN(price) || price <= 0) {
        throw new Error('Invalid price');
      }

      const newItem = MenuItem.createNew(
        this.newItemName,
        this.newItemDescription,
        price,
        this.newItemCategory as any,
        user.familyId,
        user.userId
      );

      newItem.available = this.newItemAvailable;

      const success = await MenuService.addMenuItem(newItem);
      if (success) {
        console.log('Menu item added:', newItem.name);
        this.resetForm();
        this.showAddDialog = false;
        await this.loadMenuItems();
      }
    } catch (error) {
      console.error('Failed to add menu item:', error);
    }
  }

  async onEditItem(item: MenuItem) {
    this.editingItem = item;
    this.newItemName = item.name;
    this.newItemDescription = item.description;
    this.newItemPrice = item.price.toString();
    this.newItemCategory = item.category;
    this.newItemAvailable = item.available;
    this.showAddDialog = true;
  }

  async onUpdateItem() {
    if (!this.editingItem || !this.validateForm()) {
      return;
    }

    try {
      const price = parseFloat(this.newItemPrice);
      if (isNaN(price) || price <= 0) {
        throw new Error('Invalid price');
      }

      this.editingItem.name = this.newItemName;
      this.editingItem.description = this.newItemDescription;
      this.editingItem.price = price;
      this.editingItem.category = this.newItemCategory as any;
      this.editingItem.available = this.newItemAvailable;
      this.editingItem.updatedAt = Date.now();

      const success = await MenuService.updateMenuItem(this.editingItem);
      if (success) {
        console.log('Menu item updated:', this.editingItem.name);
        this.resetForm();
        this.showAddDialog = false;
        this.editingItem = null;
        await this.loadMenuItems();
      }
    } catch (error) {
      console.error('Failed to update menu item:', error);
    }
  }

  async onDeleteItem(itemId: string) {
    // Confirm before deleting
    console.log('Deleting menu item:', itemId);

    const success = await MenuService.deleteMenuItem(itemId);
    if (success) {
      console.log('Menu item deleted');
      await this.loadMenuItems();
    }
  }

  async onToggleAvailability(item: MenuItem) {
    item.setAvailability(!item.available);
    const success = await MenuService.updateMenuItem(item);
    if (success) {
      console.log('Availability updated:', item.name, item.available);
      await this.loadMenuItems();
    }
  }

  validateForm(): boolean {
    if (!this.newItemName.trim()) {
      console.error('Name is required');
      return false;
    }
    if (!this.newItemDescription.trim()) {
      console.error('Description is required');
      return false;
    }
    if (!this.newItemPrice.trim()) {
      console.error('Price is required');
      return false;
    }
    const price = parseFloat(this.newItemPrice);
    if (isNaN(price) || price <= 0) {
      console.error('Price must be a positive number');
      return false;
    }
    return true;
  }

  resetForm() {
    this.newItemName = '';
    this.newItemDescription = '';
    this.newItemPrice = '';
    this.newItemCategory = 'main';
    this.newItemAvailable = true;
    this.editingItem = null;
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

        Text('Menu Management')
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
          .layoutWeight(1)

        // Add button
        Button('Add Item', { type: ButtonType.Normal })
          .height(35)
          .backgroundColor($r('app.color.primary_color'))
          .fontColor(Color.White)
          .onClick(() => {
            this.resetForm();
            this.showAddDialog = true;
          })
      }
      .width('100%')
      .padding({ top: 20, left: 15, right: 15 })

      // Menu items list
      if (this.isLoading) {
        Column() {
          LoadingProgress()
            .color($r('app.color.primary_color'))
            .width(50)
            .height(50)

          Text('Loading menu items...')
            .fontSize(14)
            .fontColor($r('app.color.text_secondary'))
            .margin({ top: 10 })
        }
        .width('100%')
        .height('60%')
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)
      } else if (this.menuItems.length === 0) {
        Column() {
          Image($r('app.media.ic_empty_menu'))
            .width(150)
            .height(150)
            .margin({ bottom: 20 })

          Text('No menu items yet')
            .fontSize(18)
            .fontColor($r('app.color.text_secondary'))
            .margin({ bottom: 10 })

          Text('Add your first menu item to get started')
            .fontSize(14)
            .fontColor($r('app.color.text_secondary').opacity(0.7))

          Button('Add Item', { type: ButtonType.Normal })
            .width(150)
            .height(45)
            .backgroundColor($r('app.color.primary_color'))
            .fontColor(Color.White)
            .margin({ top: 30 })
            .onClick(() => {
              this.resetForm();
              this.showAddDialog = true;
            })
        }
        .width('100%')
        .height('60%')
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)
      } else {
        List({ space: 15 }) {
          ForEach(this.menuItems, (item: MenuItem) => {
            ListItem() {
              this.menuItemCard(item)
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

    // Add/Edit dialog
    .bindSheet(
      $raw(this.showAddDialog),
      this.addEditDialog(),
      {
        height: 500,
        showClose: true,
        dragBar: true
      }
    )
  }

  @Builder
  menuItemCard(item: MenuItem) {
    Column({ space: 12 }) {
      Row({ space: 15 }) {
        Column({ space: 5 }) {
          Row({ space: 10 }) {
            Text(item.name)
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .fontColor($r('app.color.text_primary'))
              .layoutWeight(1)

            Text(`$${item.price.toFixed(2)}`)
              .fontSize(14)
              .fontColor($r('app.color.primary_color'))
          }

          Text(item.description)
            .fontSize(14)
            .fontColor($r('app.color.text_secondary'))
            .maxLines(2)
            .textOverflow({ overflow: TextOverflow.Ellipsis })

          Row({ space: 10 }) {
            Text(this.formatCategory(item.category))
              .fontSize(12)
              .fontColor($r('app.color.secondary_color'))
              .backgroundColor($r('app.color.secondary_color').opacity(0.1))
              .padding({ left: 8, right: 8, top: 4, bottom: 4 })
              .borderRadius(4)

            Text(item.available ? 'Available' : 'Unavailable')
              .fontSize(12)
              .fontColor(
                item.available
                  ? $r('app.color.success_color')
                  : $r('app.color.error_color')
              )
              .backgroundColor(
                item.available
                  ? $r('app.color.success_color').opacity(0.1)
                  : $r('app.color.error_color').opacity(0.1)
              )
              .padding({ left: 8, right: 8, top: 4, bottom: 4 })
              .borderRadius(4)
          }
          .margin({ top: 5 })
        }
        .layoutWeight(1)

        // Action buttons
        Column({ space: 5 }) {
          Button('Edit', { type: ButtonType.Normal })
            .width(70)
            .height(30)
            .backgroundColor($r('app.color.primary_color').opacity(0.1))
            .fontColor($r('app.color.primary_color'))
            .fontSize(12)
            .onClick(() => this.onEditItem(item))

          Button(item.available ? 'Disable' : 'Enable', { type: ButtonType.Normal })
            .width(70)
            .height(30)
            .backgroundColor(
              item.available
                ? $r('app.color.warning_color').opacity(0.1)
                : $r('app.color.success_color').opacity(0.1)
            )
            .fontColor(
              item.available
                ? $r('app.color.warning_color')
                : $r('app.color.success_color')
            )
            .fontSize(12)
            .onClick(() => this.onToggleAvailability(item))

          Button('Delete', { type: ButtonType.Normal })
            .width(70)
            .height(30)
            .backgroundColor($r('app.color.error_color').opacity(0.1))
            .fontColor($r('app.color.error_color'))
            .fontSize(12)
            .onClick(() => this.onDeleteItem(item.itemId))
        }
      }
    }
    .padding(15)
    .backgroundColor($r('app.color.card_background'))
    .borderRadius(12)
    .width('100%')
  }

  @Builder
  addEditDialog() {
    Column({ space: 20 }) {
      Text(this.editingItem ? 'Edit Menu Item' : 'Add Menu Item')
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
        .width('100%')
        .textAlign(TextAlign.Center)

      Divider()
        .strokeWidth(1)
        .color($r('app.color.secondary_color'))

      Scroll() {
        Column({ space: 15 }) {
          // Name
          Column({ space: 8 }) {
            Text('Name *')
              .fontSize(14)
              .fontColor($r('app.color.text_primary'))
              .width('100%')

            TextInput({ placeholder: 'Enter item name' })
              .width('100%')
              .height(45)
              .backgroundColor(Color.White)
              .borderRadius(8)
              .padding(10)
              .value(this.newItemName)
              .onChange((value: string) => {
                this.newItemName = value;
              })
          }

          // Description
          Column({ space: 8 }) {
            Text('Description *')
              .fontSize(14)
              .fontColor($r('app.color.text_primary'))
              .width('100%')

            TextInput({ placeholder: 'Enter item description' })
              .width('100%')
              .height(80)
              .backgroundColor(Color.White)
              .borderRadius(8)
              .padding(10)
              .value(this.newItemDescription)
              .onChange((value: string) => {
                this.newItemDescription = value;
              })
          }

          // Price
          Column({ space: 8 }) {
            Text('Price *')
              .fontSize(14)
              .fontColor($r('app.color.text_primary'))
              .width('100%')

            TextInput({ placeholder: 'Enter price (e.g., 12.99)' })
              .width('100%')
              .height(45)
              .backgroundColor(Color.White)
              .borderRadius(8)
              .padding(10)
              .inputType(InputType.Number)
              .value(this.newItemPrice)
              .onChange((value: string) => {
                this.newItemPrice = value;
              })
          }

          // Category
          Column({ space: 8 }) {
            Text('Category *')
              .fontSize(14)
              .fontColor($r('app.color.text_primary'))
              .width('100%')

            Row({ space: 10 }) {
              ForEach(['main', 'side', 'drink', 'dessert'], (category: string) => {
                Button(this.formatCategory(category), { type: ButtonType.Capsule })
                  .padding({ left: 15, right: 15 })
                  .height(40)
                  .backgroundColor(
                    this.newItemCategory === category
                      ? $r('app.color.primary_color')
                      : $r('app.color.card_background')
                  )
                  .fontColor(
                    this.newItemCategory === category
                      ? Color.White
                      : $r('app.color.text_primary')
                  )
                  .onClick(() => {
                    this.newItemCategory = category;
                  })
              })
            }
            .wrap(true)
          }

          // Availability
          Row({ space: 15 }) {
            Text('Available')
              .fontSize(14)
              .fontColor($r('app.color.text_primary'))
              .layoutWeight(1)

            Toggle({ type: ToggleType.Switch })
              .isOn(this.newItemAvailable)
              .onChange((value: boolean) => {
                this.newItemAvailable = value;
              })
          }
          .width('100%')
          .padding({ top: 10 })
        }
        .padding({ left: 5, right: 5 })
      }
      .layoutWeight(1)

      // Buttons
      Row({ space: 15 }) {
        Button('Cancel', { type: ButtonType.Normal })
          .width('50%')
          .height(45)
          .backgroundColor($r('app.color.secondary_color').opacity(0.1))
          .fontColor($r('app.color.text_primary'))
          .onClick(() => {
            this.showAddDialog = false;
            this.resetForm();
          })

        Button(this.editingItem ? 'Update Item' : 'Add Item', { type: ButtonType.Normal })
          .width('50%')
          .height(45)
          .backgroundColor($r('app.color.primary_color'))
          .fontColor(Color.White)
          .onClick(() => {
            if (this.editingItem) {
              this.onUpdateItem();
            } else {
              this.onAddItem();
            }
          })
      }
      .width('100%')
    }
    .width('100%')
    .height('100%')
    .padding(20)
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
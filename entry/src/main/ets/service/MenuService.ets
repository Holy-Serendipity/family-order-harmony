import { MenuItem } from '../model/MenuItem';

export class MenuService {
  private static cachedMenu: MenuItem[] = [];
  private static lastCacheUpdate: number = 0;
  private static readonly CACHE_DURATION = 5 * 60 * 1000; // 5 minutes

  // Get menu items for a family
  static async getMenuForFamily(familyId: string): Promise<MenuItem[]> {
    try {
      // Check cache first
      if (this.shouldUseCache()) {
        console.log('Returning cached menu');
        return this.cachedMenu.filter(item => item.familyId === familyId);
      }

      // Fetch from Cloud DB
      console.log('Fetching menu from Cloud DB for family:', familyId);

      // Mock data for development
      const mockMenu: MenuItem[] = [
        MenuItem.createNew('Grilled Chicken', 'Juicy grilled chicken with herbs', 12.99, 'main', familyId, 'admin_user_123'),
        MenuItem.createNew('Caesar Salad', 'Fresh romaine lettuce with Caesar dressing', 8.99, 'side', familyId, 'admin_user_123'),
        MenuItem.createNew('Orange Juice', 'Freshly squeezed orange juice', 3.99, 'drink', familyId, 'admin_user_123'),
        MenuItem.createNew('Chocolate Cake', 'Rich chocolate cake with icing', 6.99, 'dessert', familyId, 'admin_user_123'),
        MenuItem.createNew('Vegetable Pizza', 'Mixed vegetable pizza', 14.99, 'main', familyId, 'admin_user_123')
      ];

      // Update cache
      this.cachedMenu = mockMenu;
      this.lastCacheUpdate = Date.now();

      return mockMenu;
    } catch (error) {
      console.error('Failed to get menu:', error);
      return [];
    }
  }

  // Add new menu item
  static async addMenuItem(menuItem: MenuItem): Promise<boolean> {
    try {
      console.log('Adding menu item:', menuItem.name);

      // Save to Cloud DB
      // await agconnect.cloud().db.collection('menus').add(menuItem.toDBObject());

      // Update cache
      this.cachedMenu.push(menuItem);
      this.lastCacheUpdate = Date.now();

      return true;
    } catch (error) {
      console.error('Failed to add menu item:', error);
      return false;
    }
  }

  // Update menu item
  static async updateMenuItem(updatedItem: MenuItem): Promise<boolean> {
    try {
      console.log('Updating menu item:', updatedItem.itemId);

      // Update in Cloud DB
      // await agconnect.cloud().db.collection('menus').doc(updatedItem.itemId).update(updatedItem.toDBObject());

      // Update cache
      const index = this.cachedMenu.findIndex(item => item.itemId === updatedItem.itemId);
      if (index > -1) {
        this.cachedMenu[index] = updatedItem;
        this.lastCacheUpdate = Date.now();
      }

      return true;
    } catch (error) {
      console.error('Failed to update menu item:', error);
      return false;
    }
  }

  // Delete menu item
  static async deleteMenuItem(itemId: string): Promise<boolean> {
    try {
      console.log('Deleting menu item:', itemId);

      // Delete from Cloud DB
      // await agconnect.cloud().db.collection('menus').doc(itemId).delete();

      // Update cache
      this.cachedMenu = this.cachedMenu.filter(item => item.itemId !== itemId);
      this.lastCacheUpdate = Date.now();

      return true;
    } catch (error) {
      console.error('Failed to delete menu item:', error);
      return false;
    }
  }

  // Search menu items
  static async searchMenu(familyId: string, query: string): Promise<MenuItem[]> {
    const menu = await this.getMenuForFamily(familyId);
    const lowerQuery = query.toLowerCase();

    return menu.filter(item =>
      item.name.toLowerCase().includes(lowerQuery) ||
      item.description.toLowerCase().includes(lowerQuery) ||
      item.category.toLowerCase().includes(lowerQuery)
    );
  }

  // Get menu item by ID
  static async getMenuItemById(itemId: string): Promise<MenuItem | null> {
    // Check cache first
    const cachedItem = this.cachedMenu.find(item => item.itemId === itemId);
    if (cachedItem) {
      return cachedItem;
    }

    // Fetch from Cloud DB
    try {
      // const doc = await agconnect.cloud().db.collection('menus').doc(itemId).get();
      // return doc.exists ? new MenuItem(doc.data()) : null;

      // Mock implementation
      return null;
    } catch (error) {
      console.error('Failed to get menu item:', error);
      return null;
    }
  }

  // Clear cache
  static clearCache(): void {
    this.cachedMenu = [];
    this.lastCacheUpdate = 0;
  }

  // Check if cache is still valid
  private static shouldUseCache(): boolean {
    return this.cachedMenu.length > 0 &&
           Date.now() - this.lastCacheUpdate < this.CACHE_DURATION;
  }

  // Get categories
  static getCategories(): string[] {
    return ['main', 'side', 'drink', 'dessert'];
  }
}
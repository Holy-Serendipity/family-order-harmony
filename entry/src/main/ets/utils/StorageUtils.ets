/**
 * Local storage utilities for HarmonyOS app
 * Uses @ohos/data-storage for persistent storage
 */

import { preferences } from '@ohos.data.preferences';

export class StorageUtils {
  private static PREFERENCES_NAME = 'family_meal_app';
  private static instance: preferences.Preferences | null = null;

  /**
   * Initialize preferences instance
   */
  private static async getPreferences(): Promise<preferences.Preferences> {
    if (!this.instance) {
      try {
        this.instance = await preferences.getPreferences(this.PREFERENCES_NAME);
      } catch (error) {
        console.error('Failed to get preferences:', error);
        throw error;
      }
    }
    return this.instance;
  }

  /**
   * Save string value to storage
   * @param key - Storage key
   * @param value - Value to save
   */
  static async setString(key: string, value: string): Promise<void> {
    try {
      const prefs = await this.getPreferences();
      await prefs.put(key, value);
      await prefs.flush();
    } catch (error) {
      console.error(`Failed to save string for key ${key}:`, error);
    }
  }

  /**
   * Get string value from storage
   * @param key - Storage key
   * @param defaultValue - Default value if key doesn't exist
   * @returns Stored value or default
   */
  static async getString(key: string, defaultValue: string = ''): Promise<string> {
    try {
      const prefs = await this.getPreferences();
      const value = await prefs.get(key, defaultValue);
      return value;
    } catch (error) {
      console.error(`Failed to get string for key ${key}:`, error);
      return defaultValue;
    }
  }

  /**
   * Save number value to storage
   * @param key - Storage key
   * @param value - Value to save
   */
  static async setNumber(key: string, value: number): Promise<void> {
    await this.setString(key, value.toString());
  }

  /**
   * Get number value from storage
   * @param key - Storage key
   * @param defaultValue - Default value if key doesn't exist
   * @returns Stored value or default
   */
  static async getNumber(key: string, defaultValue: number = 0): Promise<number> {
    const value = await this.getString(key, defaultValue.toString());
    const num = parseFloat(value);
    return isNaN(num) ? defaultValue : num;
  }

  /**
   * Save boolean value to storage
   * @param key - Storage key
   * @param value - Value to save
   */
  static async setBoolean(key: string, value: boolean): Promise<void> {
    await this.setString(key, value ? 'true' : 'false');
  }

  /**
   * Get boolean value from storage
   * @param key - Storage key
   * @param defaultValue - Default value if key doesn't exist
   * @returns Stored value or default
   */
  static async getBoolean(key: string, defaultValue: boolean = false): Promise<boolean> {
    const value = await this.getString(key, defaultValue.toString());
    return value === 'true';
  }

  /**
   * Save object to storage (as JSON string)
   * @param key - Storage key
   * @param value - Object to save
   */
  static async setObject(key: string, value: object): Promise<void> {
    try {
      const json = JSON.stringify(value);
      await this.setString(key, json);
    } catch (error) {
      console.error(`Failed to save object for key ${key}:`, error);
    }
  }

  /**
   * Get object from storage
   * @param key - Storage key
   * @param defaultValue - Default value if key doesn't exist
   * @returns Parsed object or default
   */
  static async getObject<T>(key: string, defaultValue: T): Promise<T> {
    try {
      const json = await this.getString(key, '');
      if (!json) return defaultValue;
      return JSON.parse(json) as T;
    } catch (error) {
      console.error(`Failed to get object for key ${key}:`, error);
      return defaultValue;
    }
  }

  /**
   * Check if key exists in storage
   * @param key - Storage key
   * @returns True if key exists
   */
  static async hasKey(key: string): Promise<boolean> {
    try {
      const prefs = await this.getPreferences();
      const value = await prefs.get(key, '');
      return value !== '';
    } catch (error) {
      console.error(`Failed to check key ${key}:`, error);
      return false;
    }
  }

  /**
   * Delete key from storage
   * @param key - Storage key to delete
   */
  static async delete(key: string): Promise<void> {
    try {
      const prefs = await this.getPreferences();
      await prefs.delete(key);
      await prefs.flush();
    } catch (error) {
      console.error(`Failed to delete key ${key}:`, error);
    }
  }

  /**
   * Clear all stored data
   */
  static async clear(): Promise<void> {
    try {
      const prefs = await this.getPreferences();
      await prefs.clear();
      await prefs.flush();
    } catch (error) {
      console.error('Failed to clear storage:', error);
    }
  }

  /**
   * Get all stored keys
   * @returns Array of keys
   */
  static async getAllKeys(): Promise<string[]> {
    try {
      const prefs = await this.getPreferences();
      return await prefs.getAllKeys();
    } catch (error) {
      console.error('Failed to get all keys:', error);
      return [];
    }
  }

  /**
   * Save cart data to storage
   * @param cartData - Cart object to save
   */
  static async saveCart(cartData: object): Promise<void> {
    await this.setObject('user_cart', cartData);
  }

  /**
   * Load cart data from storage
   * @returns Cart object or empty object if not found
   */
  static async loadCart(): Promise<object> {
    return await this.getObject('user_cart', {});
  }

  /**
   * Save offline orders queue
   * @param orders - Array of offline orders
   */
  static async saveOfflineOrders(orders: object[]): Promise<void> {
    await this.setObject('offline_orders', orders);
  }

  /**
   * Load offline orders queue
   * @returns Array of offline orders or empty array
   */
  static async loadOfflineOrders(): Promise<object[]> {
    return await this.getObject('offline_orders', []);
  }

  /**
   * Save last sync timestamp
   * @param timestamp - Unix timestamp
   */
  static async saveLastSyncTime(timestamp: number): Promise<void> {
    await this.setNumber('last_sync_time', timestamp);
  }

  /**
   * Get last sync timestamp
   * @returns Last sync timestamp or 0
   */
  static async getLastSyncTime(): Promise<number> {
    return await this.getNumber('last_sync_time', 0);
  }

  /**
   * Save user preferences (theme, notifications, etc.)
   * @param preferences - User preferences object
   */
  static async saveUserPreferences(prefs: object): Promise<void> {
    await this.setObject('user_preferences', prefs);
  }

  /**
   * Load user preferences
   * @returns User preferences object or default
   */
  static async loadUserPreferences(): Promise<object> {
    const defaultPrefs = {
      theme: 'light',
      notificationsEnabled: true,
      autoSync: true,
      currency: 'USD'
    };
    return await this.getObject('user_preferences', defaultPrefs);
  }
}
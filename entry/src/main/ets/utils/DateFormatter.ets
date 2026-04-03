/**
 * Date formatting utilities for HarmonyOS app
 */

export class DateFormatter {

  /**
   * Format timestamp to readable date string
   * @param timestamp - Unix timestamp in milliseconds
   * @returns Formatted date string (e.g., "Mar 15, 2024 2:30 PM")
   */
  static formatDateTime(timestamp: number): string {
    if (!timestamp) return 'N/A';

    const date = new Date(timestamp);
    return date.toLocaleDateString('en-US', {
      month: 'short',
      day: 'numeric',
      year: 'numeric',
      hour: '2-digit',
      minute: '2-digit'
    });
  }

  /**
   * Format timestamp to relative time (e.g., "2 hours ago")
   * @param timestamp - Unix timestamp in milliseconds
   * @returns Relative time string
   */
  static formatRelativeTime(timestamp: number): string {
    if (!timestamp) return 'N/A';

    const now = Date.now();
    const diff = now - timestamp;

    const minute = 60 * 1000;
    const hour = 60 * minute;
    const day = 24 * hour;
    const week = 7 * day;

    if (diff < minute) {
      return 'Just now';
    } else if (diff < hour) {
      const minutes = Math.floor(diff / minute);
      return `${minutes} minute${minutes !== 1 ? 's' : ''} ago`;
    } else if (diff < day) {
      const hours = Math.floor(diff / hour);
      return `${hours} hour${hours !== 1 ? 's' : ''} ago`;
    } else if (diff < week) {
      const days = Math.floor(diff / day);
      return `${days} day${days !== 1 ? 's' : ''} ago`;
    } else {
      return this.formatDateTime(timestamp);
    }
  }

  /**
   * Format date for display in order history
   * @param timestamp - Unix timestamp in milliseconds
   * @returns Formatted date (e.g., "Monday, March 15")
   */
  static formatOrderDate(timestamp: number): string {
    if (!timestamp) return 'N/A';

    const date = new Date(timestamp);
    return date.toLocaleDateString('en-US', {
      weekday: 'long',
      month: 'long',
      day: 'numeric'
    });
  }

  /**
   * Format time only (e.g., "2:30 PM")
   * @param timestamp - Unix timestamp in milliseconds
   * @returns Formatted time string
   */
  static formatTime(timestamp: number): string {
    if (!timestamp) return 'N/A';

    const date = new Date(timestamp);
    return date.toLocaleTimeString('en-US', {
      hour: '2-digit',
      minute: '2-digit'
    });
  }

  /**
   * Get day of week from timestamp
   * @param timestamp - Unix timestamp in milliseconds
   * @returns Day name (e.g., "Monday")
   */
  static getDayOfWeek(timestamp: number): string {
    if (!timestamp) return 'N/A';

    const date = new Date(timestamp);
    return date.toLocaleDateString('en-US', { weekday: 'long' });
  }

  /**
   * Check if a timestamp is today
   * @param timestamp - Unix timestamp in milliseconds
   * @returns True if timestamp is today
   */
  static isToday(timestamp: number): boolean {
    if (!timestamp) return false;

    const today = new Date();
    const date = new Date(timestamp);

    return today.getDate() === date.getDate() &&
           today.getMonth() === date.getMonth() &&
           today.getFullYear() === date.getFullYear();
  }

  /**
   * Check if a timestamp is yesterday
   * @param timestamp - Unix timestamp in milliseconds
   * @returns True if timestamp is yesterday
   */
  static isYesterday(timestamp: number): boolean {
    if (!timestamp) return false;

    const yesterday = new Date(Date.now() - 24 * 60 * 60 * 1000);
    const date = new Date(timestamp);

    return yesterday.getDate() === date.getDate() &&
           yesterday.getMonth() === date.getMonth() &&
           yesterday.getFullYear() === date.getFullYear();
  }
}
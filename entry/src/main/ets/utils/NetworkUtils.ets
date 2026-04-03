/**
 * Network connectivity utilities for HarmonyOS app
 * Uses @system.network for network status monitoring
 */

import { network } from '@system.network';

export class NetworkUtils {
  private static isOnline: boolean = true;
  private static listeners: Array<(online: boolean) => void> = [];

  /**
   * Initialize network monitoring
   */
  static async initialize(): Promise<void> {
    try {
      // Get initial network state
      const netType = await network.getType();
      this.isOnline = netType !== 'none';

      // Subscribe to network changes
      network.subscribe({
        next: (data: { type: string }) => {
          const wasOnline = this.isOnline;
          this.isOnline = data.type !== 'none';

          // Notify listeners if state changed
          if (wasOnline !== this.isOnline) {
            this.notifyListeners(this.isOnline);
          }
        }
      });

      console.log('Network monitoring initialized. Online:', this.isOnline);
    } catch (error) {
      console.error('Failed to initialize network monitoring:', error);
      // Assume online by default
      this.isOnline = true;
    }
  }

  /**
   * Check if device is currently online
   * @returns True if device has network connectivity
   */
  static isConnected(): boolean {
    return this.isOnline;
  }

  /**
   * Check if device is offline
   * @returns True if device has no network connectivity
   */
  static isOffline(): boolean {
    return !this.isOnline;
  }

  /**
   * Get current network type
   * @returns Network type (wifi, cellular, none, unknown)
   */
  static async getNetworkType(): Promise<string> {
    try {
      const netType = await network.getType();
      return netType;
    } catch (error) {
      console.error('Failed to get network type:', error);
      return 'unknown';
    }
  }

  /**
   * Check if connected to WiFi
   * @returns True if connected to WiFi
   */
  static async isWifi(): Promise<boolean> {
    const type = await this.getNetworkType();
    return type === 'wifi';
  }

  /**
   * Check if connected to cellular data
   * @returns True if connected to cellular
   */
  static async isCellular(): Promise<boolean> {
    const type = await this.getNetworkType();
    return type === 'cellular';
  }

  /**
   * Add network state change listener
   * @param listener - Callback function that receives online status
   * @returns Function to remove the listener
   */
  static addListener(listener: (online: boolean) => void): () => void {
    this.listeners.push(listener);

    // Return removal function
    return () => {
      const index = this.listeners.indexOf(listener);
      if (index !== -1) {
        this.listeners.splice(index, 1);
      }
    };
  }

  /**
   * Remove all network listeners
   */
  static removeAllListeners(): void {
    this.listeners = [];
  }

  /**
   * Notify all listeners of network state change
   * @param online - Current online status
   */
  private static notifyListeners(online: boolean): void {
    console.log(`Network state changed: ${online ? 'Online' : 'Offline'}`);
    for (const listener of this.listeners) {
      try {
        listener(online);
      } catch (error) {
        console.error('Error in network listener:', error);
      }
    }
  }

  /**
   * Execute callback when network is available
   * @param callback - Function to execute when online
   * @param timeoutMs - Timeout in milliseconds (optional)
   * @returns Promise that resolves when callback completes or rejects on timeout
   */
  static async whenOnline(callback: () => Promise<void>, timeoutMs: number = 30000): Promise<void> {
    if (this.isOnline) {
      return await callback();
    }

    return new Promise((resolve, reject) => {
      let timeoutId: number | undefined;
      let listenerRemover: (() => void) | undefined;

      const cleanup = () => {
        if (timeoutId !== undefined) {
          clearTimeout(timeoutId);
        }
        if (listenerRemover) {
          listenerRemover();
        }
      };

      // Set timeout
      if (timeoutMs > 0) {
        timeoutId = setTimeout(() => {
          cleanup();
          reject(new Error('Network timeout: Could not connect within ' + timeoutMs + 'ms'));
        }, timeoutMs) as unknown as number;
      }

      // Wait for network
      listenerRemover = this.addListener((online) => {
        if (online) {
          cleanup();
          callback().then(resolve).catch(reject);
        }
      });

      // Also check immediately in case state changed before listener was added
      if (this.isOnline) {
        cleanup();
        callback().then(resolve).catch(reject);
      }
    });
  }

  /**
   * Make a network request with offline handling
   * @param requestFn - Function that makes the network request
   * @param fallbackFn - Function to call if offline (optional)
   * @returns Result of requestFn or fallbackFn
   */
  static async withOfflineSupport<T>(
    requestFn: () => Promise<T>,
    fallbackFn?: () => Promise<T>
  ): Promise<T> {
    if (this.isOnline) {
      try {
        return await requestFn();
      } catch (error) {
        console.error('Network request failed:', error);

        // Check if we're still online
        const type = await this.getNetworkType();
        this.isOnline = type !== 'none';

        if (this.isOnline) {
          // We're online but request failed - rethrow the error
          throw error;
        } else {
          // We went offline during the request
          console.log('Went offline during request, using fallback');
          if (fallbackFn) {
            return await fallbackFn();
          }
          throw new Error('Network request failed and no fallback available');
        }
      }
    } else {
      console.log('Offline - using fallback');
      if (fallbackFn) {
        return await fallbackFn();
      }
      throw new Error('Device is offline and no fallback available');
    }
  }

  /**
   * Test network connectivity by making a simple request
   * @param timeoutMs - Timeout in milliseconds
   * @returns True if network is responsive
   */
  static async testConnectivity(timeoutMs: number = 5000): Promise<boolean> {
    if (!this.isOnline) {
      return false;
    }

    try {
      // Try to make a simple HTTP request to a reliable endpoint
      const controller = new AbortController();
      const timeoutId = setTimeout(() => controller.abort(), timeoutMs);

      const response = await fetch('https://connectivitycheck.gstatic.com/generate_204', {
        method: 'HEAD',
        signal: controller.signal
      });

      clearTimeout(timeoutId);
      return response.status === 204 || response.ok;
    } catch (error) {
      console.log('Connectivity test failed:', error);
      return false;
    }
  }

  /**
   * Get network strength (for cellular connections)
   * Note: This requires additional permissions and may not be available on all devices
   * @returns Signal strength (0-4) or -1 if unavailable
   */
  static async getSignalStrength(): Promise<number> {
    try {
      // This is a placeholder - actual implementation would use appropriate HarmonyOS APIs
      const type = await this.getNetworkType();
      if (type === 'cellular') {
        // Simulated signal strength
        return 3;
      }
      return -1;
    } catch (error) {
      console.error('Failed to get signal strength:', error);
      return -1;
    }
  }

  /**
   * Estimate network speed (approximate)
   * @returns Estimated speed in Mbps or -1 if unavailable
   */
  static async estimateNetworkSpeed(): Promise<number> {
    if (!this.isOnline) {
      return 0;
    }

    try {
      const type = await this.getNetworkType();
      switch (type) {
        case 'wifi':
          return 50; // Estimated average WiFi speed
        case 'cellular':
          return 10; // Estimated average cellular speed
        default:
          return 1; // Conservative estimate for other types
      }
    } catch (error) {
      console.error('Failed to estimate network speed:', error);
      return -1;
    }
  }
}
/**
 * Cloud Function: Sync Offline Orders
 * Process pending orders from offline queue
 */

const agc = require('@hw-agconnect/cloudfunctions-server-sdk');

exports.handler = async (event, context) => {
  console.log('Syncing offline orders:', JSON.stringify(event));

  const { userId, familyId, pendingOrders } = event;

  if (!userId || !familyId || !pendingOrders || !Array.isArray(pendingOrders)) {
    return {
      success: false,
      error: 'Missing required fields'
    };
  }

  const results = [];
  const failedOrders = [];

  try {
    for (const orderData of pendingOrders) {
      try {
        console.log(`Processing pending order: ${orderData.orderId}`);

        // Validate order data
        if (!orderData.orderId || !orderData.items || orderData.items.length === 0) {
          failedOrders.push({
            orderId: orderData.orderId || 'unknown',
            error: 'Invalid order structure'
          });
          continue;
        }

        // Calculate totals
        let subtotal = 0;
        for (const item of orderData.items) {
          subtotal += (item.price || 0) * (item.quantity || 0);
        }
        const tax = subtotal * 0.1;
        const totalAmount = subtotal + tax;

        const order = {
          ...orderData,
          subtotal,
          tax,
          totalAmount,
          status: 'pending',
          orderTime: orderData.orderTime || Date.now(),
          updatedAt: Date.now(),
          syncedAt: Date.now(),
          wasOffline: true
        };

        // Save to Cloud DB
        const cloudDB = agc.cloudDB();
        const orderZone = cloudDB.getCloudDBZone('orders');
        await orderZone.upsert('Order', order);

        // Trigger notification
        const functions = agc.functions();
        await functions.call({
          name: 'sendNotification',
          data: {
            type: 'NEW_ORDER',
            familyId,
            orderId: order.orderId,
            userId,
            message: `Offline order synced: Order #${order.orderId.substring(0, 8)}`
          }
        });

        results.push({
          orderId: order.orderId,
          success: true,
          syncedAt: Date.now()
        });

        console.log(`Successfully synced order ${order.orderId}`);

      } catch (orderError) {
        console.error(`Failed to sync order ${orderData.orderId}:`, orderError);
        failedOrders.push({
          orderId: orderData.orderId || 'unknown',
          error: orderError.message
        });
      }
    }

    return {
      success: true,
      synced: results.length,
      failed: failedOrders.length,
      results,
      failedOrders
    };

  } catch (error) {
    console.error('Failed to sync offline orders:', error);
    return {
      success: false,
      error: error.message,
      synced: results.length,
      failed: failedOrders.length,
      failedOrders
    };
  }
};
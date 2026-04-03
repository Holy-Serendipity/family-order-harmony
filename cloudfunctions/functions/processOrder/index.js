/**
 * Cloud Function: Process Order
 * Validates order, calculates total, saves to Cloud DB, triggers notifications
 */

const agc = require('@hw-agconnect/cloudfunctions-server-sdk');

exports.handler = async (event, context) => {
  console.log('Processing order:', JSON.stringify(event));

  const { orderId, familyId, userId, items, specialInstructions, totalAmount } = event;

  // Validate required fields
  if (!orderId || !familyId || !userId || !items || !Array.isArray(items) || items.length === 0) {
    return {
      success: false,
      error: 'Missing required fields or empty order'
    };
  }

  // Calculate total (client should have calculated, but verify)
  let calculatedTotal = 0;
  for (const item of items) {
    if (!item.itemId || !item.name || !item.price || !item.quantity) {
      return {
        success: false,
        error: 'Invalid item structure'
      };
    }
    calculatedTotal += item.price * item.quantity;
  }

  // Add tax (10%)
  const tax = calculatedTotal * 0.1;
  const finalTotal = calculatedTotal + tax;

  // Verify total matches (allow small rounding differences)
  if (Math.abs(finalTotal - totalAmount) > 0.01) {
    console.warn(`Total mismatch: calculated ${finalTotal}, provided ${totalAmount}`);
    // Use calculated total for security
  }

  const order = {
    orderId,
    familyId,
    userId,
    items,
    specialInstructions: specialInstructions || '',
    subtotal: calculatedTotal,
    tax,
    totalAmount: finalTotal,
    status: 'pending',
    orderTime: Date.now(),
    updatedAt: Date.now()
  };

  try {
    // Save order to Cloud DB
    const cloudDB = agc.cloudDB();
    const orderZone = cloudDB.getCloudDBZone('orders');
    await orderZone.upsert('Order', order);

    console.log(`Order ${orderId} saved to Cloud DB`);

    // Trigger notification to family admins
    const functions = agc.functions();
    await functions.call({
      name: 'sendNotification',
      data: {
        type: 'NEW_ORDER',
        familyId,
        orderId,
        userId,
        message: `New order placed by user ${userId}`
      }
    });

    return {
      success: true,
      orderId,
      totalAmount: finalTotal,
      status: 'pending'
    };
  } catch (error) {
    console.error('Failed to process order:', error);
    return {
      success: false,
      error: error.message
    };
  }
};
/**
 * Cloud Function: Send Notification
 * Sends push notifications to family members via Push Kit
 */

const agc = require('@hw-agconnect/cloudfunctions-server-sdk');

exports.handler = async (event, context) => {
  console.log('Sending notification:', JSON.stringify(event));

  const { type, familyId, orderId, userId, message, targetUserIds } = event;

  if (!type || !familyId) {
    return {
      success: false,
      error: 'Missing required fields'
    };
  }

  try {
    const push = agc.push();

    // Determine notification content based on type
    let title = 'Family Meal Order';
    let body = message || 'New update from your family meal app';

    switch (type) {
      case 'NEW_ORDER':
        title = '📦 New Order Placed';
        body = `A family member has placed a new order. Order #${orderId?.substring(0, 8) || ''}`;
        break;
      case 'ORDER_STATUS_UPDATE':
        title = '🔄 Order Status Updated';
        body = `Your order status has been updated. Order #${orderId?.substring(0, 8) || ''}`;
        break;
      case 'FAMILY_ANNOUNCEMENT':
        title = '📢 Family Announcement';
        body = message;
        break;
      case 'MENU_UPDATE':
        title = '📋 Menu Updated';
        body = 'The family menu has been updated by an admin';
        break;
    }

    // Get device tokens for family members
    const cloudDB = agc.cloudDB();
    const userZone = cloudDB.getCloudDBZone('users');

    let queryUsers;
    if (targetUserIds && Array.isArray(targetUserIds)) {
      // Send to specific users
      queryUsers = targetUserIds;
    } else {
      // Send to all family members (except the sender if applicable)
      const users = await userZone.query('User', {
        where: { familyId },
        limit: 100
      });
      queryUsers = users.map(u => u.userId);
      if (userId) {
        // Exclude the user who triggered the notification
        queryUsers = queryUsers.filter(id => id !== userId);
      }
    }

    if (queryUsers.length === 0) {
      console.log('No users to notify');
      return { success: true, sent: 0 };
    }

    // Get device tokens for these users
    const tokens = [];
    for (const uid of queryUsers) {
      const user = await userZone.query('User', {
        where: { userId: uid },
        limit: 1
      });
      if (user.length > 0 && user[0].deviceToken) {
        tokens.push(user[0].deviceToken);
      }
    }

    if (tokens.length === 0) {
      console.log('No device tokens found for users');
      return { success: true, sent: 0 };
    }

    // Send push notification
    const notification = {
      title,
      body,
      tokens,
      data: {
        type,
        familyId,
        orderId: orderId || '',
        userId: userId || '',
        timestamp: Date.now().toString()
      }
    };

    const result = await push.send(notification);
    console.log(`Notification sent to ${tokens.length} devices:`, result);

    return {
      success: true,
      sent: tokens.length,
      notificationId: result.messageId
    };
  } catch (error) {
    console.error('Failed to send notification:', error);
    return {
      success: false,
      error: error.message
    };
  }
};
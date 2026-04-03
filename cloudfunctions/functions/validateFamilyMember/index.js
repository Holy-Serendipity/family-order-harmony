/**
 * Cloud Function: Validate Family Member
 * Check if user belongs to any family group
 */

const agc = require('@hw-agconnect/cloudfunctions-server-sdk');

exports.handler = async (event, context) => {
  console.log('Validating family member:', JSON.stringify(event));

  const { userId, familyId, inviteCode } = event;

  if (!userId) {
    return {
      isValid: false,
      error: 'Missing userId'
    };
  }

  try {
    const cloudDB = agc.cloudDB();
    const userZone = cloudDB.getCloudDBZone('users');
    const familyZone = cloudDB.getCloudDBZone('families');

    // Check if user exists and has a familyId
    const users = await userZone.query('User', {
      where: { userId },
      limit: 1
    });

    if (users.length === 0) {
      return {
        isValid: false,
        error: 'User not found'
      };
    }

    const user = users[0];

    // If familyId is provided, check if user belongs to that specific family
    if (familyId) {
      if (user.familyId === familyId) {
        return {
          isValid: true,
          user,
          familyId,
          role: user.role
        };
      } else {
        return {
          isValid: false,
          error: 'User does not belong to this family'
        };
      }
    }

    // If inviteCode is provided, validate against family invite code
    if (inviteCode) {
      const families = await familyZone.query('Family', {
        where: { inviteCode },
        limit: 1
      });

      if (families.length === 0) {
        return {
          isValid: false,
          error: 'Invalid invite code'
        };
      }

      const family = families[0];

      // Check if user is already a member of this family
      if (user.familyId === family.familyId) {
        return {
          isValid: true,
          user,
          familyId: family.familyId,
          role: user.role,
          familyName: family.familyName
        };
      }

      // User can join this family (validation passes)
      return {
        isValid: true,
        canJoin: true,
        familyId: family.familyId,
        familyName: family.familyName,
        adminId: family.adminId
      };
    }

    // Just check if user has any family
    if (user.familyId) {
      // Get family info
      const families = await familyZone.query('Family', {
        where: { familyId: user.familyId },
        limit: 1
      });

      const family = families.length > 0 ? families[0] : null;

      return {
        isValid: true,
        user,
        familyId: user.familyId,
        role: user.role,
        family: family
      };
    } else {
      return {
        isValid: false,
        error: 'User does not belong to any family'
      };
    }
  } catch (error) {
    console.error('Failed to validate family member:', error);
    return {
      isValid: false,
      error: error.message
    };
  }
};
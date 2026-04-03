import { Family } from '../model/Family';
import { User } from '../model/User';
import { AuthService } from './AuthService';

export class FamilyService {
  private static currentFamily: Family | null = null;

  // Create a new family
  static async createFamily(familyName: string, adminUser: User): Promise<Family | null> {
    try {
      const family = new Family({
        familyId: `family_${Date.now()}_${Math.random().toString(36).substr(2, 9)}`,
        familyName,
        adminUserId: adminUser.userId,
        memberIds: [adminUser.userId],
        inviteCode: Family.generateInviteCode(),
        createdAt: Date.now(),
        updatedAt: Date.now()
      });

      console.log('Creating family:', family.familyName);

      // Save to Cloud DB
      // await agconnect.cloud().db.collection('families').add(family.toDBObject());

      // Update user's familyId
      adminUser.familyId = family.familyId;
      // await agconnect.cloud().db.collection('users').doc(adminUser.userId).update({ familyId: family.familyId });

      this.currentFamily = family;
      await this.saveFamilyToStorage(family);

      return family;
    } catch (error) {
      console.error('Failed to create family:', error);
      return null;
    }
  }

  // Join a family using invite code
  static async joinFamily(inviteCode: string, user: User): Promise<Family | null> {
    try {
      console.log('Joining family with invite code:', inviteCode);

      // Find family by invite code
      // const query = await agconnect.cloud().db.collection('families')
      //   .where('inviteCode', '==', inviteCode)
      //   .limit(1)
      //   .get();

      // if (query.empty) {
      //   console.error('Invalid invite code');
      //   return null;
      // }

      // const familyData = query.docs[0].data();
      // const family = new Family(familyData);

      // Mock implementation
      const mockFamily = new Family({
        familyId: 'family_mock_123',
        familyName: 'Mock Family',
        adminUserId: 'admin_mock_123',
        memberIds: ['admin_mock_123'],
        inviteCode: inviteCode,
        createdAt: Date.now(),
        updatedAt: Date.now()
      });

      const family = mockFamily;

      // Add user to family
      family.addMember(user.userId);

      // Update family in Cloud DB
      // await agconnect.cloud().db.collection('families').doc(family.familyId).update({
      //   memberIds: family.memberIds,
      //   updatedAt: family.updatedAt
      // });

      // Update user's familyId
      user.familyId = family.familyId;
      // await agconnect.cloud().db.collection('users').doc(user.userId).update({ familyId: family.familyId });

      this.currentFamily = family;
      await this.saveFamilyToStorage(family);

      return family;
    } catch (error) {
      console.error('Failed to join family:', error);
      return null;
    }
  }

  // Get family by ID
  static async getFamilyById(familyId: string): Promise<Family | null> {
    if (this.currentFamily && this.currentFamily.familyId === familyId) {
      return this.currentFamily;
    }

    try {
      // const doc = await agconnect.cloud().db.collection('families').doc(familyId).get();
      // return doc.exists ? new Family(doc.data()) : null;

      // Mock implementation
      return null;
    } catch (error) {
      console.error('Failed to get family:', error);
      return null;
    }
  }

  // Get current family
  static getCurrentFamily(): Family | null {
    return this.currentFamily;
  }

  // Get family members
  static async getFamilyMembers(familyId: string): Promise<User[]> {
    try {
      console.log('Getting members for family:', familyId);

      // const query = await agconnect.cloud().db.collection('users')
      //   .where('familyId', '==', familyId)
      //   .get();

      // const members = query.docs.map(doc => new User(doc.data()));

      // Mock implementation
      const mockMembers: User[] = [
        new User({
          userId: 'admin_mock_123',
          email: 'admin@family.com',
          displayName: 'Family Admin',
          role: 'admin',
          familyId,
          createdAt: Date.now(),
          updatedAt: Date.now()
        }),
        new User({
          userId: 'member_mock_456',
          email: 'member@family.com',
          displayName: 'Family Member',
          role: 'member',
          familyId,
          createdAt: Date.now(),
          updatedAt: Date.now()
        })
      ];

      return mockMembers;
    } catch (error) {
      console.error('Failed to get family members:', error);
      return [];
    }
  }

  // Update family information
  static async updateFamily(family: Family): Promise<boolean> {
    try {
      console.log('Updating family:', family.familyId);

      // Update in Cloud DB
      // await agconnect.cloud().db.collection('families').doc(family.familyId).update(family.toDBObject());

      // Update local cache
      this.currentFamily = family;
      await this.saveFamilyToStorage(family);

      return true;
    } catch (error) {
      console.error('Failed to update family:', error);
      return false;
    }
  }

  // Remove member from family (admin only)
  static async removeFamilyMember(familyId: string, memberId: string): Promise<boolean> {
    try {
      const family = await this.getFamilyById(familyId);
      if (!family) {
        console.error('Family not found');
        return false;
      }

      // Check if current user is admin
      const currentUser = AuthService.getCurrentUser();
      if (!currentUser || !family.isAdmin(currentUser.userId)) {
        console.error('Permission denied: not an admin');
        return false;
      }

      // Cannot remove admin
      if (family.isAdmin(memberId)) {
        console.error('Cannot remove admin');
        return false;
      }

      family.removeMember(memberId);

      // Update family in Cloud DB
      // await agconnect.cloud().db.collection('families').doc(familyId).update({
      //   memberIds: family.memberIds,
      //   updatedAt: family.updatedAt
      // });

      // Update member's familyId
      // await agconnect.cloud().db.collection('users').doc(memberId).update({ familyId: '' });

      await this.saveFamilyToStorage(family);

      return true;
    } catch (error) {
      console.error('Failed to remove family member:', error);
      return false;
    }
  }

  // Generate new invite code
  static async generateNewInviteCode(familyId: string): Promise<string | null> {
    try {
      const family = await this.getFamilyById(familyId);
      if (!family) {
        return null;
      }

      const newCode = Family.generateInviteCode();
      family.inviteCode = newCode;
      family.updatedAt = Date.now();

      // Update in Cloud DB
      // await agconnect.cloud().db.collection('families').doc(familyId).update({
      //   inviteCode: newCode,
      //   updatedAt: family.updatedAt
      // });

      await this.saveFamilyToStorage(family);

      return newCode;
    } catch (error) {
      console.error('Failed to generate new invite code:', error);
      return null;
    }
  }

  // Leave family
  static async leaveFamily(userId: string): Promise<boolean> {
    try {
      const family = this.currentFamily;
      if (!family) {
        return false;
      }

      // Cannot leave if you're the admin (must transfer admin first)
      if (family.isAdmin(userId)) {
        console.error('Admin cannot leave family without transferring admin role');
        return false;
      }

      family.removeMember(userId);

      // Update family in Cloud DB
      // await agconnect.cloud().db.collection('families').doc(family.familyId).update({
      //   memberIds: family.memberIds,
      //   updatedAt: family.updatedAt
      // });

      // Update user's familyId
      // await agconnect.cloud().db.collection('users').doc(userId).update({ familyId: '' });

      // Clear local family if user was the last member
      if (family.memberIds.length === 0) {
        this.currentFamily = null;
        await this.removeFamilyFromStorage();
      } else {
        await this.saveFamilyToStorage(family);
      }

      return true;
    } catch (error) {
      console.error('Failed to leave family:', error);
      return false;
    }
  }

  // Storage methods
  private static async saveFamilyToStorage(family: Family): Promise<void> {
    // Implement using @ohos.data-storage
    console.log('Family saved to storage:', family.familyId);
  }

  private static async removeFamilyFromStorage(): Promise<void> {
    console.log('Family removed from storage');
  }

  // Load family from storage
  static async loadFamilyFromStorage(): Promise<Family | null> {
    // Implement loading from local storage
    console.log('Loading family from storage');
    return null;
  }
}
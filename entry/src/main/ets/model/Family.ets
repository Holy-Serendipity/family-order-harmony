export class Family {
  familyId: string;
  familyName: string;
  adminUserId: string;      // Primary admin user
  memberIds: string[];      // Array of user IDs
  inviteCode: string;       // For inviting new members
  createdAt: number;
  updatedAt: number;

  constructor(init?: Partial<Family>) {
    if (init) {
      Object.assign(this, init);
    }
  }

  static generateInviteCode(): string {
    // Generate a 6-character alphanumeric code
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    let code = '';
    for (let i = 0; i < 6; i++) {
      code += chars.charAt(Math.floor(Math.random() * chars.length));
    }
    return code;
  }

  isMember(userId: string): boolean {
    return this.memberIds.includes(userId);
  }

  isAdmin(userId: string): boolean {
    return this.adminUserId === userId;
  }

  addMember(userId: string): void {
    if (!this.isMember(userId)) {
      this.memberIds.push(userId);
      this.updatedAt = Date.now();
    }
  }

  removeMember(userId: string): void {
    const index = this.memberIds.indexOf(userId);
    if (index > -1) {
      this.memberIds.splice(index, 1);
      this.updatedAt = Date.now();
    }
  }

  toDBObject(): any {
    return {
      familyId: this.familyId,
      familyName: this.familyName,
      adminUserId: this.adminUserId,
      memberIds: this.memberIds,
      inviteCode: this.inviteCode,
      createdAt: this.createdAt,
      updatedAt: this.updatedAt
    };
  }
}
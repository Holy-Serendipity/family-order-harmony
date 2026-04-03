export class User {
  userId: string;           // HarmonyOS Account ID
  email: string;
  displayName: string;
  phoneNumber?: string;
  role: 'admin' | 'member'; // Family admin or regular member
  familyId: string;         // Reference to family group
  deviceToken?: string;     // For push notifications
  createdAt: number;
  updatedAt: number;

  constructor(init?: Partial<User>) {
    if (init) {
      Object.assign(this, init);
    }
  }

  static fromAGCUser(agcUser: any): User {
    return new User({
      userId: agcUser.uid,
      email: agcUser.email || '',
      displayName: agcUser.displayName || '',
      phoneNumber: agcUser.phoneNumber || '',
      role: 'member', // Default role, can be updated later
      familyId: '',
      createdAt: Date.now(),
      updatedAt: Date.now()
    });
  }

  toDBObject(): any {
    return {
      userId: this.userId,
      email: this.email,
      displayName: this.displayName,
      phoneNumber: this.phoneNumber || '',
      role: this.role,
      familyId: this.familyId,
      deviceToken: this.deviceToken || '',
      createdAt: this.createdAt,
      updatedAt: this.updatedAt
    };
  }
}
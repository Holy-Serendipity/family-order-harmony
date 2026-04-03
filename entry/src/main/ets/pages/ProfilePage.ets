import { AuthService } from '../service/AuthService';
import { FamilyService } from '../service/FamilyService';
import { OfflineService } from '../service/OfflineService';
import { User } from '../model/User';
import { Family } from '../model/Family';

@Entry
@Component
struct ProfilePage {
  @State private user: User | null = null;
  @State private family: Family | null = null;
  @State private familyMembers: User[] = [];
  @State private isLoading: boolean = true;
  @State private showInviteDialog: boolean = false;
  @State private inviteCode: string = '';

  aboutToAppear() {
    this.loadProfileData();
  }

  async loadProfileData() {
    this.isLoading = true;

    try {
      this.user = AuthService.getCurrentUser();
      if (!this.user) {
        console.error('User not authenticated');
        return;
      }

      this.family = FamilyService.getCurrentFamily();
      if (this.family) {
        this.familyMembers = await FamilyService.getFamilyMembers(this.family.familyId);
        this.inviteCode = this.family.inviteCode;
      }
    } catch (error) {
      console.error('Failed to load profile data:', error);
    } finally {
      this.isLoading = false;
    }
  }

  async onGenerateInviteCode() {
    if (!this.family) return;

    try {
      const newCode = await FamilyService.generateNewInviteCode(this.family.familyId);
      if (newCode) {
        this.inviteCode = newCode;
        console.log('New invite code generated:', newCode);
      }
    } catch (error) {
      console.error('Failed to generate invite code:', error);
    }
  }

  async onLeaveFamily() {
    if (!this.user) return;

    // Confirm before leaving
    console.log('Leaving family...');

    const success = await FamilyService.leaveFamily(this.user.userId);
    if (success) {
      console.log('Left family successfully');
      // Redirect to family join screen
      // router.replaceUrl({ url: 'pages/LoginPage' });
    }
  }

  async onSyncOfflineData() {
    await OfflineService.syncAll();
    console.log('Offline data synced');
  }

  onBackClick() {
    // router.back();
    console.log('Go back');
  }

  build() {
    Column({ space: 0 }) {
      // Header
      Row({ space: 15 }) {
        Button($r('app.media.ic_back'), { type: ButtonType.Circle })
          .width(40)
          .height(40)
          .backgroundColor(Color.TRANSPARENT)
          .onClick(() => this.onBackClick())

        Text($r('app.string.profile_title'))
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
          .layoutWeight(1)
      }
      .width('100%')
      .padding({ top: 20, left: 15, right: 15 })

      if (this.isLoading) {
        Column() {
          LoadingProgress()
            .color($r('app.color.primary_color'))
            .width(50)
            .height(50)

          Text('Loading profile...')
            .fontSize(14)
            .fontColor($r('app.color.text_secondary'))
            .margin({ top: 10 })
        }
        .width('100%')
        .height('60%')
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)
      } else {
        Scroll() {
          Column({ space: 20 }) {
            // User info card
            Column({ space: 15 }) {
              Text('Personal Information')
                .fontSize(18)
                .fontWeight(FontWeight.Medium)
                .fontColor($r('app.color.text_primary'))
                .width('100%')

              Column({ space: 12 }) {
                ProfileInfoRow('Name', this.user?.displayName || 'N/A')
                ProfileInfoRow('Email', this.user?.email || 'N/A')
                ProfileInfoRow('Role', this.user?.role === 'admin' ? 'Family Admin' : 'Family Member')
                ProfileInfoRow('Family', this.family?.familyName || 'Not in a family')
              }
            }
            .padding(20)
            .backgroundColor($r('app.color.card_background'))
            .borderRadius(12)
            .width('100%')

            // Family section
            if (this.family) {
              Column({ space: 15 }) {
                Row({ space: 10 }) {
                  Text('Family')
                    .fontSize(18)
                    .fontWeight(FontWeight.Medium)
                    .fontColor($r('app.color.text_primary'))
                    .layoutWeight(1)

                  Text(`${this.familyMembers.length} members`)
                    .fontSize(14)
                    .fontColor($r('app.color.text_secondary'))
                }
                .width('100%')

                // Invite code
                Column({ space: 10 }) {
                  Text('Invite Code')
                    .fontSize(14)
                    .fontColor($r('app.color.text_secondary'))
                    .width('100%')

                  Row({ space: 10 }) {
                    Text(this.inviteCode)
                      .fontSize(16)
                      .fontWeight(FontWeight.Medium)
                      .fontColor($r('app.color.primary_color'))
                      .layoutWeight(1)
                      .textAlign(TextAlign.Center)
                      .padding(10)
                      .backgroundColor($r('app.color.background_color'))
                      .borderRadius(8)

                    Button('Copy', { type: ButtonType.Normal })
                      .width(80)
                      .height(40)
                      .onClick(() => {
                        // Copy to clipboard
                        console.log('Copied invite code:', this.inviteCode);
                      })

                    Button('Refresh', { type: ButtonType.Normal })
                      .width(80)
                      .height(40)
                      .onClick(() => this.onGenerateInviteCode())
                  }
                  .width('100%')

                  Text('Share this code with family members to invite them')
                    .fontSize(12)
                    .fontColor($r('app.color.text_secondary'))
                    .width('100%')
                }

                // Family members list
                Column({ space: 10 }) {
                  Text('Family Members')
                    .fontSize(16)
                    .fontColor($r('app.color.text_primary'))
                    .width('100%')

                  ForEach(this.familyMembers.slice(0, 5), (member: User) => {
                    Row({ space: 10 }) {
                      Column({ space: 3 }) {
                        Text(member.displayName)
                          .fontSize(14)
                          .fontColor($r('app.color.text_primary'))

                        Text(member.role === 'admin' ? 'Admin' : 'Member')
                          .fontSize(12)
                          .fontColor($r('app.color.text_secondary'))
                      }
                      .layoutWeight(1)

                      if (member.userId === this.user?.userId) {
                        Text('You')
                          .fontSize(12)
                          .fontColor($r('app.color.primary_color'))
                          .backgroundColor($r('app.color.primary_color').opacity(0.1))
                          .padding({ left: 8, right: 8, top: 4, bottom: 4 })
                          .borderRadius(4)
                      }
                    }
                    .padding(10)
                    .backgroundColor($r('app.color.background_color'))
                    .borderRadius(8)
                  })

                  if (this.familyMembers.length > 5) {
                    Text(`...and ${this.familyMembers.length - 5} more members`)
                      .fontSize(12)
                      .fontColor($r('app.color.text_secondary'))
                      .width('100%')
                      .textAlign(TextAlign.Center)
                  }
                }
                .margin({ top: 10 })
              }
              .padding(20)
              .backgroundColor($r('app.color.card_background'))
              .borderRadius(12)
              .width('100%')
            }

            // Offline data section
            Column({ space: 15 }) {
              Text('Offline Data')
                .fontSize(18)
                .fontWeight(FontWeight.Medium)
                .fontColor($r('app.color.text_primary'))
                .width('100%')

              Button('Sync Offline Data', { type: ButtonType.Normal })
                .width('100%')
                .height(45)
                .backgroundColor($r('app.color.secondary_color'))
                .fontColor(Color.White)
                .onClick(() => this.onSyncOfflineData())

              Text('Sync pending orders and update cached data')
                .fontSize(12)
                .fontColor($r('app.color.text_secondary'))
                .width('100%')
            }
            .padding(20)
            .backgroundColor($r('app.color.card_background'))
            .borderRadius(12)
            .width('100%')

            // Danger zone
            Column({ space: 15 }) {
              Text('Danger Zone')
                .fontSize(18)
                .fontWeight(FontWeight.Medium)
                .fontColor($r('app.color.error_color'))
                .width('100%')

              if (this.family) {
                Button('Leave Family', { type: ButtonType.Normal })
                  .width('100%')
                  .height(45)
                  .backgroundColor($r('app.color.error_color').opacity(0.1))
                  .fontColor($r('app.color.error_color'))
                  .onClick(() => this.onLeaveFamily())

                Text('You will need a new invite code to rejoin')
                  .fontSize(12)
                  .fontColor($r('app.color.text_secondary'))
                  .width('100%')
              }

              Button('Logout', { type: ButtonType.Normal })
                .width('100%')
                .height(45)
                .backgroundColor($r('app.color.error_color'))
                .fontColor(Color.White)
                .margin({ top: 10 })
                .onClick(() => {
                  AuthService.signOut();
                  // router.replaceUrl({ url: 'pages/LoginPage' });
                })
            }
            .padding(20)
            .backgroundColor($r('app.color.card_background'))
            .borderRadius(12)
            .width('100%')
          }
          .padding({ left: 15, right: 15, top: 20, bottom: 30 })
        }
        .layoutWeight(1)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.background_color'))
  }
}

@Builder
function ProfileInfoRow(label: string, value: string) {
  Row({ space: 10 }) {
    Text(label)
      .fontSize(14)
      .fontColor($r('app.color.text_secondary'))
      .width(100)

    Text(value)
      .fontSize(14)
      .fontColor($r('app.color.text_primary'))
      .layoutWeight(1)
      .textAlign(TextAlign.End)
  }
  .width('100%')
}
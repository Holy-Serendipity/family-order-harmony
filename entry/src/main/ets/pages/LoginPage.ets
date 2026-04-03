import { AuthService } from '../service/AuthService';
import { FamilyService } from '../service/FamilyService';
import { OfflineService } from '../service/OfflineService';

@Entry
@Component
struct LoginPage {
  @State private isLoggingIn: boolean = false;
  @State private errorMessage: string = '';
  @State private showFamilyJoinDialog: boolean = false;
  @State private inviteCode: string = '';

  aboutToAppear() {
    // Check if user is already logged in
    this.checkAutoLogin();
  }

  async checkAutoLogin() {
    const user = await AuthService.loadUserFromStorage();
    if (user) {
      // User found in storage, verify family membership
      const family = await FamilyService.loadFamilyFromStorage();
      if (family) {
        // Navigate to home page
        console.log('Auto-login successful');
        // router.replaceUrl({ url: 'pages/HomePage' });
      }
    }
  }

  async onLoginClick() {
    this.isLoggingIn = true;
    this.errorMessage = '';

    try {
      // Sign in with HarmonyOS Account
      const user = await AuthService.signIn();
      if (!user) {
        this.errorMessage = 'Failed to sign in. Please try again.';
        this.isLoggingIn = false;
        return;
      }

      // Check if user already has a family
      if (user.familyId) {
        // User has a family, navigate to home
        // router.replaceUrl({ url: 'pages/HomePage' });
        console.log('Login successful, navigating to home');
      } else {
        // User needs to join/create a family
        this.showFamilyJoinDialog = true;
      }

      // Sync offline data
      await OfflineService.syncAll();

    } catch (error) {
      this.errorMessage = 'An unexpected error occurred.';
      console.error('Login error:', error);
    } finally {
      this.isLoggingIn = false;
    }
  }

  async onCreateFamilyClick() {
    this.isLoggingIn = true;
    this.errorMessage = '';

    try {
      const user = AuthService.getCurrentUser();
      if (!user) {
        this.errorMessage = 'User not authenticated';
        return;
      }

      const familyName = `My Family`;
      const family = await FamilyService.createFamily(familyName, user);
      if (!family) {
        this.errorMessage = 'Failed to create family';
        return;
      }

      console.log('Family created successfully');
      // router.replaceUrl({ url: 'pages/HomePage' });

    } catch (error) {
      this.errorMessage = 'Failed to create family';
      console.error('Create family error:', error);
    } finally {
      this.isLoggingIn = false;
      this.showFamilyJoinDialog = false;
    }
  }

  async onJoinFamilyClick() {
    if (!this.inviteCode.trim()) {
      this.errorMessage = 'Please enter an invite code';
      return;
    }

    this.isLoggingIn = true;
    this.errorMessage = '';

    try {
      const user = AuthService.getCurrentUser();
      if (!user) {
        this.errorMessage = 'User not authenticated';
        return;
      }

      const family = await FamilyService.joinFamily(this.inviteCode.trim(), user);
      if (!family) {
        this.errorMessage = 'Invalid invite code';
        return;
      }

      console.log('Joined family successfully');
      // router.replaceUrl({ url: 'pages/HomePage' });

    } catch (error) {
      this.errorMessage = 'Failed to join family';
      console.error('Join family error:', error);
    } finally {
      this.isLoggingIn = false;
      this.showFamilyJoinDialog = false;
      this.inviteCode = '';
    }
  }

  build() {
    Column({ space: 20 }) {
      // Header
      Column({ space: 10 }) {
        Image($r('app.media.icon'))
          .width(100)
          .height(100)
          .margin({ top: 60 })

        Text($r('app.string.login_title'))
          .fontSize(30)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))

        Text($r('app.string.login_subtitle'))
          .fontSize(16)
          .fontColor($r('app.color.text_secondary'))
          .textAlign(TextAlign.Center)
          .padding({ left: 40, right: 40 })
      }
      .width('100%')
      .alignItems(HorizontalAlign.Center)

      // Spacer
      Blank()
        .height(40)

      // Login Button
      Button('Sign in with HarmonyOS Account', { type: ButtonType.Capsule })
        .width('80%')
        .height(50)
        .backgroundColor($r('app.color.primary_color'))
        .fontColor(Color.White)
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .onClick(() => this.onLoginClick())
        .enabled(!this.isLoggingIn)

      // Error message
      if (this.errorMessage) {
        Text(this.errorMessage)
          .fontSize(14)
          .fontColor($r('app.color.error_color'))
          .textAlign(TextAlign.Center)
          .padding({ left: 40, right: 40 })
          .width('100%')
      }

      // Offline status
      Row({ space: 8 }) {
        Image($r('app.media.ic_offline'))
          .width(16)
          .height(16)
          .fillColor($r('app.color.secondary_color'))

        Text('Offline mode available')
          .fontSize(12)
          .fontColor($r('app.color.text_secondary'))
      }
      .margin({ top: 30 })
      .alignItems(VerticalAlign.Center)
      .justifyContent(FlexAlign.Center)
      .width('100%')

      // Loading indicator
      if (this.isLoggingIn) {
        LoadingProgress()
          .color($r('app.color.primary_color'))
          .margin({ top: 20 })
      }
    }
    .width('100%')
    .height('100%')
    .padding(20)
    .alignItems(HorizontalAlign.Center)
    .justifyContent(FlexAlign.Start)
    .backgroundColor($r('app.color.background_color'))

    // Family Join Dialog
    .bindSheet(
      $raw(this.showFamilyJoinDialog),
      this.familyJoinDialog(),
      {
        height: 400,
        showClose: true,
        dragBar: true
      }
    )
  }

  @Builder
  familyJoinDialog() {
    Column({ space: 20 }) {
      Text('Join or Create Family')
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
        .width('100%')
        .textAlign(TextAlign.Center)

      Text('You need to be part of a family to use this app.')
        .fontSize(14)
        .fontColor($r('app.color.text_secondary'))
        .width('100%')
        .textAlign(TextAlign.Center)
        .padding({ left: 20, right: 20 })

      Divider()
        .strokeWidth(1)
        .color($r('app.color.secondary_color'))
        .margin({ top: 10, bottom: 10 })

      // Join existing family
      Column({ space: 15 }) {
        Text('Join Existing Family')
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.text_primary'))
          .width('100%')

        Text('Enter the invite code provided by your family admin:')
          .fontSize(14)
          .fontColor($r('app.color.text_secondary'))
          .width('100%')

        TextInput({ placeholder: 'Enter invite code (e.g., ABC123)' })
          .width('100%')
          .height(45)
          .backgroundColor(Color.White)
          .borderRadius(8)
          .padding(10)
          .onChange((value: string) => {
            this.inviteCode = value;
          })

        Button('Join Family', { type: ButtonType.Normal })
          .width('100%')
          .height(45)
          .backgroundColor($r('app.color.primary_color'))
          .fontColor(Color.White)
          .onClick(() => this.onJoinFamilyClick())
          .enabled(!this.isLoggingIn && !!this.inviteCode.trim())
      }
      .width('100%')
      .padding(15)
      .backgroundColor($r('app.color.card_background'))
      .borderRadius(12)

      // Or create new family
      Column({ space: 15 }) {
        Text('Create New Family')
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.text_primary'))
          .width('100%')

        Text('Create a new family and invite members:')
          .fontSize(14)
          .fontColor($r('app.color.text_secondary'))
          .width('100%')

        Button('Create Family', { type: ButtonType.Normal })
          .width('100%')
          .height(45)
          .backgroundColor($r('app.color.secondary_color'))
          .fontColor(Color.White)
          .onClick(() => this.onCreateFamilyClick())
          .enabled(!this.isLoggingIn)
      }
      .width('100%')
      .padding(15)
      .backgroundColor($r('app.color.card_background'))
      .borderRadius(12)
    }
    .width('100%')
    .padding(20)
  }
}
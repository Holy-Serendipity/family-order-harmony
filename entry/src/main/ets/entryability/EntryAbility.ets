import UIAbility from '@ohos.app.ability.UIAbility';
import window from '@ohos.window';
import { AuthService } from '../service/AuthService';
import { NotificationService } from '../service/NotificationService';

export default class EntryAbility extends UIAbility {
  async onCreate(want, launchParam) {
    console.log('EntryAbility onCreate');

    // Initialize AGC services
    await AuthService.initAGC();
    await NotificationService.initPushService();
  }

  onDestroy() {
    console.log('EntryAbility onDestroy');
  }

  onWindowStageCreate(windowStage: window.WindowStage) {
    console.log('EntryAbility onWindowStageCreate');

    // Load the main page
    windowStage.loadContent('pages/LoginPage', (err, data) => {
      if (err) {
        console.error('Failed to load content. Error:', err);
        return;
      }
      console.log('Succeeded in loading content. Data:', data);
    });
  }

  onWindowStageDestroy() {
    console.log('EntryAbility onWindowStageDestroy');
  }

  onForeground() {
    console.log('EntryAbility onForeground');
  }

  onBackground() {
    console.log('EntryAbility onBackground');
  }
}
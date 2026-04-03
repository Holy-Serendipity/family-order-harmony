/**
 * Reusable Family Member Card component for profile page
 */

import { User } from '../model/User';

@Component
export struct FamilyMemberCard {
  private member: User;
  private isCurrentUser: boolean = false;
  private showRole: boolean = true;
  private onCardClick: (member: User) => void = () => {};

  build() {
    Row({ space: 15 }) {
      // Avatar/initials circle
      Column()
        .width(50)
        .height(50)
        .backgroundColor($r('app.color.primary_color').opacity(0.1))
        .borderRadius(25)
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)
        .overlay(
          Text(this.getInitials(this.member.displayName))
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.primary_color'))
        )

      Column({ space: 3 }) {
        Row({ space: 10 }) {
          Text(this.member.displayName)
            .fontSize(16)
            .fontColor($r('app.color.text_primary'))
            .layoutWeight(1)

          if (this.isCurrentUser) {
            Text('You')
              .fontSize(12)
              .fontColor($r('app.color.primary_color'))
              .backgroundColor($r('app.color.primary_color').opacity(0.1))
              .padding({ left: 8, right: 8, top: 4, bottom: 4 })
              .borderRadius(4)
          }
        }

        if (this.showRole) {
          Text(this.member.role === 'admin' ? 'Family Admin' : 'Family Member')
            .fontSize(14)
            .fontColor($r('app.color.text_secondary'))
        }

        Text(this.member.email)
          .fontSize(12)
          .fontColor($r('app.color.text_secondary').opacity(0.7))
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
      }
      .layoutWeight(1)
    }
    .padding(15)
    .backgroundColor($r('app.color.card_background'))
    .borderRadius(12)
    .width('100%')
    .onClick(() => this.onCardClick(this.member))
  }

  private getInitials(name: string): string {
    if (!name) return '?';

    const parts = name.trim().split(' ');
    if (parts.length === 1) {
      return parts[0].charAt(0).toUpperCase();
    } else {
      return (parts[0].charAt(0) + parts[parts.length - 1].charAt(0)).toUpperCase();
    }
  }
}
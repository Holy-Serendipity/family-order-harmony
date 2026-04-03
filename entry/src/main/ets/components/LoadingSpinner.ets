/**
 * Reusable Loading Spinner component
 */

@Component
export struct LoadingSpinner {
  private size: number = 50;
  private color: ResourceColor = $r('app.color.primary_color');
  private message: string = '';
  private showMessage: boolean = true;

  build() {
    Column({ space: 10 }) {
      LoadingProgress()
        .color(this.color)
        .width(this.size)
        .height(this.size)

      if (this.showMessage && this.message) {
        Text(this.message)
          .fontSize(14)
          .fontColor($r('app.color.text_secondary'))
      }
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
  }
}
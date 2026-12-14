import { uiMaterial } from '@kit.ArkUI';
import { NavHolder } from '../common/NavHolder';
import { UiStyle } from '../common/UiStyle';

@Component
export struct ImmersiveTitleBar {
  @Prop titleText: string = '';
  @Prop actionText: string = '';
  @Prop actionColor: string = '#1976D2';
  @Prop topInset: number = 0;
  actionHandler: (() => void) | null = null;

  build() {
    Column() {
      Row() {
        Row() {
          Text('‹')
            .fontSize(30)
            .fontColor(UiStyle.TEXT_PRIMARY)
            .lineHeight(30)
            .textAlign(TextAlign.Center)
        }
        .width(40)
        .height(40)
        .justifyContent(FlexAlign.Center)
        .borderRadius(20)
        .systemMaterial(new uiMaterial.ImmersiveMaterial({
          style: uiMaterial.ImmersiveStyle.ULTRA_THIN,
          interactive: true,
          lightEffect: { color: undefined }
        }))
        .onClick(() => {
          NavHolder.pop();
        })

        Text(this.titleText)
          .fontSize(19)
          .fontColor(UiStyle.TEXT_PRIMARY)
          .fontWeight(FontWeight.Medium)
          .layoutWeight(1)
          .margin({ left: 8 })
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })

        if (this.actionText.length > 0) {
          Text(this.actionText)
            .fontSize(15)
            .fontColor(this.actionColor)
            .constraintSize({ minWidth: 44 })
            .height(40)
            .padding({ left: 8, right: 8 })
            .textAlign(TextAlign.Center)
            .borderRadius(20)
            .systemMaterial(new uiMaterial.ImmersiveMaterial({
              style: uiMaterial.ImmersiveStyle.ULTRA_THIN,
              interactive: true,
              lightEffect: { color: undefined }
            }))
            .onClick(() => {
              if (this.actionHandler !== null) {
                this.actionHandler();
              }
            })
        } else {
          Text('').width(40)
        }
      }
      .width('100%')
      .height(56)
      .padding({ left: 8, right: 12 })
    }
    .width('100%')
    .padding({ top: this.topInset })
    .systemMaterial(new uiMaterial.ImmersiveMaterial({
      style: uiMaterial.ImmersiveStyle.REGULAR,
      interactive: true,
      lightEffect: { color: undefined }
    }))
  }
}

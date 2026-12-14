import { UiStyle } from '../common/UiStyle';

@Component
export struct LoadingView {
  @Prop text: string = '正在加载...';
  @State pulse: boolean = false;

  build() {
    Column({ space: 12 }) {
      Stack({ alignContent: Alignment.Center }) {
        Column()
          .width(72)
          .height(72)
          .borderRadius(24)
          .backgroundColor(UiStyle.GLASS_CARD)
          .border({ width: 1, color: UiStyle.GLASS_BORDER })
        LoadingProgress()
          .width(40)
          .height(40)
          .color(UiStyle.PRIMARY)
      }
      Text(this.text)
        .fontSize(13)
        .fontColor(UiStyle.TEXT_HINT)
    }
    .width('100%')
    .height(170)
    .justifyContent(FlexAlign.Center)
    .opacity(this.pulse ? 1 : 0.6)
    .animation({
      duration: 900,
      curve: Curve.EaseInOut,
      iterations: -1,
      playMode: PlayMode.Alternate
    })
    .onAppear(() => {
      this.pulse = true;
    })
  }
}

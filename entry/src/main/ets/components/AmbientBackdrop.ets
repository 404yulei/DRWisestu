import { UiStyle } from '../common/UiStyle';

@Component
export struct AmbientBackdrop {
  @Prop tone: number = 1;

  build() {
    Stack({ alignContent: Alignment.TopStart }) {
      Column()
        .width('100%')
        .height('100%')
        .linearGradient({
          angle: 180,
          colors: [[UiStyle.PAGE_TOP, 0.0], [UiStyle.PAGE_MID, 0.55], [UiStyle.PAGE_BOTTOM, 1.0]]
        })

      Column()
        .width(300)
        .height(300)
        .radialGradient({
          center: [150, 150],
          radius: 150,
          colors: [[this.tone === 2 ? '#4D4FC3F7' : UiStyle.BLOOM_CYAN, 0.0], ['#004FC3F7', 1.0]]
        })
        .position({ x: -100, y: -80 })

      Stack({ alignContent: Alignment.TopEnd }) {
        Column()
          .width(280)
          .height(280)
          .radialGradient({
            center: [140, 140],
            radius: 140,
            colors: [[UiStyle.BLOOM_VIOLET, 0.0], ['#00AB47BC', 1.0]]
          })
          .offset({ x: 70, y: 260 })
      }
      .width('100%')
      .height('100%')

      Stack({ alignContent: Alignment.BottomStart }) {
        Column()
          .width(320)
          .height(320)
          .radialGradient({
            center: [160, 160],
            radius: 160,
            colors: [[this.tone === 2 ? '#33FF8A65' : UiStyle.BLOOM_WARM, 0.0], ['#00FF8A65', 1.0]]
          })
          .offset({ x: -120, y: 60 })
      }
      .width('100%')
      .height('100%')
    }
    .width('100%')
    .height('100%')
    .hitTestBehavior(HitTestMode.None)
  }
}

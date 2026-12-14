import { UiStyle } from '../common/UiStyle';

@Component
export struct EmptyView {
  @Prop msg: string = '';
  @Prop loading: boolean = false;

  build() {
    Column() {
      if (this.loading) {
        LoadingProgress().width(40).height(40).color(UiStyle.PRIMARY)
        Text('加载中...').fontSize(13).fontColor(UiStyle.TEXT_HINT).margin({ top: 8 })
      } else {
        Image($rawfile('icons/notice.svg'))
          .width(64)
          .height(64)
          .fillColor(UiStyle.TEXT_PRIMARY)
          .objectFit(ImageFit.Contain)
          .opacity(0.22)
        Text(this.msg.length > 0 ? this.msg : '暂无数据')
          .fontSize(14)
          .fontColor(UiStyle.TEXT_HINT)
          .margin({ top: 10 })
      }
    }
    .width('100%')
    .padding({ top: 80, bottom: 80 })
    .justifyContent(FlexAlign.Center)
  }
}

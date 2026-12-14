import {
  DtAttachment,
  DtLeaveDetail,
  DtReviewItem,
  DtTeacherBrief,
  DtTimelineItem
} from '../model/LeaveModels';
import { LeaveService } from '../service/LeaveService';
import { SessionStore } from '../common/SessionStore';
import { ErrHandler } from '../common/ErrHandler';
import { ToastUtil } from '../common/utils/ToastUtil';
import { AppConfig, QuasarColors } from '../common/AppConfig';
import { SystemBar } from '../common/SystemBar';

@Component
export struct LeaveDetailPage {
  private navStack: NavPathStack = new NavPathStack();
  private leaveId: number = 0;
  @State detail: DtLeaveDetail = new DtLeaveDetail();
  @State reviewList: DtReviewItem[] = [];
  @State nextTeachers: DtTeacherBrief[] = [];
  @State timeline: DtTimelineItem[] = [];
  @State reviewCount: number = 0;
  @State loaded: boolean = false;
  @State showBigPic: boolean = false;
  @State bigPicUrl: string = '';
  @State mTeacherName: string = '';
  @State showReviewMulti: number = 0;
  @State qrShowing: boolean = false;
  @State qrText: string = '';
  @State qrLoading: boolean = false;
  private qrTimer: number = -1;
  @StorageProp('safeTop') safeTop: number = 0;
  @StorageProp('safeBottom') safeBottom: number = 0;

  private async load(): Promise<void> {
    if (this.leaveId <= 0) {
      return;
    }
    try {
      const loginName: string = SessionStore.userInfo === null ? '' : SessionStore.userInfo.login_name;
      const resp = await LeaveService.getLeaveInfo(loginName, this.leaveId);
      const detail: DtLeaveDetail = resp.list;
      if (detail === undefined || detail === null) {
        ToastUtil.error('该条信息不存在或您权限不足');
        this.navStack.pop();
        return;
      }
      this.detail = detail;
      this.reviewCount = resp.review_num === undefined ? 0 : resp.review_num.count;
      this.reviewList = resp.review_list === undefined ? [] : resp.review_list;
      this.nextTeachers = resp.nextTeacher === undefined ? [] : resp.nextTeacher;
      this.showReviewMulti = detail.leave_multi_id === null ? 0 : 1;
      if (detail.leave_multi_id !== null) {
        await this.loadMultiReview(detail.leave_multi_id);
      }
      this.buildTimeline();
      this.loaded = true;
    } catch (err) {
      ErrHandler.handle(err);
    }
  }

  private async loadMultiReview(id: number): Promise<void> {
    try {
      const resp = await LeaveService.getMultiLeaveInfoReview(id);
      this.reviewList = resp.review_list;
      this.mTeacherName = resp.list.teacher_name;
    } catch (err) {
      // 批量请假信息缺失不阻塞
    }
  }

  private buildTimeline(): void {
    const items: DtTimelineItem[] = [];
    const detail: DtLeaveDetail = this.detail;
    const first = new DtTimelineItem();
    first.primary = detail.name + ' - 发起申请';
    first.subtitle = detail.create_time;
    first.dotColor = '#9E9E9E';
    items.push(first);

    for (let i = 0; i < this.reviewList.length; i++) {
      const review = this.reviewList[i];
      const item = new DtTimelineItem();
      item.primary = review.teacher_name + ' - ' + review.review_status_name;
      item.subtitle = review.review_time;
      let color: string = '#9E9E9E';
      if (detail.review_status !== 'W' && i === this.reviewList.length - 1) {
        if (review.review_status === 'A') {
          color = '#32CD32';
        } else if (review.review_status === 'R') {
          color = '#FF0000';
        }
      }
      item.dotColor = color;
      const opinion: string = review.opinion === null ? '' : review.opinion;
      item.extra = opinion.length > 0 ? ('审批意见：' + opinion) : '';
      items.push(item);
    }

    if (detail.review_status === 'W' && this.nextTeachers.length > 0) {
      const item = new DtTimelineItem();
      let names: string = '';
      const limit: number = Math.min(3, this.nextTeachers.length);
      for (let i = 0; i < limit; i++) {
        names += this.nextTeachers[i].name;
        if (i < limit - 1) {
          names += '，';
        }
      }
      if (this.nextTeachers.length > 3) {
        names += ' 等' + this.nextTeachers.length.toString() + '人审核中';
      }
      item.primary = names;
      item.subtitle = '当前审核教师';
      item.dotColor = '#FF8F00';
      items.push(item);
    }

    if (detail.report_time.length > 0) {
      const item = new DtTimelineItem();
      item.primary = detail.name + ' - 销假成功';
      item.subtitle = detail.report_time;
      item.dotColor = '#9E9E9E';
      item.images = detail.report_attachment;
      items.push(item);
    }
    this.timeline = items;
  }

  private studentLabel(): string {
    if (SessionStore.userInfo === null) {
      return this.detail.name;
    }
    return this.detail.name + '(' + SessionStore.userInfo.login_name + ')';
  }

  private bandColor(): string {
    return QuasarColors.map(this.detail.color);
  }

  private imageSrc(attachment: DtAttachment): string {
    if (attachment.link.length > 0) {
      if (attachment.link.indexOf('http') === 0) {
        return attachment.link;
      }
      return SessionStore.server + attachment.link;
    }
    if (attachment.localUri.length > 0) {
      return attachment.localUri;
    }
    return '';
  }

  private confirmDelete(): void {
    AlertDialog.show({
      title: '确认撤回',
      message: '该请假及其产生的数据将被清空。',
      autoCancel: true,
      alignment: DialogAlignment.Center,
      primaryButton: {
        value: '取消',
        action: () => {
        }
      },
      secondaryButton: {
        value: '撤回',
        fontColor: '#E53935',
        action: () => {
          this.doDelete();
        }
      }
    });
  }

  private async doDelete(): Promise<void> {
    if (!AppConfig.MOCK_ENABLED && AppConfig.READ_ONLY) {
      ToastUtil.error('只读联调模式：已禁止撤回真实请假');
      return;
    }
    try {
      await LeaveService.deleteLeave(this.leaveId);
      ToastUtil.success('已撤回');
      this.navStack.pop();
    } catch (err) {
      ErrHandler.handle(err);
    }
  }

  private showBig(url: string): void {
    this.bigPicUrl = url;
    this.showBigPic = true;
    SystemBar.setContentColor(this.getUIContext().getHostContext(), true);
  }

  private closeBig(): void {
    this.showBigPic = false;
    SystemBar.setContentColor(this.getUIContext().getHostContext(), false);
  }

  private showQrCode(): void {
    this.qrShowing = true;
    this.qrLoading = true;
    SystemBar.setContentColor(this.getUIContext().getHostContext(), true);
    this.fetchQr();
    this.stopQrTimer();
    this.qrTimer = setInterval(() => {
      this.fetchQr();
    }, 60000);
  }

  private async fetchQr(): Promise<void> {
    try {
      this.qrText = await LeaveService.getEncryptionQrCode(this.leaveId);
    } catch (err) {
      ErrHandler.handle(err);
    }
    this.qrLoading = false;
  }

  private stopQrTimer(): void {
    if (this.qrTimer >= 0) {
      clearInterval(this.qrTimer);
      this.qrTimer = -1;
    }
  }

  private closeQr(): void {
    this.stopQrTimer();
    this.qrShowing = false;
    SystemBar.setContentColor(this.getUIContext().getHostContext(), false);
  }

  aboutToDisappear(): void {
    this.closeQr();
    this.closeBig();
  }

  build() {
    NavDestination() {
      Stack({ alignContent: Alignment.TopStart }) {
        Column() {
          this.topBar()
          Scroll() {
            Column() {
              if (this.loaded) {
                this.statusCard()
                this.infoCard()
                this.flowCard()
              }
            }
            .padding({ left: 12, right: 12, top: 8, bottom: 16 })
          }
          .layoutWeight(1)

          if (this.loaded && this.detail.review_status === 'A') {
            this.footerBar()
          }
        }
        .width('100%')
        .height('100%')
        .backgroundColor('#E0E0E0')
        .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
        .padding({ top: this.safeTop, bottom: this.safeBottom })

        if (!this.loaded) {
          Column() {
            LoadingProgress().width(40).height(40).color('#1976D2')
          }
          .width('100%')
          .height('100%')
          .justifyContent(FlexAlign.Center)
        }

        if (this.showBigPic) {
          this.bigPicOverlay()
        }

        if (this.qrShowing) {
          this.qrOverlay()
        }
      }
      .width('100%')
      .height('100%')
    }
    .hideTitleBar(true)
    .backgroundColor('#E0E0E0')
    .onReady((ctx: NavDestinationContext) => {
      this.navStack = ctx.pathStack;
      const param: Object = ctx.pathInfo.param as Object;
      this.leaveId = Number(param);
    })
    .onShown(() => {
      SystemBar.setContentColor(this.getUIContext().getHostContext(), false);
      this.load();
    })
    .onHidden(() => {
      this.closeQr();
      this.closeBig();
    })
  }

  @Builder
  topBar() {
    Row() {
      Text('‹')
        .fontSize(30)
        .fontColor('#1A1A1A')
        .width(40)
        .textAlign(TextAlign.Center)
        .onClick(() => {
          this.navStack.pop();
        })
      Text('请假信息')
        .fontSize(19)
        .fontColor('#1A1A1A')
        .fontWeight(FontWeight.Medium)
        .layoutWeight(1)
      if (this.reviewCount === 0 && this.detail.review_name === '审批中') {
        Text('删除')
          .fontSize(15)
          .fontColor('#1976D2')
          .width(52)
          .textAlign(TextAlign.Center)
          .onClick(() => {
            this.confirmDelete();
          })
      } else {
        Text('').width(52)
      }
    }
    .width('100%')
    .height(56)
    .padding({ left: 6, right: 6 })
    .backgroundColor('#E0E0E0')
  }

  @Builder
  statusCard() {
    Column() {
      Column() {
        if (this.detail.need_report === 1) {
          Row() {
            if (this.detail.review_name !== '审批中') {
              Text(this.detail.review_name === '审批通过' ? '✓' : '✕')
                .fontSize(13)
                .fontColor(Color.White)
                .margin({ right: 4 })
            }
            Text(this.detail.review_name).fontSize(14).fontColor(Color.White)
          }
          .width('100%')
          .justifyContent(FlexAlign.Center)

          Row() {
            Text(this.detail.report_status_name).fontSize(24).fontColor(Color.White)
            if (this.detail.report_status_name === '已销假' && this.detail.report_time.length > 0) {
              Text('(' + this.detail.report_time + ')').fontSize(16).fontColor(Color.White).margin({ left: 2 })
            }
          }
          .width('100%')
          .justifyContent(FlexAlign.Center)
          .margin({ top: 8 })
        } else {
          Row() {
            if (this.detail.review_name !== '审批中') {
              Text(this.detail.review_name === '审批通过' ? '✓' : '✕')
                .fontSize(26)
                .fontColor(Color.White)
                .margin({ right: 6 })
            }
            Text(this.detail.review_name).fontSize(24).fontColor(Color.White)
          }
          .width('100%')
          .justifyContent(FlexAlign.Center)
        }
      }
      .width('100%')
      .padding({ top: 20, bottom: 20 })
      .backgroundColor(this.bandColor())

      Column() {
        Flex({ wrap: FlexWrap.Wrap }) {
          this.fieldCell('请假类型', this.detail.leave_type_name, false)
          this.fieldCell('需要离校', this.detail.walk_out, this.detail.walk_out === '是')
          this.fieldCell('需要出市', this.detail.city_out === 1 ? '是' : '否', this.detail.city_out === 1)
          this.fieldCell('需要出省', this.detail.province_out === 1 ? '是' : '否', this.detail.province_out === 1)
          this.fieldCellWide('请假学生', this.studentLabel(), false)
          if (this.showReviewMulti === 1) {
            this.fieldCellWide('批量请假教师', this.mTeacherName, false)
          }
        }
        .width('100%')
      }
      .width('100%')
      .padding(16)
      .backgroundColor(Color.White)
    }
    .width('100%')
    .backgroundColor(Color.White)
    .borderRadius(6)
    .clip(true)
  }

  @Builder
  infoCard() {
    Column() {
      Text('请假详情')
        .fontSize(14)
        .fontColor('#1A1A1A')
        .fontWeight(FontWeight.Bold)
        .width('100%')
        .margin({ bottom: 8 })
      this.detailLine('请假时间', this.detail.leave_time)
      this.detailLine('发起时间', this.detail.create_time)
      this.detailLine('请假原因', this.detail.reason)
      if (this.detail.location !== null) {
        this.detailLine('发起位置', this.detail.location.address)
      }
      if (this.detail.attachment.length > 0) {
        Text('附件：').fontSize(13).fontColor('#9E9E9E').width('100%').margin({ top: 6 })
        Flex({ wrap: FlexWrap.Wrap }) {
          ForEach(this.detail.attachment, (att: DtAttachment, index: number) => {
            Image(this.imageSrc(att))
              .width(200)
              .height(200)
              .objectFit(ImageFit.Cover)
              .borderRadius(4)
              .margin({ top: 8, right: 8 })
              .onClick(() => {
                this.showBig(this.imageSrc(att));
              })
          }, (att: DtAttachment, index: number) => att.link + index.toString())
        }
        .width('100%')
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor(Color.White)
    .borderRadius(6)
    .margin({ top: 8 })
  }

  @Builder
  flowCard() {
    Column() {
      Text('请假流程记录')
        .fontSize(14)
        .fontColor('#1A1A1A')
        .fontWeight(FontWeight.Bold)
        .width('100%')
        .margin({ bottom: 10 })
      ForEach(this.timeline, (item: DtTimelineItem, index: number) => {
        this.timelineRow(item)
      }, (item: DtTimelineItem, index: number) => index.toString() + '_' + item.primary)
    }
    .width('100%')
    .padding(16)
    .backgroundColor(Color.White)
    .borderRadius(6)
    .margin({ top: 8 })
  }

  @Builder
  fieldCell(label: string, valueText: string, warn: boolean) {
    Row() {
      Text(label + '：').fontSize(13).fontColor('#9E9E9E')
      Text(valueText).fontSize(13).fontColor(warn ? '#FF8F00' : '#333333')
    }
    .width('50%')
    .padding({ top: 5, bottom: 5 })
  }

  @Builder
  fieldCellWide(label: string, valueText: string, warn: boolean) {
    Row() {
      Text(label + '：').fontSize(13).fontColor('#9E9E9E')
      Text(valueText).fontSize(13).fontColor(warn ? '#FF8F00' : '#333333')
    }
    .width('100%')
    .padding({ top: 5, bottom: 5 })
  }

  @Builder
  detailLine(label: string, valueText: string) {
    Row() {
      Text(label + '：').fontSize(13).fontColor('#9E9E9E')
      Text(valueText.length > 0 ? valueText : '-')
        .fontSize(13)
        .fontColor('#333333')
        .layoutWeight(1)
    }
    .width('100%')
    .alignItems(VerticalAlign.Top)
    .padding({ top: 5, bottom: 5 })
  }

  @Builder
  timelineRow(item: DtTimelineItem) {
    Row() {
      Column() {
        Circle().width(10).height(10).fill(item.dotColor)
      }
      .width(18)
      .alignItems(HorizontalAlign.Center)
      .padding({ top: 4 })

      Column() {
        if (item.subtitle.length > 0) {
          Text(item.subtitle).fontSize(12).fontColor('#9E9E9E')
        }
        Text(item.primary).fontSize(14).fontColor('#333333').margin({ top: 2 })
        if (item.extra.length > 0) {
          Text(item.extra).fontSize(11).fontColor('#666666').margin({ top: 2 })
        }
        if (item.images.length > 0) {
          Flex({ wrap: FlexWrap.Wrap }) {
            ForEach(item.images, (att: DtAttachment, index: number) => {
              Image(this.imageSrc(att))
                .width(120)
                .height(120)
                .objectFit(ImageFit.Cover)
                .borderRadius(4)
                .margin({ top: 6, right: 6 })
                .onClick(() => {
                  this.showBig(this.imageSrc(att));
                })
            }, (att: DtAttachment, index: number) => att.link + index.toString())
          }
          .width('100%')
        }
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
      .padding({ left: 10, bottom: 16 })
      .border({ width: { left: 2 }, color: { left: '#EEEEEE' } })
    }
    .width('100%')
    .alignItems(VerticalAlign.Top)
  }

  @Builder
  footerBar() {
    Row() {
      if (this.detail.need_report === 1 && this.detail.report_time.length === 0) {
        Button('请假信息二维码')
          .layoutWeight(3)
          .height(55)
          .fontSize(16)
          .fontColor('#1976D2')
          .backgroundColor(Color.White)
          .onClick(() => {
            this.showQrCode();
          })
        Button('销假')
          .layoutWeight(2)
          .height(55)
          .fontSize(16)
          .fontColor(Color.White)
          .backgroundColor('#1976D2')
          .onClick(() => {
            ToastUtil.info('销假功能开发中');
          })
      } else {
        Button('请假信息二维码')
          .width('100%')
          .height(55)
          .fontSize(16)
          .fontColor('#1976D2')
          .backgroundColor(Color.White)
          .onClick(() => {
            this.showQrCode();
          })
      }
    }
    .width('100%')
    .border({ width: { top: 1 }, color: { top: '#E0E0E0' } })
  }

  @Builder
  bigPicOverlay() {
    Stack({ alignContent: Alignment.Center }) {
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('#000000')
      Image(this.bigPicUrl)
        .width('100%')
        .objectFit(ImageFit.Contain)
    }
    .width('100%')
    .height('100%')
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
    .onClick(() => {
      this.closeBig();
    })
  }

  @Builder
  qrOverlay() {
    Stack({ alignContent: Alignment.Center }) {
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('#66000000')
        .onClick(() => {
          this.closeQr();
        })

      Column() {
        Text('请假信息二维码')
          .fontSize(17)
          .fontColor('#1A1A1A')
          .fontWeight(FontWeight.Bold)

        if (this.qrLoading && this.qrText.length === 0) {
          Column() {
            LoadingProgress().width(44).height(44).color('#1976D2')
            Text('二维码加载中...').fontSize(13).fontColor('#9E9E9E').margin({ top: 10 })
          }
          .width(240)
          .height(240)
          .justifyContent(FlexAlign.Center)
          .margin({ top: 16 })
        } else if (this.qrText.length > 0) {
          QRCode(this.qrText)
            .width(240)
            .height(240)
            .color('#1A1A1A')
            .backgroundColor('#FFFFFF')
            .margin({ top: 16 })
        } else {
          Column() {
            Text('二维码暂不可用').fontSize(13).fontColor('#9E9E9E')
          }
          .width(240)
          .height(240)
          .justifyContent(FlexAlign.Center)
          .margin({ top: 16 })
        }

        Text('向门岗或教师出示此码')
          .fontSize(12)
          .fontColor('#9E9E9E')
          .margin({ top: 10 })

        Button('关闭')
          .width('100%')
          .height(44)
          .margin({ top: 16 })
          .fontColor('#1976D2')
          .backgroundColor('#1A1976D2')
          .onClick(() => {
            this.closeQr();
          })
      }
      .padding(20)
      .width(300)
      .backgroundColor('#F2FFFFFF')
      .backgroundBlurStyle(BlurStyle.Thick)
      .borderRadius(24)
      .border({ width: 1, color: '#99FFFFFF' })
      .shadow({ radius: 32, color: '#3D000000', offsetY: 16 })
      .transition(TransitionEffect.scale({ x: 0.9, y: 0.9 })
        .combine(TransitionEffect.OPACITY)
        .animation({ duration: 240, curve: Curve.EaseOut }))
    }
    .width('100%')
    .height('100%')
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
    .transition(TransitionEffect.OPACITY.animation({ duration: 180 }))
  }
}

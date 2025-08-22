import { RouterUtils } from '../utils/RouterUtils'
import { ManagerType, ManageVM } from '../viewmoduls/ManagerMentVM'
import { RouterTypeVM } from '../viewmoduls/RouterTypeVM'
import { promptAction, router } from '@kit.ArkUI'
import { NumberUtil, PreferencesUtil } from '@q/harmony-utils'
import { PreferenceFlag } from '../utils/PreferenceCount'

export interface photoInfoData {
  imgUrl: ResourceStr
}
export  interface  MeSize{
  totalSize: number
  userSize: number
}
@Preview
@Component
export struct ManageView {
  @Prop totalMemGB: number /* 总内存 */
  @State usedMemGB: number = 0 /* 使用内存*/
  /* 图片总大小 */
  @State managerInfo: ManageVM[] = [
    {
      text: '文档',
      id: '01',
      color: '#70da98'
    },
    {
      text: '音乐',
      id: '02',
      color: '#3078ff'
    },
    {
      text: '图片',
      id: '03',
      color: '#6ba8f8'
    },
    {
      text: '安装包',
      id: '04',
      color: '#fe9b72'
    },
    {
      text: '视频',
      id: '05',
      color: '#f7bd69'
    },
    {
      text: '压缩包',
      id: '06',
      color: '#21bb5d'
    },
  ] //资源分类数据
  @State managerTypeInfo: ManagerType[] = [
    {
      img: $r('app.media.background'),
      text: '图片',
      subText: 'Image',
      id: '01'
    },
    {
      img: $r('app.media.background'),
      text: '视频',
      subText: 'Video',
      id: '02'
    },
    {
      img: $r('app.media.background'),
      text: '音乐',
      subText: 'Music',
      id: '03'
    },
    {
      img: $r('app.media.background'),
      text: '文档',
      subText: 'File',
      id: '04'
    },
    {
      img: $r('app.media.background'),
      text: '安装包',
      subText: 'Install...',
      id: '05'
    },
    {
      img: $r('app.media.background'),
      text: '压缩包',
      subText: 'Compr...',
      id: '06'
    },
  ] //文件分类数据
  @State imgUris: ResourceStr[] = [
    $r('app.media.image1'),
    $r('app.media.image2'),
    $r('app.media.image3'),
    $r('app.media.image4'),
  ];
  private swiperController: SwiperController = new SwiperController();
  @State photoSize: number = 0
  @State videoSize: number = 0
  @State documentSize: number = 0
  @State audioSize: number = 0
  @State zipSize: number = 0

  getDocumentSize(id: string): number {
    switch (id) {
      case '01':
        return this.documentSize;
      case '02':
        return this.audioSize;
      case '03':
        return this.photoSize;
      case '04':
        return 0;
      case '05':
        return this.videoSize;
      case '06':
        return this.zipSize;
      default:
        return 0;
    }
  }

  build() {
    Scroll() {
      Column() {
        /**
         * 顶部标题
         */
        Row() {
          Text('手机文件管理')
            .fontColor(Color.White)
            .fontSize(19)
            .fontWeight(600)
        }
        .width('100%')
        .height(100)
        .alignItems(VerticalAlign.Center)
        .justifyContent(FlexAlign.Center)

        /**
         * 内容区域
         */
        Column() {
          Row() {
            Text('手机存储')
              .margin({ left: 10 })
              .fontWeight(600)
            if (this.usedMemGB >= 1) {
              Text(`${this.usedMemGB.toFixed(3)}GB/${this.totalMemGB.toFixed(2)}GB`)
                .margin({ right: 20 })
                .fontWeight(600)
            } else {
              Text(`${this.usedMemGB * 1000}MB/${this.totalMemGB.toFixed(2)}GB`)
                .margin({ right: 20 })
                .fontWeight(600)
            }

          }
          .margin({ top: 20 })
          .width('100%')
          .justifyContent(FlexAlign.SpaceBetween)
          .onClick(() => {
            let param  = {
              totalSize: this.totalMemGB,
              userSize: this.usedMemGB
            } as MeSize
            RouterUtils.routerPush('MemoryPage', param)
          })

          // 每个文件选中之后所占内存大小
          Row() {
            ForEach(this.managerInfo, (item: ManageVM) => {
              Column({ space: 10 }) {
                Text(this.getDocumentSize(item.id).toString() + 'MB')
                  .fontSize(11)
                  .fontColor(item.color)
                Text()
                  .width(30)
                  .height(10)
                  .borderRadius(3)
                  .backgroundColor(item.color)
                Text(item.text)
                  .fontSize(14)
              }
            })
          }
          .width('100%')
          .justifyContent(FlexAlign.SpaceAround)
          .margin({ top: 20 })

          /**
           * 资源分类区域
           */
          Swiper(this.swiperController) {
            ForEach(this.imgUris, (item: ResourceStr) => {
              Image(item)
                .width('98%')
                .height(200)
                .borderRadius(10)
                .margin({ top: 20 })
                .onClick(() => {
                  let param = { imgUrl: item } as photoInfoData
                  router.pushUrl({ url: 'pages/PicturePreviewPage', params: param })
                })
            })
          }
          .autoPlay(true)
          .loop(true)
          .interval(1500)

          /**
           * 文件分类区域
           */
          Text('文件分类')
            .width('100%')
            .margin({ left: 20, top: 20 })
            .fontWeight(600)
            .onClick(() => {
              /**
               * 用于测试功能页面
               */
              RouterUtils.routerPush('Page')
            })
          Grid() {
            ForEach(this.managerTypeInfo, (item: ManagerType) => {
              GridItem() {
                Row() {
                  Column({ space: 10 }) {
                    Text(item.text)
                      .fontSize(16)
                      .fontColor(Color.Black)
                      .margin({ top: 5 })
                    Text(item.subText)
                      .fontColor('#e0e3e5')
                      .fontSize(16)
                  }
                  .width('50%')
                  .alignItems(HorizontalAlign.Start)
                  .margin({ left: 15 })

                  Image(item.img)
                    .width(30)
                    .height(30)
                    .borderRadius(10)
                    .margin({ right: 15 })
                }
                .justifyContent(FlexAlign.SpaceBetween)
                .width(170)
                .height(80)
                .borderRadius(10)
                .backgroundColor('#f8fbff')
                .border({ width: 1, color: '#cedff7' })
                .onClick(() => {
                  if (item.id === '05') {
                    promptAction.showToast({ message: '暂时不支持此功能' })
                  }
                  RouterUtils.routerPush(RouterTypeVM.getRouterPage(item.id))
                })
              }
            })
          }
          .margin({ top: 20 })
          .columnsTemplate('1fr 1fr')
          .rowsGap(20)
          .columnsGap(15)
          .height(280)

        }
        .width('100%')
        .backgroundColor(Color.White)
        .layoutWeight(1)
        .borderRadius({ topLeft: 10, topRight: 10 })

        /**
         * 清除所有数据
         */
      }
      .width('100%')
      .backgroundColor('#60a0f9')
    }
    .width('100%')
    .onVisibleAreaChange([0.0, 1.0], async (isExpanding: boolean, currentRatio: number) => {
      if (isExpanding && currentRatio >= 1.0) {
        let photoResult = await PreferencesUtil.get(PreferenceFlag.GET_PHOTO_SIZE, 0) as number
        let videoResult = await PreferencesUtil.get(PreferenceFlag.GET_VIDEO_SIZE, 0) as number
        let documentSize = await PreferencesUtil.get(PreferenceFlag.GET_DOCUMENT_SIZE, 0) as number
        let audioSize = await PreferencesUtil.get(PreferenceFlag.GET_AUDIO_SIZE, 0) as number
        let zip = await PreferencesUtil.get(PreferenceFlag.GET_ZIP_DOCUMENT_SIZE, 0) as number
        if (NumberUtil.isNumber(photoResult)) {
          this.photoSize = photoResult
        } else {
          this.photoSize = 0
        }
        if (NumberUtil.isNumber(photoResult)) {
          this.videoSize = videoResult
        } else {
          this.videoSize = 0
        }
        if (NumberUtil.isNumber(photoResult)) {
          this.documentSize = documentSize
        } else {
          this.documentSize = 0
        }
        if (NumberUtil.isNumber(photoResult)) {
          this.audioSize = audioSize
        } else {
          this.audioSize = 0
        }
        if (NumberUtil.isNumber(photoResult)) {
          this.zipSize = zip
        } else {
          this.zipSize = 0
        }

        let usedMemGB = this.photoSize + this.videoSize + this.documentSize + this.audioSize + this.zipSize
        this.usedMemGB = (usedMemGB / 1000)
      }
    })
  }
}
import { RouterUtils } from '../utils/RouterUtils';
import { fileUri, picker } from '@kit.CoreFileKit';
import { ArrayUtil, PreferencesUtil } from '@q/harmony-utils';
import { PreferenceFlag } from '../utils/PreferenceCount';
import { common } from '@kit.AbilityKit';
import { BusinessError, zlib } from '@kit.BasicServicesKit';
import fs from '@ohos.file.fs';
import { GetDocumentSize } from '../utils/GetDocumentSizeUtil';
import { CustomDialogExampleTwo } from '../components/Dialog';

export interface photoInfo {
  img: string
}

export interface uriData {
  url: string
}

@Component
export struct PackageView {
  @State videoList: string[] = [];
  @Prop photoList: string[]
  @State isSheet: boolean = false
  @State centerIndex: number = 0; // 当前居中视频索引（用于自动播放逻辑）
  @State selectedFiles: string[] = []
  @State isUploading: boolean = false
  @State uploadProgress: number = 0
  @State fileName: string[] = []
  @State imageIndex: number = -1
  dialogController: CustomDialogController | null = new CustomDialogController({
    builder: CustomDialogExampleTwo({
      confirm: () => {
        this.selectedFiles.filter((item: string, index: number) => {
          return index !== this.imageIndex
        })
      },
    }),
    autoCancel: true,
    onWillDismiss: (dismissDialogAction: DismissDialogAction) => {
      console.info(`reason= ${dismissDialogAction.reason}`);
      console.info('dialog onWillDismiss');
      if (dismissDialogAction.reason == DismissReason.PRESS_BACK) {
        dismissDialogAction.dismiss();
      }
      if (dismissDialogAction.reason == DismissReason.TOUCH_OUTSIDE) {
        dismissDialogAction.dismiss();
      }
    },
    alignment: DialogAlignment.Bottom,
    offset: { dx: 0, dy: -20 },
    gridCount: 4,
    customStyle: false,
    cornerRadius: 10,
  })
  async aboutToAppear() {
    if (ArrayUtil.isEmpty(this.fileName)) {
      this.fileName = await PreferencesUtil.get(PreferenceFlag.PREFERENCE_COUNT_PACKAGE_NAME_ARRAY, []) as string[]
    }
    if (ArrayUtil.isEmpty(this.selectedFiles)) {
      this.selectedFiles = await PreferencesUtil.get(PreferenceFlag.PREFERENCE_COUNT_PACKAGE_ARRAY, []) as string[]
    }
  }
  // 选择文件
  private async selectFiles() {
    try {
      let documentSelectOptions: picker.DocumentSelectOptions = {
        maxSelectNumber: 10
      }
      documentSelectOptions.fileSuffixFilters = ['zip', 'rar']
      let uris: string[] = [];
      let context = getContext(this) as common.Context; // 请确保 getContext(this) 返回结果为 UIAbilityContext
      // 创建文件选择器实例
      const documentViewPicker = new picker.DocumentViewPicker(context);
      documentViewPicker.select(documentSelectOptions).then((documentSelectResult: Array<string>) => {
        //文件选择成功后，返回被选中文档的uri结果集。
        uris = documentSelectResult;
        PreferencesUtil.put(PreferenceFlag.PREFERENCE_COUNT_PACKAGE_ARRAY, uris)
        this.selectedFiles = uris
        let fileSizeArray = this.selectedFiles.map((item: string) => {
          return GetDocumentSize.getDocumentSize(item);
        })
        let sum = fileSizeArray.reduce((accumulator, currentValue) => accumulator + currentValue, 0);
        PreferencesUtil.put(PreferenceFlag.GET_ZIP_DOCUMENT_SIZE, sum)
        let result = uris.map((item) => {
          return this.getFileInfo(item)
        })
        this.fileName.push(...result)
        PreferencesUtil.put(PreferenceFlag.PREFERENCE_COUNT_PACKAGE_NAME_ARRAY, this.fileName)
      }).catch((err: BusinessError) => {
      })
    } catch (err) {
      console.error('文件选择失败:', JSON.stringify(err))
    }
  }
  // 获取文件信息
  private getFileInfo(uri: string): string {
    try {
      // 从URI中提取文件名
      const fileName = uri.substring(uri.lastIndexOf('/') + 1) || '未知文件'
      return fileName;
    } catch (err) {
      console.error('获取文件信息失败:', JSON.stringify(err))
      return '错误文件'
    }
  }
  /**
   * 解压 压缩包存入沙箱
   */
  getSandboxPath(uri: string): string {
    try {
      return fileUri.getUriFromPath(uri); // 返回沙箱路径，如：/data/storage/el2/base/files/xxx.zip
    } catch (err) {
      console.error(`路径转换失败: ${err.code}, ${err.message}`);
      return '错误';
    }
  }

  async ensureDir(dirPath: string): Promise<void> {
    try {
      await fs.access(dirPath); // 检查目录是否存在
    } catch {
      await fs.mkdir(dirPath); // 不存在则创建
    }
  }

  async unzipFile(zipPath: string, outputDir: string) {
    try {
      const options: zlib.Options = {
        level: zlib.CompressLevel.COMPRESS_LEVEL_DEFAULT_COMPRESSION,
      };

      await zlib.decompressFile(zipPath, outputDir, options);
      console.log(`解压成功，目录: ${outputDir}`);
    } catch (err) {
      const error = err as BusinessError;
      console.error(`解压失败: ${error.code}, ${error.message}`);
    }
  }

  async onUnzipClick(zipUri: string) {
    try {
      // 转换URI为沙箱路径
      const zipPath = await this.getSandboxPath(zipUri);
      const outputDir = `${getContext().filesDir}/unzipped`;

      // 创建解压目录
      await this.ensureDir(outputDir);

      // 执行解压
      await this.unzipFile(zipPath, outputDir);

      // 读取解压后的文件列表
      const files = await fs.listFile(outputDir);
    } catch (err) {
    }
  }

  /**
   * 标题
   */
  @Builder
  titleBuilder() {
    Column() {
      Row() {
        Image($r('app.media.back'))
          .margin({ left: 15 })
          .width(20)
          .onClick(() => {
            RouterUtils.routerBack()
          })
        Text('压缩包')
        Text('编辑').margin({ right: 15 })
          .onClick(() => {
            this.isSheet = true
          })
      }
      .margin({ top: 45 })
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween)
    }
    .backgroundColor(Color.White)
    .height(100)
    .width('100%')
  }

  /**
   * 无图片是显示的页面
   */
  @Builder
  NoVideo() {
    Column({ space: 40 }) {
      Image($r('app.media.add'))
        .width(70)
        .fillColor('#e7e7e7')
      Text('点击添加压缩包')
        .fontColor('#e8e8e8')
    }
    .onClick(() => {
      //   todo 拉起本地上册并添加图片
      this.selectFiles()
    })
    .border({ width: 1, color: '#e7e7e7', style: BorderStyle.Dashed })
    .width(280)
    .height(200)
    .margin({ top: 200 })
    .alignItems(HorizontalAlign.Center)
    .justifyContent(FlexAlign.Center)
  }

  /**
   * 图片列表
   */
  @Builder
  DocumentList() {
    Column({ space: 5 }) {
      ForEach(this.selectedFiles, (item: string, index: number) => {
        Row({ space: 20 }) {
          Image($r('app.media.document'))
            .width(30)
            .margin({ left: 15 })
          Text(this.fileName[index])
            .margin({ right: 15 })
        }
        .width('100%')
        .margin({ top: 10 })
        .gesture(
          // 绑定可以重复触发的LongPressGesture
          LongPressGesture({ repeat: true })
            .onAction((event: GestureEvent | undefined) => {
              this.imageIndex = index
              this.dialogController?.open()
            })
        )
        .onClick(() => {
          /**
           *  解压文件夹
           */
          this.onUnzipClick(item)
        })
        .height(50)
        .alignItems(VerticalAlign.Center)
      })
    }
  }

  /**
   * 半模态弹窗
   */
  @Builder
  bindBuilder() {
    Column({ space: 20 }) {
      Text('添加压缩包')
        .onClick(() => {
          this.isSheet = false

        })
      Text('取消')
        .onClick(() => {
          this.isSheet = false
        })
    }
    .width('100%')
    .height(100)
  }

  build() {
    Column() {
      /**
       * 导航栏
       */
      this.titleBuilder()
      if (this.selectedFiles.length === 0) {
        this.NoVideo()
      } else {
        this.DocumentList()
      }
    }
    .bindSheet(this.isSheet, this.bindBuilder(),
      { height: 100, width: '100%', showClose: false })
    .height('100%')
    .width('100%')
    .backgroundColor('#f7f7f7')
  }
}
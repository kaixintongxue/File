import { RouterUtils } from '../utils/RouterUtils';
import { BusinessError } from '@kit.BasicServicesKit';
import { picker } from '@kit.CoreFileKit';
import { common } from '@kit.AbilityKit';
import { ArrayUtil, PreferencesUtil } from '@q/harmony-utils';
import { PreferenceFlag } from '../utils/PreferenceCount';
import { filePreview } from '@kit.PreviewKit';
import { GetDocumentSize } from '../utils/GetDocumentSizeUtil';
import promptAction from '@ohos.promptAction';

export interface photoInfo {
  img: string
}

interface FileInfo {
  name: string
  uri: string
  size: number
}

export enum fileType {
  image = 'image',
  video = 'video',
  document = 'document',
  audio = 'audio'
}

@Component
export struct DocumentView {
  @State videoList: string[] = [];
  @Prop photoList: string[]
  @State isSheet: boolean = false
  @State centerIndex: number = 0; // 当前居中视频索引（用于自动播放逻辑）
  @State selectedFiles: string[] = []
  @State isUploading: boolean = false
  @State uploadProgress: number = 0
  @State fileName: string[] = []

  async aboutToAppear() {
    if (ArrayUtil.isEmpty(this.fileName)) {
      this.fileName = await PreferencesUtil.get(PreferenceFlag.PREFERENCE_COUNT_DOCUMENT_NAME_ARRAY, []) as string[]
    }
    if (ArrayUtil.isEmpty(this.selectedFiles)) {
      this.selectedFiles = await PreferencesUtil.get(PreferenceFlag.PREFERENCE_COUNT_DOCUMENT_ARRAY, []) as string[]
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
        Text('文档')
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
  NoPhoto() {
    Column({ space: 40 }) {
      Image($r('app.media.add'))
        .width(70)
        .fillColor('#e7e7e7')
      Text('点击添加文档')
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
        .onClick(() => {
          /**
           * 预览文件
           */
          this.previewDocument(item, this.fileName[index])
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
      Text('添加文件')
        .onClick(() => {
          this.selectFiles()
          this.isSheet = false
        })
      Text('取消')
        .onClick(() => {
          this.isSheet = false
        })
    }
    .justifyContent(FlexAlign.Center)
    .width('100%')
    .height(100)
  }

  // 选择文件
  private async selectFiles() {
    try {
      let documentSelectOptions: picker.DocumentSelectOptions = {
        maxSelectNumber: 10
      }
      let uris: string[] = [];
      let context = getContext(this) as common.Context; // 请确保 getContext(this) 返回结果为 UIAbilityContext
      let selectResult: picker.PhotoSelectResult
      // 创建文件选择器实例
      const documentViewPicker = new picker.DocumentViewPicker(context);
      documentViewPicker.select(documentSelectOptions).then((documentSelectResult: Array<string>) => {
        //文件选择成功后，返回被选中文档的uri结果集。
        uris = documentSelectResult;
        PreferencesUtil.put(PreferenceFlag.PREFERENCE_COUNT_DOCUMENT_ARRAY, uris)
        this.selectedFiles = uris
        let fileSizeArray = this.selectedFiles.map((item: string) => {
          return GetDocumentSize.getDocumentSize(item);
        })
        let sum = fileSizeArray.reduce((accumulator, currentValue) => accumulator + currentValue, 0);
        PreferencesUtil.put(PreferenceFlag.GET_DOCUMENT_SIZE, sum)
        let result = uris.map((item) => {
          return this.getFileInfo(item)
        })
        this.fileName.push(...result)
        PreferencesUtil.put(PreferenceFlag.PREFERENCE_COUNT_DOCUMENT_NAME_ARRAY, this.fileName)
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

  previewDocument(uri: string, name: string) {
    let uiContext = this.getUIContext().getHostContext() as Context;
    let displayInfo: filePreview.DisplayInfo = {
      x: 100,
      y: 100,
      width: 800,
      height: 800
    };
    let fileInfo: filePreview.PreviewInfo = {
      title: name,
      uri: uri,
      mimeType: 'text/plain'
    };
    filePreview.openPreview(uiContext, fileInfo, displayInfo).then(() => {
      console.info('Succeeded in opening preview');
    }).catch((err: BusinessError) => {
      console.error(`Failed to open preview, err.code = ${err.code}, err.message = ${err.message}`);
    });
  }

  build() {
    Column() {
      /**
       * 导航栏
       */
      this.titleBuilder()
      if (this.selectedFiles.length === 0) {
        this.NoPhoto()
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
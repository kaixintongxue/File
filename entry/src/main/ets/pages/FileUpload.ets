import { router } from '@kit.ArkUI'
import { GetDocumentSize } from '../utils/GetDocumentSizeUtil';
import { selectFiles } from '../utils/SelectFilesUtil';
import { FileInfo, fileType } from '../viewmodels/FileModel';
import { fileUri } from '@kit.CoreFileKit';
import { fileTransferManager } from '../utils/FileTransferManagerUtil';
import { sendMsg } from '../utils/TcpClient';


// 颜色常量
const COLOR_LIGHT_GRAY = '#CCCCCC';
const COLOR_PRIMARY_BLUE = '#007AFF';
// 文本常量
const TEXT_UPLOADING = '上传中...';
const TEXT_START_UPLOAD = '开始上传';



@Entry
@Component
struct FileUpload {
  @State selectedFiles: FileInfo[] = [] // 已选文件列表
  @State isUploading: boolean = false
  @State uploadProgress: number = 0
  @State filePickerPath : string[] = [] // 获取到的资源路径文件路径


  build() {
    Column() {
      // 标题栏
      Row() {
        Button('返回')
          .onClick(() => {
            router.back()
          })
          .backgroundColor(Color.Transparent)
          .fontColor('#007AFF')

        Blank()

        Text('文件上传')
          .fontSize(18)
          .fontWeight(FontWeight.Medium)

        Blank()

        Text('')
          .width(50)
      }
      .width('100%')
      .height(56)
      .padding({ left: 16, right: 16 })
      .justifyContent(FlexAlign.SpaceBetween)
      .alignItems(VerticalAlign.Center)

      Divider()
        .color('#E5E5E5')

      // 文件选择区域
      Column() {
        Text('选择要上传的文件')
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .margin({ bottom: 20 })

        // 文件类型选择按钮
        Row() {
          Button('图片')
            .onClick(async () => {
              this.handleFiles(fileType.image)
            })
            .backgroundColor('#007AFF')
            .borderRadius(8)
            .margin({ right: 10 })

          Button('视频')
            .onClick(async () => {
              this.handleFiles(fileType.video)
            })
            .backgroundColor('#34C759')
            .borderRadius(8)
            .margin({ right: 10 })

          Button('文档')
            .onClick(async () => {
              this.handleFiles(fileType.document)
            })
            .backgroundColor('#FF9500')
            .borderRadius(8)
        }
        .justifyContent(FlexAlign.Center)
        .margin({ bottom: 30 })


        Button('音频')
          .onClick(async () => {
            this.handleFiles(fileType.audio)
          })
          .backgroundColor('#5856D6')
          .borderRadius(8)
          .width(200)
      }
      .padding(20)
      .justifyContent(FlexAlign.Center)

      // 已选文件列表
      if (this.selectedFiles.length > 0) {
        Column() {
          Text(`已选择 ${this.selectedFiles.length} 个文件`)
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .margin({ bottom: 10 })

          List() {
            ForEach(this.selectedFiles, (file: FileInfo, index: number) => {
              ListItem() {
                Row() {
                  Column() {
                    Text(file.name)
                      .fontSize(14)
                      .fontWeight(FontWeight.Medium)
                      .maxLines(1)
                      .textOverflow({ overflow: TextOverflow.Ellipsis })

                    Text(`${this.formatFileSize(file.size)} • ${file.type}`)
                      .fontSize(12)
                      .fontColor('#666666')
                      .margin({ top: 4 })
                  }
                  .alignItems(HorizontalAlign.Start)
                  .layoutWeight(1)

                  Button('删除')
                    .onClick(() => {
                      this.removeFile(index)
                    })
                    .backgroundColor('#FF3B30')
                    .fontSize(12)
                    .borderRadius(4)
                    .padding({ left: 8, right: 8, top: 4, bottom: 4 })
                }
                .width('100%')
                .padding(12)
                .backgroundColor('#F8F8F8')
                .borderRadius(8)
                .margin({ bottom: 8 })
              }
            })
          }
          .width('100%')

          // 上传按钮
          Button(this.isUploading ? TEXT_UPLOADING : TEXT_START_UPLOAD)
            .onClick(() => {
              this.startUpload()
            })
            .enabled(!this.isUploading && this.selectedFiles.length > 0)
            .backgroundColor(this.isUploading ? COLOR_LIGHT_GRAY : COLOR_PRIMARY_BLUE)
            .borderRadius(8)
            .width('100%')
            .margin({ top: 20 })

          // 上传进度
          if (this.isUploading) {
            Column() {
              Progress({ value: this.uploadProgress, total: 100, type: ProgressType.Linear })
                .width('100%')
                .margin({ top: 10 })

              Text(`${this.uploadProgress}%`)
                .fontSize(12)
                .fontColor('#666666')
                .margin({ top: 5 })
            }
          }
        }
        .padding(20)
        .width('100%')
      }

      Blank()
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#FFFFFF')
  }

  // 文件处理
  private async handleFiles(type:string) {
    // 获取文件列表
    this.filePickerPath = await selectFiles.getFiles(type)
    for (let i = 0; i < this.filePickerPath.length; i++) {
      const fileInfo = await this.getFileInfo(this.filePickerPath[i], type)
      if (fileInfo) {
        this.selectedFiles.push(fileInfo)
      }
    }
  }

  // 获取文件信息
  private async getFileInfo(uri: string, type: string): Promise<FileInfo | null> {
    try {
      // 将从文件选择器获取的uri ASCII码格式转化为字符串
      // 转换为可用路径
      const path: string = new fileUri.FileUri(uri).path;

      // 从URI中提取文件名
      const fileName = path.substring(path.lastIndexOf('/') + 1) || '未知文件'

      return {
        name: fileName,
        uri: uri,
        size: this.getFileSize(uri, type), // 模拟文件大小
        type: type
      }
    } catch (err) {
      console.error('获取文件信息失败:', JSON.stringify(err))
      return null
    }
  }

  getFileSize(uri: string, type: string){
    switch ( type){
      case fileType.image:
        return GetDocumentSize.getImageSize(uri)
      case fileType.video:
        return GetDocumentSize.getVideoSize(uri)
      case fileType.document:
        return GetDocumentSize.getDocumentSize(uri)
      case fileType.audio:
        return GetDocumentSize.getAudioSize(uri)
      default:
        return 0
    }
  }

  // 移除文件
  private removeFile(index: number) {
    this.selectedFiles.splice(index, 1)
  }

  // 格式化文件大小
  private formatFileSize(bytes: number): string {
    if (bytes < 1000) return `${bytes} B`
    if (bytes < 1000 * 1000) return `${(bytes / 1000).toFixed(1)} KB`
    if (bytes < 1000 * 1000 * 1000) return `${(bytes / (1000 * 1000)).toFixed(1)} MB`
    return `${(bytes / (1000 * 1000 * 1000)).toFixed(1)} GB`
  }


  // 开始上传 - 跳转到设备发现页面
  private async startUpload() {
    if (this.selectedFiles.length === 0) {
      console.warn('没有选择文件');
      return;
    }
    
    this.isUploading = true;
    this.uploadProgress = 0;
    
    try {
      console.log(`准备传输 ${this.selectedFiles.length} 个文件到目标设备`);
      if(this.selectedFiles[0]){
        // 设置发送端进度回调
        fileTransferManager.setProgressCallback((fileName, progress) => {
          console.log(`正在传输文件 ${fileName} (${progress}%)`);
          this.uploadProgress = Math.round(progress);
        });

        for (let i = 0; i < this.selectedFiles.length; i++){
          await fileTransferManager.sendFile(this.selectedFiles[i]);
        }

        // 传输完成
        this.isUploading = false;
        this.uploadProgress = 100;
      }
    } catch (err) {
      console.error('文件传输失败:', JSON.stringify(err));
      this.isUploading = false;
      this.uploadProgress = 0;
    }
  }
}
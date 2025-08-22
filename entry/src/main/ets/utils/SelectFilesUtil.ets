import { picker } from "@kit.CoreFileKit";
import { common } from "@kit.AbilityKit";
import { fileType } from "../viewmodels/FileModel";

// 拉起文件选择器
export class SelectFiles{
  private filePickerPath : string[] = []
  // 选择文件
  async getFiles(type: string) {
    try {
      // 选择文件参数
      let documentSelectOptions: picker.DocumentSelectOptions = {
        maxSelectNumber: 10
      }
      // 图片选择参数
      let photoSelectOptions: picker.PhotoSelectOptions = {
        MIMEType: picker.PhotoViewMIMETypes.IMAGE_TYPE,
        maxSelectNumber: 10
      }
      // 视频选择参数
      let videoSelectOptions: picker.PhotoSelectOptions = {
        MIMEType: picker.PhotoViewMIMETypes.VIDEO_TYPE,
        maxSelectNumber: 5
      }
      // 音频选择参数
      let audioSelectOptions = new picker.AudioSelectOptions();

      let context = getContext(this) as common.Context;
      // 创建图片选择器实例
      let photoPicker = new picker.PhotoViewPicker()
      // 创建文件选择器实例
      const documentViewPicker = new picker.DocumentViewPicker(context);
      // 创建音频选择器实例
      let audioViewPicker = new picker.AudioViewPicker(context);
      // 接收选择器结果
      let selectResult:  picker.PhotoSelectResult

      switch (type) {
        //  图片
        case fileType.image:
          selectResult = await photoPicker.select(photoSelectOptions)
          this.filePickerPath = selectResult.photoUris
          break;
        // 视频
        case fileType.video:
          selectResult = await photoPicker.select(videoSelectOptions)
          this.filePickerPath = selectResult.photoUris
          break;
        // 文档
        case fileType.document:
          this.filePickerPath = await documentViewPicker.select(documentSelectOptions)
          break;
        // 音频
        case fileType.audio:
          this.filePickerPath = await audioViewPicker.select(audioSelectOptions)
          break;
      }
    } catch (err) {
      console.error('文件选择失败:', JSON.stringify(err))
    }

    return this.filePickerPath
  }
}

export const selectFiles = new SelectFiles();
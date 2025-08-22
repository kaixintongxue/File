import fs from '@ohos.file.fs';
import { fileUri } from '@kit.CoreFileKit';

export class GetDocumentSize {
  /*
   * 获取所有图片大小
   * */
  static getImageSize(uri: string): number {
    try {
      let fileUriObject = new fileUri.FileUri(uri);
      let sandboxPath = fileUriObject.path;
      const file = fs.openSync(sandboxPath, fs.OpenMode.READ_ONLY);
      const stat = fs.statSync(sandboxPath); // 获取文件状态信息
      fs.closeSync(file.fd);
      return Number((String(stat.size / 1000 / 1000).replace(/(\.\d{2})\d*/, "$1")));
    } catch (err) {
      console.error(`获取文件大小失败: ${err.code}, ${err.message}`);
      return 0;
    }
  }
  /*
   * 获取所有视频大小
   * */
  static getVideoSize(uri: string): number {
    try {
      let fileUriObject = new fileUri.FileUri(uri);
      let sandboxPath = fileUriObject.path;
      const file = fs.openSync(sandboxPath, fs.OpenMode.READ_ONLY);
      const stat = fs.statSync(sandboxPath); // 获取文件状态信息
      fs.closeSync(file.fd);
      return Number((String(stat.size / 1000 / 1000).replace(/(\.\d{2})\d*/, "$1")));
    } catch (err) {
      console.error(`获取文件大小失败: ${err.code}, ${err.message}`);
      return 0;
    }
  }
  /**
   * 获取所有文件大小
   */
  static getDocumentSize(uri: string): number {
    try {
      let fileUriObject = new fileUri.FileUri(uri);
      let sandboxPath = fileUriObject.path;
      const file = fs.openSync(sandboxPath, fs.OpenMode.READ_ONLY);
      const stat = fs.statSync(sandboxPath); // 获取文件状态信息
      fs.closeSync(file.fd);
      return Number((String(stat.size / 1000 / 1000).replace(/(\.\d{2})\d*/, "$1")));
    } catch (err) {
      console.error(`获取文件大小失败: ${err.code}, ${err.message}`);
      return 0;
    }
  }
  /**
   * 获取所有音频大小
   */
  static getAudioSize(uri: string): number {
    try {
      let fileUriObject = new fileUri.FileUri(uri);
      let sandboxPath = fileUriObject.path;
      const file = fs.openSync(sandboxPath, fs.OpenMode.READ_ONLY);
      const stat = fs.statSync(sandboxPath); // 获取文件状态信息
      fs.closeSync(file.fd);
      return Number((String(stat.size / 1000 / 1000).replace(/(\.\d{2})\d*/, "$1")));
    } catch (err) {
      console.error(`获取文件大小失败: ${err.code}, ${err.message}`);
      return 0;
    }
  }
}
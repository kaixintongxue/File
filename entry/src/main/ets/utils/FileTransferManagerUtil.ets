import { FileTransferProtocol,FileInfo } from "../viewmodels/FileModel";
import { sendMsg } from "./TcpClient";
import { fileIo } from "@kit.CoreFileKit";

// 实现分片传输
export class FileTransferManager {
  private chunkSize = 4096; // 8KB per chunk
  private onProgressCallback?: (fileName: string, progress: number) => void;
  
  // 设置进度回调
  setProgressCallback(callback: (fileName: string, progress: number) => void): void {
    this.onProgressCallback = callback;
  }
  
  // 发送文件
  async sendFile(FileInfo: FileInfo): Promise<void> {
    try {
      // 1. 读取文件信息
      const fileName = FileInfo.name;
      const fileData = this.readFileAsArrayBuffer(FileInfo);

      // 添加null检查
      if (!fileData) {
        console.error('文件读取失败，无法发送文件:', fileName);
        throw new Error(`文件读取失败: ${fileName}`);
      }

      const fileSize = FileInfo.size;
      const fileType = this.getFileType(fileName);
      const totalChunks = Math.ceil(fileSize / this.chunkSize);

      const obj = {
        type: 'file_info',
        fileName,
        fileSize,
        fileType,
        totalChunks,
        chunkSize: this.chunkSize,
        chunkIndex: 0
      } as FileTransferProtocol;

      // 2. 发送文件信息
      await sendMsg(obj)

      // 3. 分片发送
      for (let i = 0; i < totalChunks; i++) {
        const start = i * this.chunkSize;
        const end = Math.min(start + this.chunkSize, fileSize);
        const chunkData = fileData!.slice(start, end);

        const FileChunkObj = {
          type: 'file_chunk',
          fileName,
          fileSize,
          fileType,
          chunkIndex: i,
          totalChunks,
          chunkSize: chunkData.byteLength,
          chunkData
        } as FileTransferProtocol;

        // 发送文件块
        await sendMsg(FileChunkObj)

        // 更新进度
        const progress = ((i + 1) / totalChunks) * 100;
        this.onProgressCallback?.(fileName, progress);

        // 添加延迟避免发送过快
        await this.delay(10);
      }

      // 4. 发送完成信号
      const completeObj = {
        type: 'file_complete',
        fileName,
        fileSize,
        fileType,
        chunkIndex: 0,
        totalChunks,
        chunkSize: 0
      } as FileTransferProtocol;
      
      await sendMsg(completeObj);

    } catch (error) {
      console.error('文件发送失败:', JSON.stringify(error));
    }
  }

  // 修改readFileAsArrayBuffer方法
  readFileAsArrayBuffer(FileInfo: FileInfo): ArrayBuffer | null {
    try {
      const file = fileIo.openSync(FileInfo.uri, fileIo.OpenMode.READ_ONLY);

      // 打开文件
      const photoFile = fileIo.openSync(FileInfo.uri, fileIo.OpenMode.READ_ONLY)
      // 生成一个文件名
      const fileName = FileInfo.name
      // 生成一个文件路径
      const cachePath = getContext().cacheDir + '/' + fileName
      // 打开一个沙箱cache文件
      const cacheFile = fileIo.openSync(cachePath, fileIo.OpenMode.CREATE | fileIo.OpenMode.READ_WRITE)
      // 将相册文件拷贝到沙箱
      fileIo.copyFileSync(photoFile.fd, cacheFile.fd)
      // 关闭文件
      fileIo.closeSync(photoFile.fd)
      fileIo.closeSync(cacheFile.fd)


      const stat = fileIo.statSync(cachePath);

      if (stat.size === 0) {
        console.warn('文件大小为0:', cachePath);
        fileIo.closeSync(file.fd);
        return new ArrayBuffer(0);
      }

      const buffer = new ArrayBuffer(stat.size);
      const bytesRead = fileIo.readSync(file.fd, buffer);
      fileIo.closeSync(file.fd);

      if (bytesRead !== stat.size) {
        console.error('文件读取不完整:', cachePath);
        return null;
      }

      return buffer;
    } catch (error) {
      console.error('读取文件失败:', error);
      return null;
    }
  }

  // 获取文件MIME类型
  getFileType(fileName: string): string {
    const extension = fileName.split('.').pop()?.toLowerCase();
    const mimeTypes: Record<string, string> = {
      'jpg': 'image/jpeg',
      'jpeg': 'image/jpeg',
      'png': 'image/png',
      'gif': 'image/gif',
      'mp4': 'video/mp4',
      'avi': 'video/avi',
      'mp3': 'audio/mpeg',
      'wav': 'audio/wav',
      'pdf': 'application/pdf',
      'zip': 'application/zip',
      // 添加更多类型...
    };
    return mimeTypes[extension || ''] || 'application/octet-stream';
  }

  private delay(ms: number): Promise<void> {
    return new Promise(resolve => setTimeout(resolve, ms));
  }
}

export const fileTransferManager = new FileTransferManager();
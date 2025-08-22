import { FileInfo, FileTransferProtocol } from "../viewmodels/FileModel";
import { fileIo } from "@kit.CoreFileKit";
import { promptAction } from "@kit.ArkUI";
import { util } from "@kit.ArkTS";
import { PreferencesUtil } from "@pura/harmony-utils";

export class FileReceiver {
  private receivedChunks: Map<string, ArrayBuffer[]> = new Map(); // 存储接收到的文件块
  private fileInfoMap: Map<string, FileTransferProtocol> = new Map(); // 存储文件信息
  onReceiveProgress?: (fileName: string, progress: number) => void;
  private fileInfo : FileInfo[] = PreferencesUtil.getSync('fileInfo',[]) as  FileInfo[]

  // Base64转ArrayBuffer（鸿蒙版本）
  base64ToArrayBuffer(base64: string): ArrayBuffer {
    const helper = new util.Base64Helper();
    const uint8Array = helper.decodeSync(base64);
    return uint8Array.buffer;
  }

  // 接收文件消息
  handleFileMessage(data: string): void {
    try {
      const protocol: FileTransferProtocol = JSON.parse(data);

      // 处理Base64编码的ArrayBuffer（鸿蒙版本）
      if (protocol.isBase64 && protocol.chunkData) {
        protocol.chunkData = this.base64ToArrayBuffer(protocol.chunkData as string);
        protocol.isBase64 = false;
      }

      switch (protocol.type) {
        case 'file_info':
          this.handleFileInfo(protocol);
          break;
        case 'file_chunk':
          this.handleFileChunk(protocol);
          break;
        case 'file_complete':
          this.handleFileComplete(protocol);
          break;
      }
    } catch (error) {
      console.error('处理文件消息失败:', error);
    }
  }

  private handleFileInfo(protocol: FileTransferProtocol): void {
    const fileName = protocol.fileName;
    const fileSize = protocol.fileSize;
    const fileType = protocol.fileType;
    const totalChunks = protocol.totalChunks;

    // 初始化接收数组
    this.receivedChunks.set(fileName, new Array(totalChunks));
    this.fileInfoMap.set(fileName, protocol);

    console.log(`开始接收文件: ${fileName} (${fileSize} bytes, ${fileType})`);
    promptAction.showToast({
      message:`开始接收文件: ${fileName} (${fileSize} bytes, ${fileType})`
    })
  }

  private handleFileChunk(protocol: FileTransferProtocol): void {
    const fileName = protocol.fileName;
    const chunkIndex = protocol.chunkIndex;
    const chunkData = protocol.chunkData;

    if (!this.receivedChunks.has(fileName) || !chunkData) {
      return;
    }

    const chunks = this.receivedChunks.get(fileName)!;
    chunks[chunkIndex] = chunkData as ArrayBuffer;

    // 更新接收进度
    const fileInfo = this.fileInfoMap.get(fileName);
    if (fileInfo) {
      const receivedCount = chunks.filter(chunk => chunk).length;
      const progress = (receivedCount / fileInfo.totalChunks) * 100;
      this.onReceiveProgress?.(fileName, progress);
    }
  }

  private async handleFileComplete(protocol: FileTransferProtocol): Promise<void> {
    const fileName = protocol.fileName;
    const chunks = this.receivedChunks.get(fileName);
    const fileInfo = this.fileInfoMap.get(fileName);

    if (!chunks || !fileInfo) {
      console.error('文件信息不完整:', fileName);
      return;
    }

    // 检查数据完整性
    const missingChunks: number[] = [];
    for (let i = 0; i < fileInfo.totalChunks; i++) {
      if (!chunks[i]) {
        missingChunks.push(i);
      }
    }

    if (missingChunks.length > 0) {
      console.error(`文件 ${fileName} 缺失分片:`, missingChunks);
      promptAction.showToast({
        message: `文件接收失败: ${fileName} (缺失 ${missingChunks.length} 个分片)`
      });
      return;
    }

    try {
      // 合并文件块
      const completeFile = this.mergeChunks(chunks);

      // 验证文件大小
      if (completeFile.byteLength !== fileInfo.fileSize) {
        console.error(`文件大小不匹配: 期望 ${fileInfo.fileSize}, 实际 ${completeFile.byteLength}`);
        promptAction.showToast({
          message: `文件接收失败: ${fileName} (大小不匹配)`
        });
        return;
      }

      // 保存文件
      await this.saveFile(fileName, completeFile, fileInfo.fileType);

      // 清理临时数据
      this.receivedChunks.delete(fileName);
      this.fileInfoMap.delete(fileName);

      console.log(`文件接收完成: ${fileName}`);
      promptAction.showToast({
        message: `文件接收完成: ${fileName}`
      });
    } catch (error) {
      console.error('文件处理失败:', error);
      promptAction.showToast({
        message: `文件接收失败: ${fileName}`
      });
    }
  }

  private mergeChunks(chunks: ArrayBuffer[]): ArrayBuffer {
  // 过滤掉空的chunk（虽然前面已经检查过，但双重保险）
  const validChunks = chunks.filter(chunk => chunk && chunk.byteLength > 0);
  
  const totalSize = validChunks.reduce((sum, chunk) => sum + chunk.byteLength, 0);
  const result = new ArrayBuffer(totalSize);
  const resultView = new Uint8Array(result);
  
  let offset = 0;
  for (const chunk of validChunks) {
    const chunkView = new Uint8Array(chunk);
    resultView.set(chunkView, offset);
    offset += chunk.byteLength;
  }
  
  return result;
}

  private async saveFile(fileName: string, fileData: ArrayBuffer, fileType: string): Promise<void> {
    try {
      const context = getContext();
      const filesDir = context.filesDir;

      // 根据文件类型选择保存目录
      let saveDir = filesDir;
      if (fileType.startsWith('image/')) {
        saveDir = `${filesDir}/images`;
      } else if (fileType.startsWith('video/')) {
        saveDir = `${filesDir}/videos`;
      } else if (fileType.startsWith('audio/')) {
        saveDir = `${filesDir}/audios`;
      }

      // 创建目录
      if (!fileIo.accessSync(saveDir)) {
        fileIo.mkdirSync(saveDir);
      }

      const filePath = `${saveDir}/${fileName}`;
      const file = fileIo.openSync(filePath, fileIo.OpenMode.CREATE | fileIo.OpenMode.WRITE_ONLY);
      fileIo.writeSync(file.fd, fileData);
      fileIo.closeSync(file.fd);

      const fileInfo = {
        name: fileName,
        uri: filePath,
        type: fileType,
        size: fileData.byteLength
      } as FileInfo;

      this.fileInfo.push(fileInfo)

      PreferencesUtil.putSync('fileInfo', this.fileInfo)

      console.log(`文件已保存到: ${filePath}`);
    } catch (error) {
      console.error('保存文件失败:', error);
    }
  }
}

export const fileReceiver = new FileReceiver();
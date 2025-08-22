export enum fileType{
  image = 'image',
  video = 'video',
  document = 'document',
  audio = 'audio'
}

// 文件传输协议
export interface FileTransferProtocol {
  type: 'file_info' | 'file_chunk' | 'file_complete' | 'file_error';
  fileName: string;
  fileSize: number;
  fileType: string; // MIME类型
  chunkIndex: number;
  totalChunks: number;
  chunkSize: number;
  chunkData?: ArrayBuffer|string;
  checksum?: string; // 文件校验和
  isBase64?: boolean;
}

export interface FileInfo {
  name: string
  uri: string
  size: number
  type: string
}

export interface connectionInfo {
  ip: string;
  port: number;
  type: string
}
import { media } from "@kit.MediaKit";
import { BusinessError } from "@kit.BasicServicesKit";
import { audio } from "@kit.AudioKit";
import { FileUtil, StrUtil } from "@q/harmony-utils";
import { AudioLifecycle } from "../viewmoduls/AudioLifecycle";

export class AVPlayerUtil {
  private static avPlayer: media.AVPlayer;
  private static isSeek: boolean = true; // 用于区分模式是否支持seek操作
  public static duration: number = 0;
  public static currentTime: number = 0;
  public static seekTime: number = 0;
  public static lastSeekTime: number = 0;
  public static curSeekTime: number = 0;
  public static isSeeking: boolean = false;
  public static isReapt: boolean = false;
  public static playUrl: string = '';

  static async playAvPlayerWithCallback(url: string, lifeCircle: AudioLifecycle, isAutoPlay: boolean = true) {
    if (StrUtil.isEmpty(url)) {
      return;
    }
    // 确保之前的播放器实例被正确清理
    if (AVPlayerUtil.avPlayer) {
      try {
        await AVPlayerUtil.avPlayer.release()
      } catch (e) {
        console.log('释放播放器出错:', e);
      }
    }
    AVPlayerUtil.isSeek = true; // 支持seek操作
    AVPlayerUtil.avPlayer = await media.createAVPlayer();
    AVPlayerUtil.avPlayer.on('bufferingUpdate', (infoType: media.BufferingInfoType, value: number) => {
      console.info('bufferingUpdate called,and infoType value is:' + infoType + ', value is :' + value)
    });
    // error回调监听函数,当avPlayer在操作过程中出现错误时调用 reset接口触发重置流程
    AVPlayerUtil.avPlayer.on('error', (err: BusinessError) => {
      console.log('avplayererror', err);
      AVPlayerUtil.avPlayer.reset(); // 调用reset重置资源，触发idle状态
    });
    // 状态机变化回调函数
    AVPlayerUtil.avPlayer.on('stateChange', async (state: string, reason: media.StateChangeReason) => {
      switch (state) {
        case 'idle': // 成功调用reset接口后触发该状态机上报
          if (lifeCircle.idle) {
            lifeCircle.idle();
          }
          break;
        case 'initialized': // avplayer 设置播放源后触发该状态上报
          if (lifeCircle.initialized) {
            lifeCircle.initialized();
          }
          AVPlayerUtil.avPlayer.audioRendererInfo = {
            usage: audio.StreamUsage.STREAM_USAGE_MUSIC,
            rendererFlags: 0
          };
          AVPlayerUtil.avPlayer.prepare();
          break;
        case 'prepared': // prepare调用成功后上报该状态机
          if (lifeCircle.prepared) {
            lifeCircle.prepared();
          }
          if (isAutoPlay) {
            AVPlayerUtil.avPlayer.play(); // 调用播放接口开始播放
          }
          break;
        case 'playing': // play成功调用后触发该状态机上报
          if (lifeCircle.playing) {
            lifeCircle.playing();
          }
          break;
        case 'completed': // 播放结束后触发该状态机上报
          if (lifeCircle.completed) {
            lifeCircle.completed();
          }
          AVPlayerUtil.avPlayer.reset(); //调用播放结束接口
          break;
        case 'stopped': // stop接口成功调用后触发该状态机上报
          if (lifeCircle.stopped) {
            lifeCircle.stopped();
          }
          AVPlayerUtil.seekTime = 0;
          AVPlayerUtil.lastSeekTime = 0;
          AVPlayerUtil.curSeekTime = 0;
          if (lifeCircle.timeUpdate) {
            lifeCircle.timeUpdate(0)
          }
          break;
        case 'released':
          if (lifeCircle.released) {
            lifeCircle.released();
          }
          break;
        case 'reset':
          if (lifeCircle.reset) {
            lifeCircle.reset();
          }
          break;
        default:
          break;
      }
    });
    AVPlayerUtil.avPlayer.on('timeUpdate', (time: number) => {
      if (lifeCircle.timeUpdate) {
        console.log('qlx timeUpdate lll', time + ' ' + AVPlayerUtil.seekTime);
        lifeCircle.timeUpdate(time)
      }
    });
    AVPlayerUtil.avPlayer.on('durationUpdate', (duration: number) => {
      if (lifeCircle.durationUpdate) {
        lifeCircle.durationUpdate(duration);
      }
    });
    if (!url.startsWith('http')) {
      let localFile = FileUtil.openSync(url);
      AVPlayerUtil.avPlayer.fdSrc = { fd: localFile.fd } as media.AVFileDescriptor;
    } else {
      AVPlayerUtil.avPlayer.url = url;
    }
  }

  static seek(time: number) {
    if (AVPlayerUtil.avPlayer) {
      AVPlayerUtil.lastSeekTime = AVPlayerUtil.curSeekTime;
      AVPlayerUtil.seekTime = AVPlayerUtil.lastSeekTime;
      AVPlayerUtil.curSeekTime = time;
      AVPlayerUtil.isSeeking = true;
      AVPlayerUtil.avPlayer.seek(time);
    }
  }

  static setSpeed(speed: media.PlaybackSpeed) {
    if (AVPlayerUtil.avPlayer) {
      AVPlayerUtil.avPlayer.setSpeed(speed);
    }
  }

  // static async putUrl(url:  string) {
  //   if (!AVPlayerUtil.avPlayer) {
  //     AVPlayerUtil.avPlayer = await media.createAVPlayer();
  //   }
  //   AVPlayerUtil.avPlayer.url = url; //调用播放结束接口
  //   AVPlayerUtil.avPlayer.prepare();
  //   AVPlayerUtil.avPlayer.play();
  // }
  static stopAVPlayer() {
    if (AVPlayerUtil.avPlayer) {
      AVPlayerUtil.avPlayer.stop(); //调用播放结束接口
    }
  }

  static play() {
    if (AVPlayerUtil.avPlayer) {
      AVPlayerUtil.avPlayer.play()
    }
  }

  static getDuration() {
    if (AVPlayerUtil.avPlayer) {
      return AVPlayerUtil.avPlayer.duration;
    }
    return 0;
  }

  static pause() {
    if (AVPlayerUtil.avPlayer) {
      AVPlayerUtil.avPlayer.pause(); //调用播放暂停接口
    }
  }

  static continueAVPlayer() {
    if (AVPlayerUtil.avPlayer) {
      AVPlayerUtil.avPlayer.play(); //调用播放接口
    }
  }

  static prepareAVPlayer() {
    if (!AVPlayerUtil.avPlayer) {
      return
    }
    AVPlayerUtil.avPlayer.prepare();
  }

  static releaseAVPlayer() {
    if (AVPlayerUtil.avPlayer) {
      AVPlayerUtil.avPlayer.release(); //调用释放接口
    }
  }

  static async resetAVPlayer() {
    if (AVPlayerUtil.avPlayer) {
      AVPlayerUtil.duration = 0;
      AVPlayerUtil.seekTime = 0;
      AVPlayerUtil.lastSeekTime = 0;
      AVPlayerUtil.curSeekTime = 0;
      AVPlayerUtil.currentTime = 0;
      await AVPlayerUtil.avPlayer.reset(); //重置接口
    }
  }

  static setSurfaceId(surfaceID: string) {
    if (AVPlayerUtil.avPlayer) {
      AVPlayerUtil.avPlayer.surfaceId = surfaceID;
      AVPlayerUtil.avPlayer.prepare();
    }
  }
}
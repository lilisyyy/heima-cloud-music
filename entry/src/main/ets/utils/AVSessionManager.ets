import { avSession } from '@kit.AVSessionKit';
import { wantAgent } from '@kit.AbilityKit';
import { SongItemType } from '../models';
import { AVPlayerManager } from './AVPlayerManager';
import { common } from '@kit.AbilityKit';
export class AVSessionManager {
  private static session: avSession.AVSession | null = null;
  static async init(context: Context) {
    if (AVSessionManager.session) return;
    try {
      AVSessionManager.session = await avSession.createAVSession(context, 'MusicPlayer', 'audio');
      console.log('【播控中心】AVSession 成功创建！');
      await AVSessionManager.session.activate();
      const uiContext = context as common.UIAbilityContext;
      const bundleName = uiContext.abilityInfo.bundleName;
      const abilityName = uiContext.abilityInfo.name;
      console.log('【播控中心投递】动态捕获当前应用包名:', bundleName);
      const wantAgentInfo: wantAgent.WantAgentInfo = {
        wants: [{ bundleName: bundleName, abilityName: abilityName }],
        operationType: wantAgent.OperationType.START_ABILITY,
        requestCode: 0,
        wantAgentFlags: [wantAgent.WantAgentFlags.UPDATE_PRESENT_FLAG]
      };
      const agent = await wantAgent.getWantAgent(wantAgentInfo);
      await AVSessionManager.session.setLaunchAbility(agent);
      AVSessionManager.registerCallbacks();
    } catch (err) {
      console.error('【播控中心】初始化失败:', JSON.stringify(err));
    }
  }
  private static registerCallbacks() {
    const session = AVSessionManager.session;
    if (!session) return;
    session.on('play', async () => {
      console.log('【播控中心】接收到系统：播放指令');
      await AVPlayerManager.togglePlay();
    });
    session.on('pause', async () => {
      console.log('【播控中心】接收到系统：暂停指令');
      await AVPlayerManager.togglePlay();
    });
    session.on('playNext', async () => {
      console.log('【播控中心】接收到系统：下一首指令');
      await AVPlayerManager.nextPlay();
    });
    session.on('playPrevious', async () => {
      console.log('【播控中心】接收到系统：上一首指令');
      await AVPlayerManager.prevPlay();
    });
    session.on('seek', (time: number) => {
      console.log('【播控中心】接收到系统：进度条拖动至', time);
      AVPlayerManager.seek(time);
    });
  }
  static updateMetadata(song: SongItemType) {
    const session = AVSessionManager.session;
    if (!session || !song) return;
    const finalDuration = typeof song.duration === 'number' ? song.duration : Number(song.duration) || 0;
    const metadata: avSession.AVMetadata = {
      assetId: song.id ? song.id.toString() : '0',
      title: song.title || '未知歌曲',
      artist: song.artist || '未知歌手',
      duration: finalDuration,
      mediaImage: song.img || ''
    };
    session.setAVMetadata(metadata).then(() => {
      console.log('【播控中心】成功刷新歌曲信息:', song.title, '包含时长(ms):', finalDuration);
    }).catch((err: Error) => {
      console.error('【播控中心】设置歌曲元数据失败:', JSON.stringify(err));
    });
  }
  static updatePlaybackState(isPlay: boolean, time: number, duration: number) {
    const session = AVSessionManager.session;
    if (!session) return;
    const playbackState: avSession.AVPlaybackState = {
      state: isPlay ? avSession.PlaybackState.PLAYBACK_STATE_PLAY : avSession.PlaybackState.PLAYBACK_STATE_PAUSE,
      position: {
        elapsedTime: time,
        updateTime: new Date().getTime()
      },
      duration: duration,
      speed: 1.0
    };
    session.setAVPlaybackState(playbackState).then(() => {
    }).catch((err: Error) => {
      console.error('【播控中心】同步进度状态失败:', JSON.stringify(err));
    });
  }
  static async destroy() {
    if (AVSessionManager.session) {
      await AVSessionManager.session.destroy();
      AVSessionManager.session = null;
      console.log('【播控中心】会话已成功销毁');
    }
  }
}
export default AVSessionManager;
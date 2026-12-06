import { media } from '@kit.MediaKit';
import { SongItemType, PlayState } from '../models';
import AVSessionManager from './AVSessionManager';
export const SONG_KEY = 'SONG_KEY';
export class AVPlayerManager {
  static player: media.AVPlayer | null = null;
  static async init() {
    if (AVPlayerManager.player) return;
    try {
      AVPlayerManager.player = await media.createAVPlayer();
      console.log('【播放器】AVPlayer 实例创建成功！');
      AVPlayerManager.initEvent();
    } catch (err) {
      console.error('【播放器】创建 AVPlayer 失败');
    }
  }
  static async singPlay(song: SongItemType, playList?: SongItemType[], index?: number) {
    if (!AVPlayerManager.player) {
      await AVPlayerManager.init();
    }
    const player = AVPlayerManager.player;
    if (!player) {
      console.error('【播放器】致命错误：播放器实例为空！');
      return;
    }
    let playState: PlayState | undefined = AppStorage.get<PlayState>(SONG_KEY);
    if (!playState) {
      playState = new PlayState();
    }
    if (playList && index !== undefined) {
      playState.playList = playList;
      playState.playIndex = index;
    }
    if (song) {
      playState.img = song.img;
      playState.title = song.title;
      playState.artist = song.artist;
      console.log('【播放器状态注入】当前歌名:', song.title);
    }
    AppStorage.setOrCreate<PlayState>(SONG_KEY, playState);
    try {
      if (!song || !song.url) {
        console.error('【播放器拦截】传入的歌曲 url 为空！');
        return;
      }
      let cleanUrl = String(song.url).trim().replace(/\s/g, "");
      console.log('【播放器音频流加载】====>', cleanUrl);
      await player.reset();
      player.url = cleanUrl;
    } catch (err) {
      console.error('【播放器】加载音频发生异常');
    }
  }
  static async togglePlay() {
    const player = AVPlayerManager.player;
    const playState = AppStorage.get<PlayState>(SONG_KEY);
    if (!player || !playState) return;
    if (playState.isPlay) {
      await player.pause();
    } else {
      await player.play();
    }
  }
  static async pause() {
    const player = AVPlayerManager.player;
    if (player) {
      await player.pause();
    }
  }
  static async resume() {
    const player = AVPlayerManager.player;
    if (player) {
      await player.play();
    }
  }
  static async remove() {
    const player = AVPlayerManager.player;
    if (player) {
      try {
        await player.release();
        AVPlayerManager.player = null;
      } catch (err) {
        console.error('【播放器】释放失败');
      }
    }
  }
  static seek(ms: number) {
    const player = AVPlayerManager.player;
    if (player) {
      player.seek(ms);
    }
  }
  static async nextPlay() {
    const playState = AppStorage.get<PlayState>(SONG_KEY);
    if (!playState || playState.playList.length === 0) return;
    playState.playIndex = (playState.playIndex + 1) % playState.playList.length;
    playState.time = 0;
    AppStorage.setOrCreate<PlayState>(SONG_KEY, playState);
    await AVPlayerManager.singPlay(playState.playList[playState.playIndex]);
  }
  static async prevPlay() {
    const playState = AppStorage.get<PlayState>(SONG_KEY);
    if (!playState || playState.playList.length === 0) return;
    playState.playIndex = (playState.playIndex - 1 + playState.playList.length) % playState.playList.length;
    playState.time = 0;
    AppStorage.setOrCreate<PlayState>(SONG_KEY, playState);
    await AVPlayerManager.singPlay(playState.playList[playState.playIndex]);
  }
  private static initEvent() {
    const player = AVPlayerManager.player;
    if (!player) return;
    player.on('stateChange', async (state: string) => {
      console.log('【播放器底层状态】切换至:', state);
      switch (state) {
        case 'initialized':
          await player.prepare();
          break;
        case 'prepared':
          await player.play();
          break;
        case 'playing':
          const playState = AppStorage.get<PlayState>(SONG_KEY);
          if (playState) {
            playState.isPlay = true;
            AppStorage.setOrCreate<PlayState>(SONG_KEY, playState);
            const currentSong: SongItemType = {
              id: playState.playList[playState.playIndex]?.id || '0',
              title: playState.title,
              artist: playState.artist,
              img: playState.img,
              url: playState.playList[playState.playIndex]?.url || '',
              duration: playState.duration // 确保带上当前已存在的时长
            };
            AVSessionManager.updateMetadata(currentSong);
            AVSessionManager.updatePlaybackState(true, playState.time, playState.duration);
          }
          break;
        case 'paused':
          const pauseState = AppStorage.get<PlayState>(SONG_KEY);
          if (pauseState) {
            pauseState.isPlay = false;
            AppStorage.setOrCreate<PlayState>(SONG_KEY, pauseState);
            AVSessionManager.updatePlaybackState(false, pauseState.time, pauseState.duration);
          }
          break;
        case 'completed':
          await AVPlayerManager.nextPlay();
          break;
      }
    });
    player.on('timeUpdate', (currentTime: number) => {
      const playState = AppStorage.get<PlayState>(SONG_KEY);
      if (playState) {
        playState.time = currentTime;
        AppStorage.setOrCreate<PlayState>(SONG_KEY, playState);
        AVSessionManager.updatePlaybackState(playState.isPlay, currentTime, playState.duration);
      }
    });
    player.on('durationUpdate', (duration: number) => {
      const playState = AppStorage.get<PlayState>(SONG_KEY);
      if (playState) {
        playState.duration = duration;
        AppStorage.setOrCreate<PlayState>(SONG_KEY, playState);
        const currentSong: SongItemType = {
          id: playState.playList[playState.playIndex]?.id || '0',
          title: playState.title,
          artist: playState.artist,
          img: playState.img,
          url: playState.playList[playState.playIndex]?.url || '',
          duration: duration
        };
        AVSessionManager.updateMetadata(currentSong);
        AVSessionManager.updatePlaybackState(playState.isPlay, playState.time, duration);
      }
    });
    player.on('error', (err) => {
      console.error('【AVPlayer 底层严重报错】错误码:', err.code, '错误信息:', err.message);
    });
  }
}
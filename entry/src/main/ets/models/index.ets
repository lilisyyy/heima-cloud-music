export interface TabType {
  icon: Resource;
  text: string;
  name: string;
}
export interface DailyRecommendType {
  img: string;
  title: string;
  type: string;
  top: string;
  bottom: string;
}
export interface RecommendListType {
  img: string;
  title: string;
  count: string;
}
export interface SongItemType {
  img: string;
  title: string;
  artist: string;
  url: string;
  id: string;
  duration: number;
  playMode?: 'order' | 'repeat' | 'random' | 'auto';
}
export interface MomentListType {
  author: string;
  avatar: string;
  content: string;
  comment: number;
  like: number;
  song: SongItemType;
}
export class SongItem implements SongItemType {
  img: string = '';
  title: string = '';
  artist: string = '';
  url: string = '';
  id: string = '';
  duration: number = 0;
  constructor(model: SongItemType) {
    this.img = model.img;
    this.title = model.title;
    this.artist = model.artist;
    this.url = model.url;
    this.id = model.id;
    this.duration = model.duration;
  }
}
export class PlayState {
  img: string = '';
  title: string = '';
  artist: string = '';
  url: string = '';
  isPlay: boolean = false;
  playIndex: number = 0;
  playList: SongItemType[] = [];
  playMode: 'auto' | 'repeat' | 'random' = 'auto';
  time: number = 0;
  duration: number = 0;
}
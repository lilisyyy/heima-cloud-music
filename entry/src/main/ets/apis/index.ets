import { http } from '@kit.NetworkKit';
import { SongItemType } from '../models';
const baseUrl = 'http://<your-lan-ip>:3000';
export const getData = async (path: string) => {
  const req = http.createHttp();
  try {
    const res = await req.request(baseUrl + path, {
      expectDataType: http.HttpDataType.OBJECT
    });
    req.destroy();
    return res.result;
  } catch (error) {
    req.destroy();
    console.error('无法请求网络数据:', error);
    throw new Error(`无法请求网络数据: ${error.code} ${error.message}`);
  }
}
export const getSwiper = async () => {
  return await getData('/data/swiper');
}
export const getDailyRecommend = async () => {
  return await getData('/data/dailyRecommend');
}
export const getRecommendList = async () => {
  return await getData('/data/recommendList');
}
export const getSongList = async () => {
  try {
    return await getData('/data/songList');
  } catch (e) {
    const BASE_URL = 'http://<your-lan-ip>:3000';
    const list: SongItemType[] = [];
    for (let i = 0; i <= 15; i++) {
      list.push({
        id: String(i),
        title: `歌曲${i}`,
        artist: `歌手${i}`,
        img: `${BASE_URL}/song/${i}.png`,
        url: `${BASE_URL}/song/${i}.mp3`,
        duration: 200000
      });
    }
    return list;
  }
}
export const getMomentList = async () => {
  return await getData('/data/momentList');
}
import { ApiClient } from '../common/ApiClient';
import { AppConfig } from '../common/AppConfig';
import { Normalize } from '../common/Normalize';
import { DtTodoItem, DtTodoListResp, DtTodoPage } from '../model/ModuleModels';

export class HomeService {
  static async getUnreadList(pageNum: number, pageSize: number): Promise<DtTodoPage> {
    const payload: Record<string, Object> = {
      'action': 'getHomeList',
      'pageSize': pageSize,
      'pageNum': pageNum
    };
    const body: string = await ApiClient.postAction(AppConfig.API_STUDENT_HOME, payload);
    const resp: DtTodoListResp = JSON.parse(body) as DtTodoListResp;
    return HomeService.normalizePage(resp.result);
  }

  static async clearStatus(): Promise<void> {
    const payload: Record<string, Object> = {
      'action': 'clearStatus'
    };
    await ApiClient.postAction(AppConfig.API_PUSH, payload);
  }

  static async updateStatus(id: number): Promise<void> {
    const payload: Record<string, Object> = {
      'action': 'updateStatus',
      'id': id
    };
    await ApiClient.postAction(AppConfig.API_PUSH, payload);
  }

  private static normalizePage(raw: DtTodoPage): DtTodoPage {
    const page = new DtTodoPage();
    if (!raw) {
      return page;
    }
    const list: DtTodoItem[] = [];
    if (raw.list) {
      for (let i = 0; i < raw.list.length; i++) {
        list.push(HomeService.normalizeItem(raw.list[i]));
      }
    }
    page.list = list;
    page.pageNum = Normalize.num(raw.pageNum);
    page.pageSize = Normalize.num(raw.pageSize) > 0 ? Normalize.num(raw.pageSize) : 30;
    page.rowCount = Normalize.num(raw.rowCount);
    page.pageCount = Normalize.num(raw.pageCount);
    page.startIndex = Normalize.num(raw.startIndex);
    page.endIndex = Normalize.num(raw.endIndex);
    return page;
  }

  private static normalizeItem(r: DtTodoItem): DtTodoItem {
    const item = new DtTodoItem();
    item.id = Normalize.num(r.id);
    item.menu_id = Normalize.text(r.menu_id);
    item.title = Normalize.text(r.title);
    item.message = Normalize.text(r.message);
    item.days = Normalize.num(r.days);
    item.hours = Normalize.num(r.hours);
    item.mins = Normalize.num(r.mins);
    item.push_date = Normalize.text(r.push_date);
    item.link = Normalize.text(r.link);
    return item;
  }
}

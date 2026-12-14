import { geoLocationManager } from '@kit.LocationKit';
import { abilityAccessCtrl, common, Permissions } from '@kit.AbilityKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { DtLocationInfo, DtLocationPoint } from '../model/LeaveModels';
import { GeoUtil, LngLatPoint } from '../common/utils/GeoUtil';

export class LocationService {
  static async ensurePermission(context: common.UIAbilityContext): Promise<boolean> {
    const permissions: Permissions[] = ['ohos.permission.APPROXIMATELY_LOCATION', 'ohos.permission.LOCATION'];
    try {
      const atManager = abilityAccessCtrl.createAtManager();
      const result = await atManager.requestPermissionsFromUser(context, permissions);
      const authResults: number[] = result.authResults;
      for (let i = 0; i < authResults.length; i++) {
        if (authResults[i] === 0) {
          return true;
        }
      }
      return false;
    } catch (err) {
      return false;
    }
  }

  static async locate(): Promise<DtLocationInfo> {
    const request: geoLocationManager.CurrentLocationRequest = {
      priority: geoLocationManager.LocationRequestPriority.FIRST_FIX,
      timeoutMs: 8000
    };
    const location = await geoLocationManager.getCurrentLocation(request);
    const address: string = await LocationService.reverseGeocode(location.latitude, location.longitude);
    const bd: LngLatPoint = GeoUtil.wgs84ToBd09(location.longitude, location.latitude);
    const info = new DtLocationInfo();
    const point = new DtLocationPoint();
    point.lng = bd.lng;
    point.lat = bd.lat;
    info.point = point;
    info.address = address;
    return info;
  }

  private static reverseGeocode(latitude: number, longitude: number): Promise<string> {
    return new Promise<string>((resolve: (value: string) => void, reject: (reason?: Object) => void) => {
      let settled: boolean = false;
      const timer: number = setTimeout(() => {
        if (!settled) {
          settled = true;
          resolve('');
        }
      }, 5000);
      try {
        if (!geoLocationManager.isGeocoderAvailable()) {
          clearTimeout(timer);
          resolve('');
          return;
        }
        const reverseRequest: geoLocationManager.ReverseGeoCodeRequest = {
          latitude: latitude,
          longitude: longitude,
          maxItems: 1,
          locale: 'zh'
        };
        geoLocationManager.getAddressesFromLocation(reverseRequest,
          (err: BusinessError, data: geoLocationManager.GeoAddress[]) => {
            if (settled) {
              return;
            }
            settled = true;
            clearTimeout(timer);
            if (err) {
              resolve('');
              return;
            }
            resolve(LocationService.formatAddress(data));
          });
      } catch (err) {
        clearTimeout(timer);
        resolve('');
      }
    });
  }

  private static formatAddress(list: geoLocationManager.GeoAddress[]): string {
    if (list === undefined || list === null || list.length === 0) {
      return '';
    }
    const first: geoLocationManager.GeoAddress = list[0];
    let text: string = '';
    if (first.administrativeArea) {
      text += first.administrativeArea;
    }
    if (first.locality) {
      text += first.locality;
    }
    if (first.subLocality) {
      text += first.subLocality;
    }
    if (first.roadName) {
      text += first.roadName;
    }
    if (first.subRoadName) {
      text += first.subRoadName;
    }
    if (first.premises) {
      text += first.premises;
    }
    const placeName: string = first.placeName ? first.placeName : '';
    if (placeName.length > 0 && text.indexOf(placeName) < 0) {
      text += placeName;
    }
    return text;
  }
}

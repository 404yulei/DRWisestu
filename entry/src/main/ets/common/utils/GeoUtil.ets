export class LngLatPoint {
  lng: number = 0;
  lat: number = 0;
}

export class GeoUtil {
  private static readonly PI: number = 3.1415926535897932384626;
  private static readonly A: number = 6378245.0;
  private static readonly EE: number = 0.00669342162296594323;
  private static readonly XPI: number = 3.1415926535897932384626 * 3000.0 / 180.0;

  private static outOfChina(lng: number, lat: number): boolean {
    if (lng < 72.004 || lng > 137.8347) {
      return true;
    }
    if (lat < 0.8293 || lat > 55.8271) {
      return true;
    }
    return false;
  }

  private static transformLat(x: number, y: number): number {
    let result = -100.0 + 2.0 * x + 3.0 * y + 0.2 * y * y + 0.1 * x * y + 0.2 * Math.sqrt(Math.abs(x));
    result += (20.0 * Math.sin(6.0 * x * GeoUtil.PI) + 20.0 * Math.sin(2.0 * x * GeoUtil.PI)) * 2.0 / 3.0;
    result += (20.0 * Math.sin(y * GeoUtil.PI) + 40.0 * Math.sin(y / 3.0 * GeoUtil.PI)) * 2.0 / 3.0;
    result += (160.0 * Math.sin(y / 12.0 * GeoUtil.PI) + 320 * Math.sin(y * GeoUtil.PI / 30.0)) * 2.0 / 3.0;
    return result;
  }

  private static transformLng(x: number, y: number): number {
    let result = 300.0 + x + 2.0 * y + 0.1 * x * x + 0.1 * x * y + 0.1 * Math.sqrt(Math.abs(x));
    result += (20.0 * Math.sin(6.0 * x * GeoUtil.PI) + 20.0 * Math.sin(2.0 * x * GeoUtil.PI)) * 2.0 / 3.0;
    result += (20.0 * Math.sin(x * GeoUtil.PI) + 40.0 * Math.sin(x / 3.0 * GeoUtil.PI)) * 2.0 / 3.0;
    result += (150.0 * Math.sin(x / 12.0 * GeoUtil.PI) + 300.0 * Math.sin(x / 30.0 * GeoUtil.PI)) * 2.0 / 3.0;
    return result;
  }

  static wgs84ToGcj02(lng: number, lat: number): LngLatPoint {
    const result = new LngLatPoint();
    if (GeoUtil.outOfChina(lng, lat)) {
      result.lng = lng;
      result.lat = lat;
      return result;
    }
    let dLat = GeoUtil.transformLat(lng - 105.0, lat - 35.0);
    let dLng = GeoUtil.transformLng(lng - 105.0, lat - 35.0);
    const radLat = lat / 180.0 * GeoUtil.PI;
    let magic = Math.sin(radLat);
    magic = 1 - GeoUtil.EE * magic * magic;
    const sqrtMagic = Math.sqrt(magic);
    dLat = (dLat * 180.0) / ((GeoUtil.A * (1 - GeoUtil.EE)) / (magic * sqrtMagic) * GeoUtil.PI);
    dLng = (dLng * 180.0) / (GeoUtil.A / sqrtMagic * Math.cos(radLat) * GeoUtil.PI);
    result.lng = lng + dLng;
    result.lat = lat + dLat;
    return result;
  }

  static gcj02ToBd09(lng: number, lat: number): LngLatPoint {
    const z = Math.sqrt(lng * lng + lat * lat) + 0.00002 * Math.sin(lat * GeoUtil.XPI);
    const theta = Math.atan2(lat, lng) + 0.000003 * Math.cos(lng * GeoUtil.XPI);
    const result = new LngLatPoint();
    result.lng = z * Math.cos(theta) + 0.0065;
    result.lat = z * Math.sin(theta) + 0.006;
    return result;
  }

  static wgs84ToBd09(lng: number, lat: number): LngLatPoint {
    const gcj = GeoUtil.wgs84ToGcj02(lng, lat);
    return GeoUtil.gcj02ToBd09(gcj.lng, gcj.lat);
  }
}

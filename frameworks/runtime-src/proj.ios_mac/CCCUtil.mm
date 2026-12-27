//
//  CCCUtil.m
//  DDClient-mobile
//
//  Created by Andy on 2021/3/30.
//

#import "CCCUtil.h"
#import "sys/utsname.h"
#import <AudioToolbox/AudioToolbox.h>
#include "cocos/scripting/js-bindings/jswrapper/SeApi.h"
#import <SystemConfiguration/SCNetworkReachability.h>
#import <CoreLocation/CLLocationManager+CLVisitExtensions.h>
#import <CoreTelephony/CTTelephonyNetworkInfo.h>

@implementation CCCUtil

+(void)callJsCode:(NSString *)fnStr{
    [fnStr retain];
    // 在cocos线程调用js代码
    se::Value *ret = new se::Value();
    se::ScriptEngine::getInstance()->evalString([fnStr UTF8String] , -1 , ret);
}

//获取系统名称
+(NSString *)getSystemName:(NSString *)mark{
    return [UIDevice currentDevice].systemVersion;
}

//获取设备的UUID
+(NSString *)getUUID:(NSString *)mark{
    return [[UIDevice currentDevice] identifierForVendor].UUIDString;
}

//获取
+(NSString *)getAppVersion:(NSString *)mark{
    return [[[NSBundle mainBundle] infoDictionary] objectForKey:@"CFBundleShortVersionString"];
}

+(NSString *)getDeviceName:(NSString *)mark{
    struct utsname systemInfo;
    uname(&systemInfo);
    NSString *deviceString = [NSString stringWithCString:systemInfo.machine encoding:NSUTF8StringEncoding];
    return deviceString;
}

+(NSString *)getPhoneName:(NSString *)mark{
    return [UIDevice currentDevice].name;
}

+(NSString *)getSystemVersion:(NSString *)mark{
    return [UIDevice currentDevice].systemVersion;
}

+(void)takeVibrate:(NSString*)mark{
    AudioServicesPlaySystemSound(kSystemSoundID_Vibrate);
}

+(void)setClipboard:(NSString *)context{
    UIPasteboard *pasteBoard=[UIPasteboard generalPasteboard];
    pasteBoard.string=context;
}

+(void)savePhoto:(NSString *)filePath rotate:(int)rotate{
    UIImage *img=[UIImage imageWithContentsOfFile:filePath];
    if (rotate==1) {
        //图片顺时针旋转90°
        img=[UIImage imageWithCGImage:img.CGImage scale:img.scale orientation:UIImageOrientationRight];
    } else if(rotate==2) {
        //图片逆时针旋转90°
        img=[UIImage imageWithCGImage:img.CGImage scale:img.scale orientation:UIImageOrientationLeft];
    }

    UIImageWriteToSavedPhotosAlbum(img, nil, nil, nil);
}

+(NSString*)converToJsonData:(NSDictionary*)dict{
    NSError *error;
    NSData *jsonData=[NSJSONSerialization dataWithJSONObject:dict options:0 error:&error];
    NSString *jsonString;
    if (!jsonData) {
    }else{
        jsonString=[[NSString alloc]initWithData:jsonData encoding:NSUTF8StringEncoding];
    }
    NSMutableString *mutStr=[NSMutableString stringWithString:jsonString];
    NSRange range={0,jsonString.length};
    //去掉字符串中的空格
    [mutStr replaceOccurrencesOfString:@" " withString:@"" options:NSLiteralSearch range:range];
    NSRange range2={0,mutStr.length};
    //去掉字符串中的换行符
    [mutStr replaceOccurrencesOfString:@"\n" withString:@"" options:NSLiteralSearch range:range2];
    return mutStr;
}

//检测设备的网络状态
+(BOOL)checkNetworkState:(NSString *)mark{
    struct sockaddr_storage zeroAddress;//IP地址
    bzero(&zeroAddress, sizeof(zeroAddress));
    zeroAddress.ss_len=sizeof(zeroAddress);
    zeroAddress.ss_family=AF_INET;//地址类型为UDP
    //RECOVER REACHABILITY FLAGS
    SCNetworkReachabilityRef defaultRouteReachability=SCNetworkReachabilityCreateWithAddress(NULL, (struct sockaddr *)&zeroAddress);
    SCNetworkReachabilityFlags flags;
    BOOL didRetrieveFlags=SCNetworkReachabilityGetFlags(defaultRouteReachability, &flags);
    CFRelease(defaultRouteReachability);
    //如果不能获得链接标志，则不能链接网络，直接返回。
    if (!didRetrieveFlags) {
        return NO;
    }
    BOOL isReachable=flags&kSCNetworkFlagsReachable;
    BOOL needsConnection=flags&kSCNetworkFlagsConnectionRequired;
    return (isReachable&&!needsConnection)?YES:NO;
}

//获取当前时间
+(NSString *)getCurrentTimes:(NSString *)mark{
    NSDateFormatter *formatter=[[NSDateFormatter alloc] init];
    [formatter setDateFormat:@"YYYY-MM-dd HH:mm:ss"];
    NSDate *dateNow=[NSDate date];
    NSString *currentTimeString=[formatter stringFromDate:dateNow];
    return currentTimeString;
}

+ (BOOL)checkLocationOpen:(NSString *)mark{
    if ([CLLocationManager authorizationStatus] == kCLAuthorizationStatusDenied) {
        return NO;
    } else{
        return YES;
    }
}

+ (void)goSetting:(NSString *)mark{

}

+ (int)getAppChannel:(NSString *)mark{
    return 0;
}

//APP初始化 YES-小游戏 NO-518
+ (BOOL)getAppInit:(NSString *)mark{
    //    if (NO) {
    //        NSString *fnStr = [NSString stringWithFormat:@"cc.NativeManager.openInstallCallback(\"%@\")", @"667788"];
    //        if (![fnStr isEqualToString:@""]) {
    //            [CCCUtil callJsCode:fnStr];
    //        }
    //    }
    return NO;
}

+ (NSString *)getNetType:(NSString *)mark{
    NSString *netName=@"";
    //1-移动网 2-WIFI
    NSString *netType=@"1";
    struct sockaddr_storage zeroAddress;
    bzero(&zeroAddress, sizeof(zeroAddress));
    zeroAddress.ss_len=sizeof(zeroAddress);
    zeroAddress.ss_family=AF_INET;

    //Recover
    SCNetworkReachabilityRef defaultRouteReachability=SCNetworkReachabilityCreateWithAddress(NULL, (struct sockaddr *)&zeroAddress);
    SCNetworkConnectionFlags flags;

    //获得连接标志
    BOOL didRetrieveFlags=SCNetworkReachabilityGetFlags(defaultRouteReachability, &flags);
    CFRelease(defaultRouteReachability);

    //如果不能获得连接标志
    if (!didRetrieveFlags) {
        return netType;
    }

    if ((flags & kSCNetworkFlagsConnectionRequired)==0) {
        netName=@"WIFI";
        netType=@"2";
    }
    if (((flags & kSCNetworkReachabilityFlagsConnectionOnDemand)!=0)||
        (flags&kSCNetworkReachabilityFlagsConnectionOnTraffic)!=0) {
        if ((flags &kSCNetworkFlagsInterventionRequired)==0) {
            netName=@"WIFI";
            netType=@"2";
        }
    }

    if ((flags & kSCNetworkReachabilityFlagsIsWWAN) == kSCNetworkReachabilityFlagsIsWWAN){
        if ([[[UIDevice currentDevice] systemVersion] floatValue] >= 7.0){
            CTTelephonyNetworkInfo * info = [[CTTelephonyNetworkInfo alloc] init];
            NSString *currentRadioAccessTechnology = info.currentRadioAccessTechnology;
            if (currentRadioAccessTechnology){
                if (@available(iOS 14.1, *)) {
                    if ([currentRadioAccessTechnology isEqualToString:CTRadioAccessTechnologyNRNSA] || [currentRadioAccessTechnology isEqualToString:CTRadioAccessTechnologyNR]){
                        netName=@"5G";
                        netType=@"1";
                    } else if ([currentRadioAccessTechnology isEqualToString:CTRadioAccessTechnologyLTE]){
                        netName=@"4G";
                        netType=@"1";
                    }else if ([currentRadioAccessTechnology isEqualToString:CTRadioAccessTechnologyEdge] || [currentRadioAccessTechnology isEqualToString:CTRadioAccessTechnologyGPRS]){
                        netName=@"2G";
                        netType=@"1";
                    }else{
                        netName=@"3G";
                        netType=@"1";
                    }
                } else {
                    // Fallback on earlier versions
                    if ([currentRadioAccessTechnology isEqualToString:CTRadioAccessTechnologyLTE]){
                        netName=@"4G";
                        netType=@"1";
                    }else if ([currentRadioAccessTechnology isEqualToString:CTRadioAccessTechnologyEdge] || [currentRadioAccessTechnology isEqualToString:CTRadioAccessTechnologyGPRS]){
                        netName=@"2G";
                        netType=@"1";
                    }else{
                        netName=@"3G";
                        netType=@"1";
                    }
                }
            }
        }else{
            if((flags & kSCNetworkReachabilityFlagsReachable) == kSCNetworkReachabilityFlagsReachable){
                if ((flags & kSCNetworkReachabilityFlagsTransientConnection) == kSCNetworkReachabilityFlagsTransientConnection){
                    if((flags & kSCNetworkReachabilityFlagsConnectionRequired) == kSCNetworkReachabilityFlagsConnectionRequired){
                        netName = @"2G";
                        netType=@"1";
                    }else{
                        netName = @"3G";
                        netType=@"1";
                    }
                }
            }
        }
    }

    if ([netName isEqualToString:@""]) {
        netName = @"WWAN";
        netType=@"1";
    }
    if ([mark isEqualToString:@"name"]) {
        return netName;
    } else {
        return netType;
    }


}

//获取设备电量
+ (NSString *)getBattery:(NSString *)mark{
    UIDevice *device=[UIDevice currentDevice];
    device.batteryMonitoringEnabled=YES;
    NSString *bString=[NSString stringWithFormat:@"%.2f",device.batteryLevel];
    return bString;
}

+ (NSString *)getSignal:(NSString *)mark{
    NSInteger signalVal;
    if(@available(iOS 13.0, *)){
        signalVal=[self signalValueOver];
    }else{
        signalVal=[[self signalValueLess] integerValue];
    }
    NSString *gSignal=[NSString stringWithFormat:@"%ld",(long)signalVal];
    return gSignal;
}

//iOS13以上
+ (NSInteger)signalValueOver{
    NSInteger signalVal;
    if(@available(iOS 13.0, *)){
        NSArray *arr = [UIApplication sharedApplication].connectedScenes.allObjects;
        UIWindowScene *scene = arr.firstObject;
        UIStatusBarManager *statusBarManager = scene.statusBarManager;
        id statusBar =nil;
        if([statusBarManager respondsToSelector:NSSelectorFromString(@"createLocalStatusBar")]){
            UIView*localStatusBar = [statusBarManager performSelector:NSSelectorFromString(@"createLocalStatusBar")];
            if([localStatusBar respondsToSelector:NSSelectorFromString(@"statusBar")]){
                statusBar = [localStatusBar performSelector:NSSelectorFromString(@"statusBar")];
            }
        }
        if(statusBar){
            id currentData = [[statusBar valueForKeyPath:@"_statusBar"]valueForKeyPath:@"currentData"];
            id cellularEntry = [[self getNetType:@"name"] isEqualToString:@"WIFI"]?[currentData valueForKeyPath:@"wifiEntry"]:[currentData valueForKeyPath:@"cellularEntry"];
            if([cellularEntry isKindOfClass:NSClassFromString(@"_UIStatusBarDataWifiEntry")]){
                //wifi网络
                signalVal = [[cellularEntry valueForKey:@"displayValue"]intValue];
            }else if([cellularEntry isKindOfClass:NSClassFromString(@"_UIStatusBarDataIntegerEntry")]){
                //运营商流量/网络
                signalVal = [[cellularEntry valueForKey:@"displayValue"]intValue];
            }
        }
    }
    return signalVal;
}

//iOS13以下
+ (NSString *)signalValueLess{
    UIApplication *app = [UIApplication sharedApplication];
    NSArray *subviews = [[[app valueForKey:@"statusBar"] valueForKey:@"foregroundView"] subviews];
    NSString *dataNetworkItemView = nil;
    NSString *signalVal = @"";
    for (id subview in subviews){
        if([subview isKindOfClass:[NSClassFromString(@"UIStatusBarDataNetworkItemView") class]]
           && [[self getNetType:@"name"] isEqualToString:@"WIFI"] && [self getNetType:@"name"].length>0){
            dataNetworkItemView = subview;
            signalVal = [NSString stringWithFormat:@"%@dBm",[dataNetworkItemView valueForKey:@"_wifiStrengthRaw"]];
            break;
        }
        if ([subview isKindOfClass:[NSClassFromString(@"UIStatusBarSignalStrengthItemView") class]]
            && ![[self getNetType:@"name"] isEqualToString:@"WIFI"] && [self getNetType:@"name"].length>0){
            dataNetworkItemView = subview;
            signalVal = [NSString stringWithFormat:@"%@dBm",[dataNetworkItemView valueForKey:@"_signalValRaw"]];
            break;
        }
    }
    return signalVal;
}

@end

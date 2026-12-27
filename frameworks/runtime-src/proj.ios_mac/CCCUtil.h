//
//  CCCUtil.h
//  DDClient-mobile
//
//  Created by Andy on 2021/3/30.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface CCCUtil : NSObject

+(void)callJsCode:(NSString *) fnStr;
+(NSString *)getDeviceName:(NSString *)mark;
+(NSString *)getPhoneName:(NSString *)mark;
+(NSString *)getAppVersion:(NSString *)mark;
+(NSString *)getSystemName:(NSString *)mark;
+(NSString *)getSystemVersion:(NSString *)mark;
+(NSString *)getUUID:(NSString *)mark;
+(void)setClipboard:(NSString *)context;
+(void)takeVibrate:(NSString *)mark;
+(void)savePhoto:(NSString *)filePath rotate:(int)rotate;
+(NSString *)converToJsonData:(NSDictionary *)dict;
+(BOOL)checkNetworkState:(NSString *)mark;
+(NSString *)getCurrentTimes:(NSString *)mark;
+(BOOL)getAppInit:(NSString *)mark;
+(int)getAppChannel:(NSString *)mark;
+(BOOL)checkLocationOpen:(NSString*)mark;
+(void)goSetting:(NSString *)mark;
+(NSString *)getNetType:(NSString *)mark;
+(NSString *)getSignal:(NSString *)mark;
+(NSString *)getBattery:(NSString *)mark;

@end

NS_ASSUME_NONNULL_END

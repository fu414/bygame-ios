//
//  WeChatUtil.h
//  DDClient-mobile
//
//  Created by Andy on 2021/3/29.
//

#import <Foundation/Foundation.h>
#import <WechatOpenSDK/WXApi.h>

NS_ASSUME_NONNULL_BEGIN

@interface WeChatUtil : NSObject<UIApplicationDelegate,WXApiDelegate>

+(WeChatUtil*)wechatDelegateSystem;
+(BOOL)wxInstalledCheck:(NSString *)mark;
+(void)wxInit:(NSString *)appKey;
+(void)wxLogin:(NSString *)appId;
+(void)wxShareImage:(NSNumber *)scene path:(NSString *)path;
+(void)wxShareText:(NSNumber *)scene text:(NSString *)text;
+(void)wxShareWithUrl:(NSNumber *)scene url:(NSString *)url title:(NSString *)title content:(NSString *)content;

@end

NS_ASSUME_NONNULL_END

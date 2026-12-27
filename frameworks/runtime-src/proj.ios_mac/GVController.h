//
//  GVController.h
//  HLClient-mobile
//
//  腾讯云语音 GCloudVoice(iOS) 已从工程移除（GVoice/ 目录与 libGCloudVoice.a 不再链接），
//  这里保留同名类与全部同名类方法（JS 侧 NativeUtil.js 通过 jsb.reflection 调用），
//  方法一律返回失败串，避免找不到类/方法时抛出异常。
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface GVController : NSObject

+(GVController*)gvDelegateSystem;
+(void)gvInit:(NSString *)mark;
+(NSString *)applyMsgKey:(NSString *)uid;
+(NSString *)downloadAndPlayVoice:(NSString *)fileId;
+(NSString *)startRecord:(NSString *)mark;
+(NSString *)stopRecord:(NSString *)mark;
+(NSString *)stopRecodeAndUploadVoice:(NSString *)mark;
+(NSString *)uploadVoice:(NSString *)mark;
+(NSString *)downloadVoice:(NSString *)fileId;
+(NSString *)stopPlay:(NSString *)mark;

@end

NS_ASSUME_NONNULL_END

//
//  GVController.mm
//  HLClient-mobile
//
//  腾讯云语音 GCloudVoice(iOS) 桩实现：SDK 已移除，仅保留同名类方法，全部返回失败串。
//

#import "GVController.h"

static NSString * const kGvRemoved = @"voice sdk removed";

@implementation GVController

+ (GVController *)gvDelegateSystem {
    static GVController *install = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        install = [[GVController alloc] init];
    });
    return install;
}

+ (void)gvInit:(NSString *)mark {
    NSLog(@"GVController(GCloudVoice) removed, skip init: %@", mark);
}

+ (NSString *)applyMsgKey:(NSString *)uid {
    return kGvRemoved;
}

+ (NSString *)downloadAndPlayVoice:(NSString *)fileId {
    return kGvRemoved;
}

+ (NSString *)startRecord:(NSString *)mark {
    return kGvRemoved;
}

+ (NSString *)stopRecord:(NSString *)mark {
    return kGvRemoved;
}

+ (NSString *)stopRecodeAndUploadVoice:(NSString *)mark {
    return kGvRemoved;
}

+ (NSString *)uploadVoice:(NSString *)mark {
    return kGvRemoved;
}

+ (NSString *)downloadVoice:(NSString *)fileId {
    return kGvRemoved;
}

+ (NSString *)stopPlay:(NSString *)mark {
    return kGvRemoved;
}

@end

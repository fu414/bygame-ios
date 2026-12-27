//
//  CloudClinkUtil.mm
//  DDClient-mobile
//
//  游戏盾 anyun/libclinkAPI.a 已从工程移除，这里保留同名类与同名类方法，
//  clinkInit 只打日志并返回 0（未启用），避免调用方链接不到符号。
//

#import "CloudClinkUtil.h"

@implementation CloudClinkUtil

+ (int)clinkInit:(NSString *)key {
    NSLog(@"CloudClinkUtil(游戏盾) removed, skip init: %@", key);
    return 0;
}

+ (void)clinkRelease:(NSString *)mark {
}

@end

//
//  CloudClinkUtil.h
//  DDClient-mobile
//
//  Created by Andy on 2021/4/15.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface CloudClinkUtil : NSObject

+ (int)clinkInit:(NSString *)key;
+ (void)clinkRelease:(NSString *)mark;

@end

NS_ASSUME_NONNULL_END

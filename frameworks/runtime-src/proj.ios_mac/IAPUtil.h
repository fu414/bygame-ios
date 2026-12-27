//
//  IAPUtil.h
//  PengLai-mobile
//
//  Created by Andy on 2022/10/19.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface IAPUtil : NSObject

+ (instancetype)sharedSingleton;
+ (void) initIAPManager;
+ (bool) isProductAvailable;
+ (void) requstProductInfo:(NSString *)p;
+ (void) buyProduct:(NSString *)p;
+ (void) restoreBuyProduct:(NSString *)p;
 
- (void) buyProcuctSuccessCallback:(NSString *)transactionId receipt:(NSString *)receipt;
- (void) buyProcuctFailedCallback:(NSString *)str;
- (void) showProductList:(NSString *)str;
- (void) restoreBuyProductSuccessCallback:(NSString *)str;

@end

NS_ASSUME_NONNULL_END

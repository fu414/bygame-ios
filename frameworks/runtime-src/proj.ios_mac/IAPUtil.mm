//
//  IAPUtil.m
//  PengLai-mobile
//
//  Created by Andy on 2022/10/19.
//

#import "IAPUtil.h"
#import "IAPManager.h"
#import "CCCUtil.h"
 
@interface IAPUtil()
 
@property  IAPManager *iapManager;
@end
 
@implementation IAPUtil
 
+ (instancetype)sharedSingleton {
   static IAPUtil *_sharedSingleton = nil;
   static dispatch_once_t onceToken;
   dispatch_once(&onceToken, ^{
       //不能再使用alloc方法
       //因为已经重写了allocWithZone方法，所以这里要调用父类的分配空间的方法
       if (_sharedSingleton==nil) {
           _sharedSingleton = [[super allocWithZone:NULL] init];
       }
       //[_sharedSingleton initDelegate];
       //[_sharedSingleton checkTransaction];
   });
   return _sharedSingleton;
}
 
/**
 //初始化商品信息
 */
+ (void) initIAPManager{
//    NSLog(@"InitIAPManagerUser");
    [[IAPUtil sharedSingleton] initIAPManagerUser];
}
 
- (void) initIAPManagerUser{
    self.iapManager=[[IAPManager alloc] init];
    [self.iapManager attachObserver];
    
}
 
//判断用户是否可以付费
+ (bool) isProductAvailable{
    return [[IAPUtil sharedSingleton] isProductAvailableUser];
}
- (bool) isProductAvailableUser{
    return [self.iapManager canMakePayment];
}
 
//获取商品信息
+ (void) requstProductInfo:(NSString *)p{
//    NSLog(@"商品列表:%@",p);
    [[IAPUtil sharedSingleton] requstProductInfoUser:p];
}
 
- (void) requstProductInfoUser:(NSString *)p{
        [self.iapManager requestProductData:p];
}
 
//购买商品
+ (void) buyProduct:(NSString *)p{
//    NSLog(@"购买:%@",p);
    [[IAPUtil sharedSingleton] buyProductUser:p];
    //[IAPUtil restoreBuyProduct:p];
}
 
- (void) buyProductUser:(NSString *)p{
    [self.iapManager buyRequest:p];
}
 
//恢复购买商品
+ (void) restoreBuyProduct:(NSString *)p{
//    NSLog(@"恢复购买:%@",p);
    [[IAPUtil sharedSingleton] restoreBuyProductUser:p];
    
}
 
- (void) restoreBuyProductUser:(NSString *)p{
    [self.iapManager restore:p];
}
 
 
/// <summary>
/// 购买商品成功的回调
/// </summary>
/// <param name="str">String.</param>
- (void) buyProcuctSuccessCallback:(NSString *)transactionId receipt:(NSString *)receipt{
//    NSLog(@"购买成功>>>transactionId:%@ receipt:%@",transactionId,receipt);
    NSString *fnStr = [NSString stringWithFormat:@"window.NativeUtil.buyProcuctSuccessCallback(\"%@\",\"%@\")", transactionId,receipt];//支付成功回调
    if (![fnStr isEqualToString:@""]) {
        [CCCUtil callJsCode:fnStr];
    }
}
 
/// <summary>
/// 购买商品失败的回调
/// </summary>
/// <param name="str">String.</param>
- (void) buyProcuctFailedCallback:(NSString *)str{
//    NSLog(@"-----ObjectToJs----PayProcuctFailedCallBack-------");
    NSString *fnStr = [NSString stringWithFormat:@"window.NativeUtil.buyProcuctFailedCallback(\"%@\")", str];//支付失败回调
    if (![fnStr isEqualToString:@""]) {
        [CCCUtil callJsCode:fnStr];
    }
}
 
/// <summary>
/// 产品反馈信息回掉-
/// </summary>
/// <param name="str">String.</param>
- (void) showProductList:(NSString *)str{
//    NSLog(@"-----ObjectToJs----ShowProductList-------");
    NSString *fnStr = [NSString stringWithFormat:@"window.NativeUtil.showProductListCallback(\"%@\")", str];//支付失败回调
    if (![fnStr isEqualToString:@""]) {
        [CCCUtil callJsCode:fnStr];
    }
}
 
/// <summary>
/// 恢复购买的商品完成的回调
/// </summary>
/// <param name="str">String.</param>
- (void) restoreBuyProductSuccessCallback:(NSString *)strId{
//    NSLog(@"-----ObjectToJs----restoreBuyProductSuccessCallback-------");
    NSString *fnStr = [NSString stringWithFormat:@"window.NativeUtil.restoreBuyProductSuccessCallback(\"%@\")", strId];//恢复支付失成功回调
    if (![fnStr isEqualToString:@""]) {
        [CCCUtil callJsCode:fnStr];
    }
}
 
- (void) test1{
//    NSLog(@"-----ObjectToJs----test1-------");
    NSString *fnStr = [NSString stringWithFormat:@"window.NativeUtil.showRewardVideoADCallback()"];//拼接请求数据
    if (![fnStr isEqualToString:@""]) {
        [CCCUtil callJsCode:fnStr];
    }
}

@end

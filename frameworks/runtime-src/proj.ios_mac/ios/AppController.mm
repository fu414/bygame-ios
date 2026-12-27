/****************************************************************************
 Copyright (c) 2010-2013 cocos2d-x.org
 Copyright (c) 2013-2016 Chukong Technologies Inc.
 Copyright (c) 2017-2018 Xiamen Yaji Software Co., Ltd.

 http://www.cocos2d-x.org

 Permission is hereby granted, free of charge, to any person obtaining a copy
 of this software and associated documentation files (the "Software"), to deal
 in the Software without restriction, including without limitation the rights
 to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
 copies of the Software, and to permit persons to whom the Software is
 furnished to do so, subject to the following conditions:

 The above copyright notice and this permission notice shall be included in
 all copies or substantial portions of the Software.

 THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
 IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
 FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
 AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
 LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
 OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN
 THE SOFTWARE.
 ****************************************************************************/

#import "AppController.h"
#import "cocos2d.h"
#import "AppDelegate.h"
#import "RootViewController.h"
#import "SDKWrapper.h"
#import "platform/ios/CCEAGLView-ios.h"
#import <WechatOpenSDK/WXApi.h>
#import "CCCUtil.h"
#import "WeChatUtil.h"
#import "CloudClinkUtil.h"
#import <AMapFoundationKit/AMapFoundationKit.h>
#import "GVController.h"
#import <AuthenticationServices/AuthenticationServices.h>
#import "IAPUtil.h"

using namespace cocos2d;

@interface AppController()<WXApiDelegate,AMapLocationManagerDelegate,ASAuthorizationControllerDelegate,ASAuthorizationControllerPresentationContextProviding>
@end
@implementation AppController
Application* app = nullptr;
static NSString *locationAddress=@"";
static NSString *clipValueX=@"100";
static NSString *clipValueY=@"100";
@synthesize window;

#pragma mark -
#pragma mark Application lifecycle

- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {
    [[SDKWrapper getInstance] application:application didFinishLaunchingWithOptions:launchOptions];
    // Add the view controller's view to the window and display.
    float scale = [[UIScreen mainScreen] scale];
    CGRect bounds = [[UIScreen mainScreen] bounds];
    window = [[UIWindow alloc] initWithFrame: bounds];

    // cocos2d application instance
    app = new AppDelegate(bounds.size.width * scale, bounds.size.height * scale);
    app->setMultitouch(true);

    // Use RootViewController to manage CCEAGLView
    _viewController = [[RootViewController alloc]init];
#ifdef NSFoundationVersionNumber_iOS_7_0
    _viewController.automaticallyAdjustsScrollViewInsets = NO;
    _viewController.extendedLayoutIncludesOpaqueBars = NO;
    _viewController.edgesForExtendedLayout = UIRectEdgeAll;
#else
    _viewController.wantsFullScreenLayout = YES;
#endif
    // Set RootViewController to window
    if ( [[UIDevice currentDevice].systemVersion floatValue] < 6.0)
    {
        // warning: addSubView doesn't work on iOS6
        [window addSubview: _viewController.view];
    }
    else
    {
        // use this method on ios6
        [window setRootViewController:_viewController];
    }
    [window makeKeyAndVisible];
    //[[UIApplication sharedApplication] setStatusBarHidden:YES];
    [[UIApplication sharedApplication] setIdleTimerDisabled:YES];

    //run the cocos2d-x game scene
    app->start();

    //[AppController setOrientation:@"h"]; //支持手动切换时需要先指定屏幕方向

    //支付初始化
    [IAPUtil initIAPManager];

    //腾讯云语音(GCloudVoice)已移除：GVoice/ 与 libGCloudVoice.a 不再链接，GVController 保留同名桩类
    //[GVController gvInit:@"腾讯语音"];

    //游戏盾(CloudClink)已移除：anyun/libclinkAPI.a 不再链接，CloudClinkUtil 保留同名桩类
    //[CloudClinkUtil clinkInit:@"游戏盾"];

    //微信初始化
    [WeChatUtil wxInit:@"wechat"];

    //高德地图
    [AMapLocationManager updatePrivacyAgree:AMapPrivacyAgreeStatusDidAgree];
    [AMapLocationManager updatePrivacyShow:AMapPrivacyShowStatusDidShow privacyInfo:AMapPrivacyInfoStatusDidContain];
    [AMapServices sharedServices].apiKey=@"04b6f904577d7c862f210dff3626f4fa";
    [self configLocationManager];

    return YES;
}

- (void)applicationWillResignActive:(UIApplication *)application {
    /*
     Sent when the application is about to move from active to inactive state. This can occur for certain types of temporary interruptions (such as an incoming phone call or SMS message) or when the user quits the application and it begins the transition to the background state.
     Use this method to pause ongoing tasks, disable timers, and throttle down OpenGL ES frame rates. Games should use this method to pause the game.
     */
    app->onPause();
    [[SDKWrapper getInstance] applicationWillResignActive:application];
}

- (void)applicationDidBecomeActive:(UIApplication *)application {
    /*
     Restart any tasks that were paused (or not yet started) while the application was inactive. If the application was previously in the background, optionally refresh the user interface.
     */
    app->onResume();
    [[SDKWrapper getInstance] applicationDidBecomeActive:application];
}

- (void)applicationDidEnterBackground:(UIApplication *)application {
    /*
     Use this method to release shared resources, save user data, invalidate timers, and store enough application state information to restore your application to its current state in case it is terminated later.
     If your application supports background execution, called instead of applicationWillTerminate: when the user quits.
     */
    [[SDKWrapper getInstance] applicationDidEnterBackground:application];
}

- (void)applicationWillEnterForeground:(UIApplication *)application {
    /*
     Called as part of  transition from the background to the inactive state: here you can undo many of the changes made on entering the background.
     */
    [[SDKWrapper getInstance] applicationWillEnterForeground:application];
}

- (void)applicationWillTerminate:(UIApplication *)application
{
    [self cleanLocation];
    [[SDKWrapper getInstance] applicationWillTerminate:application];
    delete app;
    app = nil;
}

- (BOOL)application:(UIApplication *)app openURL:(NSURL *)url options:(NSDictionary<UIApplicationOpenURLOptionsKey,id> *)options {
    NSArray * array = [url.absoluteString componentsSeparatedByString:@"://"];
    if (array.count > 0 && [array.firstObject isEqualToString:@"wx765087f9dcfc5f6f"]){
        return [WXApi handleOpenURL:url delegate:[WeChatUtil wechatDelegateSystem]];
    }
//    if (array.count > 0 && [array.firstObject isEqualToString:@"qiankun"]){
//        NSString *queryString=url.query;
//        NSMutableDictionary *queryData=[[NSMutableDictionary alloc] init];
//        for (NSString *param in [queryString componentsSeparatedByString:@"&"]) {
//            NSArray *elements=[param componentsSeparatedByString:@"="];
//            if ([elements count]<2)continue;
//            [queryData setObject:[elements objectAtIndex:1] forKeyedSubscript:[elements objectAtIndex:0]];
//        }
////        NSLog(@"参数解析---%@",queryData[@"roomId"]);
//        NSString *fnStr = [NSString stringWithFormat:@"window.sharedRoomId=%@", queryData[@"roomId"]];
//        if (![fnStr isEqualToString:@""]) {
//            [CCCUtil callJsCode:fnStr];
//        }
//    }
    return YES;
}

- (BOOL)application:(UIApplication *)application handleOpenURL:(NSURL *)url {
    NSArray * array = [url.absoluteString componentsSeparatedByString:@"://"];
    if (array.count > 0 && [array.firstObject isEqualToString:@"wx765087f9dcfc5f6f"]){
        return [WXApi handleOpenURL:url delegate:[WeChatUtil wechatDelegateSystem]];
    }
//    if (array.count > 0 && [array.firstObject isEqualToString:@"qiankun"]){
//        NSString *queryString=url.query;
//        NSMutableDictionary *queryData=[[NSMutableDictionary alloc] init];
//        for (NSString *param in [queryString componentsSeparatedByString:@"&"]) {
//            NSArray *elements=[param componentsSeparatedByString:@"="];
//            if ([elements count]<2)continue;
//            [queryData setObject:[elements objectAtIndex:1] forKeyedSubscript:[elements objectAtIndex:0]];
//        }
////        NSLog(@"参数解析---%@",queryData[@"roomId"]);
//        NSString *fnStr = [NSString stringWithFormat:@"window.sharedRoomId=%@", queryData[@"roomId"]];
//        if (![fnStr isEqualToString:@""]) {
//            [CCCUtil callJsCode:fnStr];
//        }
//    }
    return YES;
}

- (BOOL)application:(UIApplication *)application openURL:(NSURL *)url sourceApplication:(NSString *)sourceApplication annotation:(id)annotation {
    //处理通过openInstall URL scheme唤起App的数据
    NSArray * array = [url.absoluteString componentsSeparatedByString:@"://"];
    if (array.count > 0 && [array.firstObject isEqualToString:@"wx765087f9dcfc5f6f"]){
        return [WXApi handleOpenURL:url delegate:[WeChatUtil wechatDelegateSystem]];
    }
//    if (array.count > 0 && [array.firstObject isEqualToString:@"qiankun"]){
//        NSString *queryString=url.query;
//        NSMutableDictionary *queryData=[[NSMutableDictionary alloc] init];
//        for (NSString *param in [queryString componentsSeparatedByString:@"&"]) {
//            NSArray *elements=[param componentsSeparatedByString:@"="];
//            if ([elements count]<2)continue;
//            [queryData setObject:[elements objectAtIndex:1] forKeyedSubscript:[elements objectAtIndex:0]];
//        }
////        NSLog(@"参数解析---%@",queryData[@"roomId"]);
//        NSString *fnStr = [NSString stringWithFormat:@"window.sharedRoomId=%@", queryData[@"roomId"]];
//        if (![fnStr isEqualToString:@""]) {
//            [CCCUtil callJsCode:fnStr];
//        }
//    }
    return YES;
}

- (BOOL)application:(UIApplication *)application continueUserActivity:(NSUserActivity *)userActivity restorationHandler:(void (^)(NSArray<id<UIUserActivityRestoring>> * _Nullable))restorationHandler{
    return YES;
}

#pragma mark -
#pragma mark Memory management

- (void)applicationDidReceiveMemoryWarning:(UIApplication *)application {
    /*
     Free up as much memory as possible by purging cached data objects that can be recreated (or reloaded from disk) later.
     */
}

+ (void)openUrl:(NSString *)mark{
    NSURL *url=[NSURL URLWithString:mark];
//    NSLog(@"测试%@",url);
    [UIApplication.sharedApplication openURL:url options:nil completionHandler:nil];
}

#pragma location
- (void)configLocationManager {
    self.locationManager = [[AMapLocationManager alloc] init];
    [self.locationManager setDelegate:self];
    //设置不允许系统暂停定位
    [self.locationManager setPausesLocationUpdatesAutomatically:NO];
    //设置允许在后台定位
    [self.locationManager setAllowsBackgroundLocationUpdates:NO];
    //设置允许连续定位逆地理
    [self.locationManager setLocatingWithReGeocode:YES];
    //设置定位最小更新距离方法如下，单位米。当两次定位距离满足设置的最小更新距离时，SDK会返回符合要求的定位结果
    [self.locationManager setDistanceFilter:200];
}

+ (void)startLocation:(NSString *)mark {
    AppController *pApp = (AppController*)[[UIApplication sharedApplication] delegate];
    [pApp->_locationManager setLocatingWithReGeocode:YES];
    [pApp->_locationManager startUpdatingLocation];
}

- (void)cleanLocation {
    //停止定位
    [self.locationManager stopUpdatingLocation];
    [self.locationManager setDelegate:nil];
}

- (void)amapLocationManager:(AMapLocationManager *)manager doRequireLocationAuth:(CLLocationManager *)locationManager{
    [locationManager requestAlwaysAuthorization];
}

- (void)amapLocationManager:(AMapLocationManager *)manager didUpdateLocation:(CLLocation *)location reGeocode:(AMapLocationReGeocode *)reGeocode {
   if (reGeocode){
        NSMutableDictionary *aMapDict=[[NSMutableDictionary alloc] init];
        NSString *longitude=[[NSString alloc] initWithFormat:@"%f",location.coordinate.longitude];
        NSString *latitude=[[NSString alloc] initWithFormat:@"%f",location.coordinate.latitude];
        [aMapDict setObject:longitude forKey:@"longitude"];
        [aMapDict setObject:latitude forKey:@"latitude"];
        if(![self isBlankString:reGeocode.formattedAddress]) [aMapDict setObject:reGeocode.formattedAddress forKey:@"address"];
        if(![self isBlankString:reGeocode.country]) [aMapDict setObject:reGeocode.country forKey:@"country"];
        if(![self isBlankString:reGeocode.province]) [aMapDict setObject:reGeocode.province forKey:@"province"];
        if(![self isBlankString:reGeocode.city]) [aMapDict setObject:reGeocode.city forKey:@"city"];
        if(![self isBlankString:reGeocode.district]) [aMapDict setObject:reGeocode.district forKey:@"district"];
        NSString *locations=[CCCUtil converToJsonData:aMapDict];
        locationAddress = [[NSString alloc] initWithString:locations];
//        NSLog(@"获取定位:%@", locationAddress);
        NSString *fnStr = [NSString stringWithFormat:@"window.NativeUtil.onLocationCallback()"];
        if (![fnStr isEqualToString:@""]) {
            [CCCUtil callJsCode:fnStr];
        }
    }
}

- (void)amapLocationManager:(AMapLocationManager *)manager didFailWithError:(NSError *)error {
//    NSLog(@"locError:{%ld - %@};", (long)error.code, error.localizedDescription);
}

+ (NSString *)getLocation:(NSString *)mark{
    NSString *amapLocationAddress=[[NSString alloc] initWithString:locationAddress];
//    NSLog(@"获取定位:%@", amapLocationAddress);
    return amapLocationAddress;
}

- (UIInterfaceOrientationMask)application:(UIApplication *)application supportedInterfaceOrientationsForWindow:(UIWindow *)window{
    return UIInterfaceOrientationMaskLandscape;
//    return UIInterfaceOrientationMaskAll;//APP支持手动切换屏幕时需要使用此模式
}

+ (void)setOrientation:(NSString *)mark{
    if(@available(iOS 16.0, *)) {
        UIScene *windowScene = [[[UIApplication sharedApplication] connectedScenes] anyObject];
        UIWindowSceneGeometryPreferencesIOS *preferences = nil;
        if([mark isEqualToString:@"h"]){ 
            preferences = [[UIWindowSceneGeometryPreferencesIOS alloc] initWithInterfaceOrientations:UIInterfaceOrientationMaskLandscape];
        }else {
            preferences = [[UIWindowSceneGeometryPreferencesIOS alloc] initWithInterfaceOrientations:UIInterfaceOrientationMaskPortrait];
        }
        [(UIWindowScene *)windowScene requestGeometryUpdateWithPreferences:preferences errorHandler:^(NSError * _Nonnull error) {
//            NSLog(@"设置的方向----错误码%@",error);
        }];
//        NSLog(@"设置的方向----1%@",mark);
    }else{
        NSNumber *resetOrientation=[NSNumber numberWithInteger:UIInterfaceOrientationUnknown];
        [[UIDevice currentDevice] setValue:resetOrientation forKey:@"orientation"];
        if([mark isEqualToString:@"h"]){
//            NSLog(@"旋转屏幕-横屏%@",mark);
            NSNumber *targetOrientation=[NSNumber numberWithInteger:UIInterfaceOrientationLandscapeRight];
            [[UIDevice currentDevice] setValue:targetOrientation forKey:@"orientation"];
        }else{
//            NSLog(@"旋转屏幕-竖屏%@",mark);
            NSNumber *targetOrientation=[NSNumber numberWithInteger:UIInterfaceOrientationPortrait];
            [[UIDevice currentDevice] setValue:targetOrientation forKey:@"orientation"];
        }
    }

}

+ (void)pickAlbum:(NSString *)dict{
    NSData *data=[dict dataUsingEncoding:NSUTF8StringEncoding];
    NSDictionary *dictionary=[NSJSONSerialization JSONObjectWithData:data options:0 error:nil];
    NSNumber *needClip=[dictionary objectForKey:@"needClip"];
    NSNumber *clipX=[dictionary objectForKey:@"clipX"];
    NSString *clipStringX= [NSString stringWithFormat:@"%@",clipX];
    clipValueX = [[NSString alloc] initWithString:clipStringX];
    NSNumber *clipY=[dictionary objectForKey:@"clipY"];
    NSString *clipStringY= [NSString stringWithFormat:@"%@",clipY];
    clipStringY = [[NSString alloc] initWithString:clipStringY];
    NSUserDefaults *defaults=[NSUserDefaults standardUserDefaults];
    [defaults setObject:needClip forKey:@"needClip"];
//    NSString *photoName=[dictionary objectForKey:@"name"];
//    NSLog(@"takePhoto param = %@,%@",needClip,photoName);
    UIImagePickerController *pickerImage=[[UIImagePickerController alloc] init];
    if ([UIImagePickerController isSourceTypeAvailable:UIImagePickerControllerSourceTypePhotoLibrary]) {
        pickerImage.sourceType=UIImagePickerControllerSourceTypePhotoLibrary;
        pickerImage.mediaTypes=[UIImagePickerController availableMediaTypesForSourceType:pickerImage.sourceType];
    }
    AppController *pApp=(AppController*)[[UIApplication sharedApplication] delegate];
    pickerImage.delegate=pApp;
    pickerImage.allowsEditing=([needClip intValue] ==1?YES:NO);
    [pApp->_viewController presentViewController:((UIImagePickerController *)pickerImage) animated:YES completion:nil];
}

+ (void)pickCamera:(NSString *)dict{
    NSData *data = [dict dataUsingEncoding:NSUTF8StringEncoding];
    NSDictionary *dictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:nil];
    NSNumber *needClip = [dictionary objectForKey:@"needClip"];
    NSNumber *clipX=[dictionary objectForKey:@"clipX"];
    NSString *clipStringX= [NSString stringWithFormat:@"%@",clipX];
    clipValueX = [[NSString alloc] initWithString:clipStringX];
    NSNumber *clipY=[dictionary objectForKey:@"clipY"];
    NSString *clipStringY= [NSString stringWithFormat:@"%@",clipY];
    clipStringY = [[NSString alloc] initWithString:clipStringY];
//    NSString *photoName = [dictionary objectForKey:@"name"];
    NSUserDefaults *defaults =[NSUserDefaults standardUserDefaults];
    [defaults setObject:needClip forKey:@"needClip"];
//    NSLog(@"takePhoto param = %@,%@",needClip,photoName);
    UIImagePickerController *pickerImage = [[UIImagePickerController alloc] init];
    if([UIImagePickerController isSourceTypeAvailable:UIImagePickerControllerSourceTypeCamera]){
        pickerImage.sourceType = UIImagePickerControllerSourceTypeCamera;
        pickerImage.cameraDevice = UIImagePickerControllerCameraDeviceFront;
        //调用前置摄像头，后置摄像头为：UIImagePickerControllerCameraDeviceRear
    }
    AppController *pApp = (AppController*)[[UIApplication sharedApplication] delegate];
    pickerImage.delegate = pApp;
    pickerImage.allowsEditing = ([needClip intValue] == 1?YES:NO); // 传入是否可以裁剪参数
    [pApp->_viewController presentViewController:((UIImagePickerController *)pickerImage) animated:YES completion:nil];
}

- (void) imagePickerController:(UIImagePickerController *)picker didFinishPickingMediaWithInfo:(NSDictionary *)editingInfo{
//    NSLog(@"imagePickerController info = %@",editingInfo);
    NSString * fileName = [self getFormatTimeInterval:@".jpg"];
//    NSLog(@"fileName = %@",fileName);
    NSUserDefaults *defaults =[NSUserDefaults standardUserDefaults];
    NSNumber *needClip = [defaults objectForKey:@"needClip"];//根据键值取出是否需要裁剪
//    NSLog(@"保存的needClip==%@",needClip);
    if([needClip intValue] == 1){
        [self saveImage:editingInfo[UIImagePickerControllerEditedImage] WithName:fileName];
    }else{
        [self saveImage:editingInfo[UIImagePickerControllerOriginalImage] WithName:fileName];
    }
    [[picker presentingViewController] dismissViewControllerAnimated:YES completion:nil];
    [picker release];
}

//使用时间戳作为图片名称
-(NSString*)getFormatTimeInterval:(NSString *) fileType{
    UInt64 recordTime = [[NSDate date] timeIntervalSince1970] *1000 *1000;
    NSString * systemCurTime = [NSString stringWithFormat:@"%qu%@",recordTime,fileType];
    return systemCurTime;
}

- (void)saveImage:(UIImage *)tempImage WithName:(NSString *)imageName{
    NSData* imageData = UIImagePNGRepresentation(tempImage);
    NSString* documentPath = [NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES) objectAtIndex:0];
    NSString* totalPath = [documentPath stringByAppendingPathComponent:imageName];
    //保存到 document
    [imageData writeToFile:totalPath atomically:NO];
    NSString *base64Image = [self imageToString:tempImage];
    NSString *fnStr = [NSString stringWithFormat:@"window.NativeUtil.onPickImageResult(\"%@\",\"%@\")",totalPath,base64Image];
    if (![fnStr isEqualToString:@""]) {
        [CCCUtil callJsCode:fnStr];
    }
}

//图片转base64
- (NSString *)imageToString:(UIImage *)image {
    NSString *clipStringX=[[NSString alloc] initWithString:clipValueX];
    NSString *clipStringY=[[NSString alloc] initWithString:clipValueY];
    float clipX=[clipStringX floatValue];
    float clipY=[clipStringY floatValue];
    UIGraphicsBeginImageContext(CGSizeMake(clipX, clipY));
    [image drawInRect:CGRectMake(0,0,clipX,clipY)];
    UIImage *reImage=UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();
    NSData *imagedata = UIImageJPEGRepresentation(reImage,0.5); //压缩到0.3倍
    NSString *image64 = [imagedata base64EncodedStringWithOptions:0];
    return image64;
}

+ (void)appleLogin:(NSString *)mark{
    if (@available(iOS 13.0, *)) {
        //基于用户的Apple ID 授权用户，生成用户授权请求的一种机制
        ASAuthorizationAppleIDProvider *appleIdProvider = [[ASAuthorizationAppleIDProvider alloc] init];
        //创建新的Apple ID授权请求
        ASAuthorizationAppleIDRequest *request = appleIdProvider.createRequest;
        //在用户授权期间请求的联系信息
        request.requestedScopes = @[ASAuthorizationScopeEmail,ASAuthorizationScopeFullName];
        //由ASAuthorizationAppleIDProvider创建的授权请求，管理授权请求的控制器
        ASAuthorizationController *controller = [[ASAuthorizationController alloc] initWithAuthorizationRequests:@[request]];
        //设置授权控制器通知授权请求的成功与失败的代理
        AppController *pApp = (AppController*)[[UIApplication sharedApplication] delegate];
        controller.delegate = pApp;
        //提供展示上下文的代理，在这个上下文中，系统可以展示授权界面给用户
        controller.presentationContextProvider = pApp;
        [controller performRequests];
    }else{
//        NSLog(@"system is lower");
    }
}

#pragma mark - appleId登录代理方法
//授权成功的方法
- (void)authorizationController:(ASAuthorizationController *)controller didCompleteWithAuthorization:(ASAuthorization *)authorization  API_AVAILABLE(ios(13.0)){
    NSString *userId=@"";
    if ([authorization.credential isKindOfClass:[ASAuthorizationAppleIDCredential class]]) {
        ASAuthorizationAppleIDCredential *credential = (ASAuthorizationAppleIDCredential *)authorization.credential;
        //保存apple返回的唯一标识符
        [[NSUserDefaults standardUserDefaults] setObject:credential.user forKey:@"userIdentifier"];
        [[NSUserDefaults standardUserDefaults] synchronize];
        //处理JS层数据
        //授权成功后拿到返回的全部数据根据需要和后台交互
        userId = credential.user;
    }else if ([authorization.credential isKindOfClass:[ASPasswordCredential class]]) {
        ASPasswordCredential *pdCredential = (ASPasswordCredential *)authorization.credential;
        // 密码凭证对象的用户标识用户的唯一标识
        userId = pdCredential.user;
    }else{
//        NSLog(@"授权信息不符1");
    }
    if([self isBlankString:userId]) return;
    if ([userId isEqualToString:@""]){
//        NSLog(@"授权信息不符2");
        return;
    }
    NSString *fnStr = [NSString stringWithFormat:@"window.NativeUtil.appleLoginCallback(\"%@\")", userId];
//    NSLog(@"auth-user>>>>> %@",fnStr);
    [CCCUtil callJsCode:fnStr];
}

//授权失败的方法
- (void)authorizationController:(ASAuthorizationController *)controller didCompleteWithError:(NSError *)error  API_AVAILABLE(ios(13.0)){
//    NSLog(@"错误信息  %@",error);
    NSString *errorMsg;
    switch (error.code) {
        case ASAuthorizationErrorCanceled:
            errorMsg = @"您取消了授权请求";
            break;
        case ASAuthorizationErrorFailed:
            errorMsg = @"授权请求失败";
            break;
        case ASAuthorizationErrorInvalidResponse:
            errorMsg = @"授权请求无响应";
            break;
        case ASAuthorizationErrorNotHandled:
            errorMsg = @"未能处理授权请求";
            break;
        case ASAuthorizationErrorUnknown:
            errorMsg = @"授权请求发生未知原因错误";
            break;
        default:
            break;
    }
//    NSLog(@"errorMsg - %@",errorMsg);
}

- (nonnull ASPresentationAnchor)presentationAnchorForAuthorizationController:(nonnull ASAuthorizationController *)controller  API_AVAILABLE(ios(13.0)){
    return self.viewController.view.window;
}

- (BOOL)isBlankString:(NSString *)value {
    if (value == nil || value == NULL) return YES;
    if ([value isKindOfClass:[NSNull class]]) return YES;
    return NO;
}

@end

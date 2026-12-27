//
//  WeChatUtil.m
//  DDClient-mobile
//
//  Created by Andy on 2021/3/29.
//

#import "WeChatUtil.h"
#import "CCCUtil.h"

@implementation WeChatUtil

static WeChatUtil* instance=nil;

+(WeChatUtil *)wechatDelegateSystem{
    static dispatch_once_t onceToken ;
    dispatch_once(&onceToken, ^{
        instance = [[super allocWithZone:NULL] init] ;
    }) ;
    
    return instance ;
}

+(BOOL)wxInstalledCheck:(NSString *)mark{
    return [WXApi isWXAppInstalled];
}

+(void)wxInit:(NSString *)appKey{
    //微信初始化注册信息
//    NSLog(@"微信初始化%@",appKey);
    NSString *tempKey=@"wx765087f9dcfc5f6f";
    [WXApi registerApp:tempKey universalLink:@"https://open.weixin.qq.com"];
}

+(void)wxLogin:(NSString *)appId{
    //构造SendAuthReq结构体
    SendAuthReq *req = [[[SendAuthReq alloc] init] autorelease];
    req.scope = @"snsapi_userinfo";
    req.state=@"wx765087f9dcfc5f6f";
    req.openID=@"wx765087f9dcfc5f6f";
    //第三方向微信终端发送一个SendAuthReq消息结构，会切到微信终端程序界面。
    [WXApi sendReq:req completion:^(BOOL success) {
//        NSLog(@"登录请求");
    }];
}

-(void)onReq:(BaseReq *)req{
//    NSLog(@"req=====%@",req);
}

-(void)onResp:(BaseResp *)resp{
    NSString* fnStr = @"";
    if ([resp isKindOfClass:[SendAuthResp class]]) {
        if (resp.errCode == 0) {
            SendAuthResp *authResp = (SendAuthResp *)resp;
//            NSLog(@"CODE======%@",authResp.code);
            fnStr = [NSString stringWithFormat:@"window.NativeUtil.wxLoginCallback(\"%@\")", authResp.code];
        }
    } else if ([resp isKindOfClass:[SendMessageToWXResp class]]) {
        SendMessageToWXResp* sendMessageResp=(SendMessageToWXResp*)resp;
        switch (sendMessageResp.errCode) {
            case WXSuccess:
                break;
            case WXErrCodeUserCancel:
                break;
        }
    }
    if (![fnStr isEqualToString:@""]) {
        [CCCUtil callJsCode:fnStr];
    }
}

// 发送分享请求
-(void)sendReqWithMessage:(WXMediaMessage*)message Text:(NSString*)text Scene:(NSNumber*)scene{
    SendMessageToWXReq* req = [[SendMessageToWXReq alloc] init];
    req.scene = [self getWXScene:[scene intValue]]; // 分享到场景
    // text不为空，则是文本内容；反之，则是多媒体内容
    if ([text isEqualToString:@""] || text == nullptr) {
        req.bText = NO;
        req.message = message;
    } else {
        req.bText = YES;
        req.text = text;
    }
    [WXApi sendReq:req completion:^(BOOL success) {
//        NSLog(@"分享请求");
    }];
}

// 获取目标场景
-(WXScene)getWXScene:(int)index{
    // 聊天界面、朋友圈、收藏
    WXScene scenes[] = {WXSceneSession, WXSceneTimeline, WXSceneFavorite};
    return scenes[index];
}

+(void)wxShareText:(NSNumber *)scene text:(NSString *)text{
    WeChatUtil* platform = [WeChatUtil wechatDelegateSystem];
    [platform sendReqWithMessage:nullptr Text:text Scene:scene];
}

+(void)wxShareImage:(NSNumber *)scene path:(NSString *)path{
    WXMediaMessage* message = [WXMediaMessage message];
    [message setThumbImage:[UIImage imageNamed:@"icon"]];
    WXImageObject* imageObject = [WXImageObject object];
    imageObject.imageData = [NSData dataWithContentsOfFile:path];
//    NSLog(@"imageData:%@",imageObject.imageData);
    message.mediaObject = imageObject;
    WeChatUtil* platform = [WeChatUtil wechatDelegateSystem];
    [platform sendReqWithMessage:message Text:nullptr Scene:scene];
}

+(void)wxShareWithUrl:(NSNumber *)scene url:(NSString *)url title:(NSString *)title content:(NSString *)content{
    WXMediaMessage* message = [WXMediaMessage message];
    message.title = title; // 标题
    message.description = content; // 描述内容
    [message setThumbImage:[UIImage imageNamed:@"icon"]]; // 显示的logo图片
    WXWebpageObject* webpageObject = [WXWebpageObject object];
    webpageObject.webpageUrl = url; // 点击分享后跳转的链接
    message.mediaObject = webpageObject;
    WeChatUtil* platform = [WeChatUtil wechatDelegateSystem];
    [platform sendReqWithMessage:message Text:@"" Scene:scene];
}

@end

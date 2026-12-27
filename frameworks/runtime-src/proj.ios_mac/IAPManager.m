//
//  IAPManager.m
//  PengLai-mobile
//
//  Created by Andy on 2022/10/19.
//

#import "IAPManager.h"
#import "IAPUtil.h"

@implementation IAPManager

//初始化
-(void) attachObserver{
//    NSLog(@"AttachObserver");
    [[SKPaymentQueue defaultQueue] addTransactionObserver:self];
}

//判断用户是否可以付费
-(BOOL) canMakePayment{
    return [SKPaymentQueue canMakePayments];
}

//已内购的内容，恢复购买
-(void) restore:(NSString *)productIdentifier{
//    NSLog(@"Restore");
    [[SKPaymentQueue defaultQueue]  restoreCompletedTransactions];
}

//请求商品数据
-(void) requestProductData:(NSString *)productIdentifiers{
    NSArray *idArray = [productIdentifiers componentsSeparatedByString:@"\t"];
    NSSet *idSet = [NSSet setWithArray:idArray];
    [self sendRequest:idSet];
}

-(void)sendRequest:(NSSet *)idSet{
    SKProductsRequest *request = [[SKProductsRequest alloc] initWithProductIdentifiers:idSet];
    request.delegate = self;
    [request start];
}

-(void)productsRequest:(SKProductsRequest *)request didReceiveResponse:(SKProductsResponse *)response{
//    NSLog(@"-----------收到产品反馈信息--------------");
    NSArray *products = response.products;
//    NSLog(@"产品Product ID:%@",response.invalidProductIdentifiers);
//    NSLog(@"产品付费数量: %d", (int)[products count]);
    // populate UI
    for (SKProduct *p in products) {
//        NSLog(@"product info");
//        NSLog(@"SKProduct 描述信息%@", [products description]);
//        NSLog(@"产品标题 %@" , p.localizedTitle);
//        NSLog(@"产品描述信息: %@" , p.localizedDescription);
//        NSLog(@"价格: %@" , p.price);
//        NSLog(@"Product id: %@" , p.productIdentifier);
        NSString *pps= [self productInfo:p];
        [[IAPUtil sharedSingleton] showProductList:pps];
    }
    
    for(NSString *invalidProductId in response.invalidProductIdentifiers){
//        NSLog(@"Invalid product id:%@",invalidProductId);
    }
    
    // [request autorelease];
}

//请求购买
-(void)buyRequest:(NSString *)productIdentifier{
    NSArray* transactions=[SKPaymentQueue defaultQueue].transactions;
//    NSLog(@"请求购买**************************************************************%@",productIdentifier);
//    productIndentify=productIdentifier;
    if(transactions.count>0){
        for(SKPaymentTransaction *tran in transactions){
//            NSLog(@"**************************************************************%ld",(long)tran.transactionState);
            //    检查是否有完成的交易
            SKPaymentTransaction* transaction =[transactions firstObject];
            if(tran.transactionState==SKPaymentTransactionStatePurchasing){
//                NSLog(@"----------------------%ld",(long)tran.transactionState);
                [[SKPaymentQueue defaultQueue] finishTransaction:tran];
                return;
            }
        }
    }
    SKPayment *payment = [SKPayment paymentWithProductIdentifier:productIdentifier];
    [[SKPaymentQueue defaultQueue] addPayment:payment];
}

-(NSString *)productInfo:(SKProduct *)product{
    NSArray *info = [NSArray arrayWithObjects:product.localizedTitle,product.localizedDescription,product.price,product.productIdentifier, nil];
    return [info componentsJoinedByString:@"\t"];
}

-(NSString *)transactionInfo:(SKPaymentTransaction *)transaction{
    return [self encode:(uint8_t *)transaction.transactionReceipt.bytes length:transaction.transactionReceipt.length];
    //return [[NSString alloc] initWithData:transaction.transactionReceipt encoding:NSASCIIStringEncoding];
}

-(NSString *)encode:(const uint8_t *)input length:(NSInteger) length{
    static char table[] = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/=";
    NSMutableData *data = [NSMutableData dataWithLength:((length+2)/3)*4];
    uint8_t *output = (uint8_t *)data.mutableBytes;
    
    for(NSInteger i=0; i<length; i+=3){
        NSInteger value = 0;
        for (NSInteger j= i; j<(i+3); j++) {
            value<<=8;
            
            if(j<length){
                value |=(0xff & input[j]);
            }
        }
        
        NSInteger index = (i/3)*4;
        output[index + 0] = table[(value>>18) & 0x3f];
        output[index + 1] = table[(value>>12) & 0x3f];
        output[index + 2] = (i+1)<length ? table[(value>>6) & 0x3f] : '=';
        output[index + 3] = (i+2)<length ? table[(value>>0) & 0x3f] : '=';
    }
    
    return [[NSString alloc] initWithData:data encoding:NSASCIIStringEncoding];
}

//回执
-(void) provideContent:(SKPaymentTransaction *)transaction{
    //UnitySendMessage("IOSIAPMgr", "ProvideContent", [[self transactionInfo:transaction] UTF8String]);
}

//沙盒测试环境验证
#define SANDBOX @"https://sandbox.itunes.apple.com/verifyReceipt"
//正式环境验证
#define AppStore @"https://buy.itunes.apple.com/verifyReceipt"

/**
 *  验证购买，避免越狱软件模拟苹果请求达到非法购买问题
 *
 */
-(void)verifyPurchaseWithPaymentTransaction:(SKPaymentTransaction *)transaction{
    //从沙盒中获取交易凭证并且拼接成请求体数据
    NSURL *receiptUrl=[[NSBundle mainBundle] appStoreReceiptURL];
    NSData *receiptData=[NSData dataWithContentsOfURL:receiptUrl];
    NSString *receiptString=[receiptData base64EncodedStringWithOptions:NSDataBase64EncodingEndLineWithLineFeed];//转化为base64字符串
//    NSString *nReceiptString=[receiptString stringByReplacingOccurrencesOfString:@"\n" withString:@""];
//    NSString *rReceiptString=[nReceiptString stringByReplacingOccurrencesOfString:@"\r" withString:@""];
//    NSLog(@"转义数据:%@",rReceiptString);
    [[IAPUtil sharedSingleton] buyProcuctSuccessCallback:transaction.transactionIdentifier receipt:receiptString];
//    NSString *bodyString = [NSString stringWithFormat:@"{\"receipt-data\" : \"%@\"}", receiptString];//拼接请求数据
//    NSData *bodyData = [bodyString dataUsingEncoding:NSUTF8StringEncoding];
//    NSLog(@"BODY_DATA%@----",receiptString);
//    NSLog(@"BODY_ID%@----",transaction.transactionIdentifier);    
//    //测试方法
//    //测试的时候填写沙盒路径，上APPStore的时候填写正式环境路径
//    NSURL *url=[NSURL URLWithString:SANDBOX];
//    NSMutableURLRequest *requestM=[NSMutableURLRequest requestWithURL:url];
//    requestM.HTTPBody=bodyData;
//    requestM.HTTPMethod=@"POST";
//    //创建连接并发送同步请求
//    NSError *error=nil;
//    NSData *responseData=[NSURLConnection sendSynchronousRequest:requestM returningResponse:nil error:&error];
//    if (error) {
//        NSLog(@"验证购买过程中发生错误，错误信息：%@",error.localizedDescription);
//        return;
//    }
//    NSDictionary *dic=[NSJSONSerialization JSONObjectWithData:responseData options:NSJSONReadingAllowFragments error:nil];
//    NSLog(@"%@",dic);
//    if([dic[@"status"] intValue]==0){
//        NSDictionary *dicReceipt= dic[@"receipt"];
//        NSLog(@"购买成功--------------%@",dicReceipt);
//        NSDictionary *dicInApp=[dicReceipt[@"in_app"] firstObject];
//        for(NSDictionary *tmp in dicReceipt[@"in_app"]){
//            // NSLog(@"+++++++++++%@",dicInApp);
//            NSString *productIdentifier= tmp[@"product_id"];//读取产品标识
//            NSString *transactionId=tmp[@"transaction_id"];//交易凭证号
////            NSLog(@"+++++++++++++++++++++++++++++++++++++%@----%@+-+-+-%@",productIdentifier,transactionId,productIndentify);
////            NSLog(@"xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx%@",productIndentify);
//            //如果是消耗品则记录购买数量，非消耗品则记录是否购买过
//            NSUserDefaults *defaults=[NSUserDefaults standardUserDefaults];
////            if ([productIdentifier isEqualToString:productIndentify]) {
////                NSInteger purchasedCount=[defaults integerForKey:productIdentifier];//已购买数量
////                [[NSUserDefaults standardUserDefaults] setInteger:(purchasedCount+1) forKey:productIdentifier];
////                [[IAPUtil sharedSingleton] buyProcuctSuccessCallback:productIdentifier];
////                break;
////            }else{
//                [[NSUserDefaults standardUserDefaults] setBool:YES forKey:productIdentifier];
//                [[IAPUtil sharedSingleton] buyProcuctSuccessCallback:receiptString];
//                break;
////            }
//        }
//    }else{
//        NSLog(@"购买失败，未通过验证！");
//        [[IAPUtil sharedSingleton] buyProcuctFailedCallback:receiptString];
//    }
}

//从App Store支付
- (BOOL)paymentQueue:(SKPaymentQueue *)queue shouldAddStorePayment:(SKPayment *)payment forProduct:(SKProduct *)product {
//    NSLog(@"从App Store支付");
    //bool _is =  paySuccess;
    //根据product.productIdentifier去判断是否去直接弹出购买弹窗
//    if ([product.productIdentifier isEqualToString:@"buy_gems_cost_6"]) {
//        return true;
//    }
    return true;
}

//监听购买结果
- (void)paymentQueue:(SKPaymentQueue *)queue updatedTransactions:(NSArray *)transaction{
    for(SKPaymentTransaction *tran in transaction){
        switch (tran.transactionState) {
            case SKPaymentTransactionStatePurchased:
            {
//                NSLog(@"交易完成");
                // 发送到苹果服务器验证凭证
                [self verifyPurchaseWithPaymentTransaction:tran];
                [[SKPaymentQueue defaultQueue] finishTransaction:tran];
            }
                break;
            case SKPaymentTransactionStatePurchasing:
//                NSLog(@"商品添加进列表");
                break;
            case SKPaymentTransactionStateRestored:
            {
//                NSLog(@"交易状态恢复");
                [[SKPaymentQueue defaultQueue] finishTransaction:tran];
            }
                break;
            case SKPaymentTransactionStateFailed:
            {
//                NSLog(@"交易取消");
//                UIAlertView *mBoxView = [[UIAlertView alloc]
//                                         initWithTitle:@"支付提示"
//                                         message:@"交易已取消"
//                                         delegate:nil
//                                         cancelButtonTitle:nil
//                                         otherButtonTitles:@"OK", nil];
//                [mBoxView show];
                [[SKPaymentQueue defaultQueue] finishTransaction:tran];
                [[IAPUtil sharedSingleton] buyProcuctFailedCallback:@""];
                //[[IAPUtil sharedSingleton] test1];
            }
                break;
            default:
            {
                [[SKPaymentQueue defaultQueue] finishTransaction:tran];
            }
                break;
        }
    }
}

-(void) completeTransaction:(SKPaymentTransaction *)transaction{
//    NSLog(@"Comblete transaction : %@",transaction.transactionIdentifier);
    [self provideContent:transaction];
    [[SKPaymentQueue defaultQueue] finishTransaction:transaction];
}

-(void) failedTransaction:(SKPaymentTransaction *)transaction{
//    NSLog(@"Failed transaction : %@",transaction.transactionIdentifier);
    if (transaction.error.code != SKErrorPaymentCancelled) {
//        NSLog(@"!Cancelled");
    }
    [[SKPaymentQueue defaultQueue] finishTransaction:transaction];
}

-(void) restoreTransaction:(SKPaymentTransaction *)transaction{
//    NSLog(@"Restore transaction : %@",transaction.transactionIdentifier);
    [[SKPaymentQueue defaultQueue] finishTransaction:transaction];
}

//已内购的内容，恢复购买时回掉
-(void) paymentQueueRestoreCompletedTransactionsFinished:(SKPaymentQueue *)queue {
//    NSLog (@"received restored transactions: %lu", (unsigned long)queue.transactions.count);
    //没有购买过
    if (queue.transactions.count==0) return;
    //购买过
    for (SKPaymentTransaction *transaction in queue.transactions){
        NSString *productID = transaction.payment.productIdentifier;
//        NSLog(@"Restore transaction : %@",transaction.payment.productIdentifier);
        [[IAPUtil sharedSingleton] restoreBuyProductSuccessCallback:productID];
        
    }
    
//    UIAlertView *mBoxView = [[UIAlertView alloc]
//                             initWithTitle:@"支付提示"
//                             message:@"已恢复购买"
//                             delegate:nil
//                             cancelButtonTitle:nil
//                             otherButtonTitles:@"OK", nil];
//    [mBoxView show];
}

@end

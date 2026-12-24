// BSRX 最小構成 (Day 4): ログを 1 行出すだけ + REGeared の laserx.framework が
// 提供していたシンボルの互換実装。
//
// 背景 (v0.3 が起動即落ちした原因):
//   素の Brawl Stars (laser) や同梱の Scid / GoogleDataTransport / SnowplowTracker は、
//   REGeared が laserx.framework に置き換える前の「Supercell 本家 laserx.framework」が
//   export していたシンボルを import している。REGeared の laserx はそれらを同じ名前で
//   提供していたが、v0.3 の自前 dylib は何も export していなかったため、起動時に dyld が
//   "Symbol not found" で即落ちする。
//     - laser:                                            _OBJC_CLASS_$_AppAttestation
//       (起動時に +[AppAttestation check:] を 32 バイトの challenge で呼ぶ)
//     - Scid / GoogleDataTransport / SnowplowTracker:    _kCFBundleVerzionKey
//   (数値は 70.888 の IPA 内の実バイナリを bind / chained fixups まで解析して確認)
//
// ビルド方法は src/BUILD_MACOS.md を参照。
#import <Foundation/Foundation.h>

#ifndef BSRX_VERSION
#define BSRX_VERSION "0.4.0-dev"
#endif

// Scid などが参照する文字列定数。CoreFoundation の kCFBundleVersionKey と同じく
// 「NSString へのポインタ」として定義する (名前は REGeared laserx の export 名そのまま)。
extern "C" NSString * const kCFBundleVerzionKey = @"CFBundleVersion";

// laser が起動時に +[AppAttestation check:] を呼ぶ。REGeared の laserx での挙動:
//   - challenge の長さが 32 バイトでなければ nil を返す
//   - 32 バイトなら 80 バイトの NSData を返す
// 中身の生成ロジックはまだ再現できていないので、いまは 80 バイトのダミーを返す。
@interface AppAttestation : NSObject
+ (NSData *)check:(NSData *)challenge;
@end

@implementation AppAttestation

+ (NSData *)check:(NSData *)challenge {
    if (challenge.length != 32) {
        return nil;
    }
    NSMutableData *out = [NSMutableData dataWithData:challenge];
    uint8_t pad[48];
    arc4random_buf(pad, sizeof(pad));
    [out appendBytes:pad length:sizeof(pad)];
    NSLog(@"[BSRX] AppAttestation check: dummy assertion (%lu bytes)", (unsigned long)out.length);
    return out;
}

@end

__attribute__((constructor)) static void bsrx_min_ctor(void) {
    NSLog(@"[BSRX] dylib loaded (minimal+compat) version=%s", BSRX_VERSION);
}

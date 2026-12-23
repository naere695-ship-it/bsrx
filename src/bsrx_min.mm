// BSRX 最小構成 (Day 2): 読み込まれたらログを 1 行出すだけ。
// フックも UI も無いので、「dylib がちゃんとロードされるか」の切り分け用。
// ビルド方法は src/BUILD_MACOS.md を参照。
#import <Foundation/Foundation.h>

#ifndef BSRX_VERSION
#define BSRX_VERSION "0.1.0-dev"
#endif

__attribute__((constructor)) static void bsrx_min_ctor(void) {
    NSLog(@"[BSRX] dylib loaded (minimal) version=%s", BSRX_VERSION);
}

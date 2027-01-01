#import <CoreGraphics/CoreGraphics.h>
#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// A virtual display. It exists until this process ends.
@interface SFVirtualDisplay : NSObject

/// False if this macOS version no longer has the private classes we need.
@property(class, readonly) BOOL isSupported;
@property(readonly) CGDirectDisplayID displayID;

/// Width and height are in points. With `retina`, the display has twice as many pixels each way.
/// Returns nil if macOS refuses to create the display.
- (nullable instancetype)initWithName:(NSString *)name
                                width:(unsigned int)width
                               height:(unsigned int)height
                               retina:(BOOL)retina
                               vendor:(unsigned int)vendor NS_DESIGNATED_INITIALIZER;
- (instancetype)init NS_UNAVAILABLE;

@end

NS_ASSUME_NONNULL_END

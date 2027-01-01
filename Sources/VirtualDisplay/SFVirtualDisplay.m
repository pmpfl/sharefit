#import "SFVirtualDisplay.h"

// Private CoreGraphics API, not in the SDK. Apple may change it in any macOS release, so the
// classes are looked up by name at run time: if they are gone we report it instead of crashing.

@interface CGVirtualDisplayMode : NSObject
- (instancetype)initWithWidth:(unsigned int)width height:(unsigned int)height refreshRate:(double)refreshRate;
@end

@interface CGVirtualDisplaySettings : NSObject
@property(nonatomic) unsigned int hiDPI;
@property(nonatomic, strong) NSArray *modes;
@end

@interface CGVirtualDisplayDescriptor : NSObject
@property(nonatomic, strong) dispatch_queue_t queue;
@property(nonatomic, strong) NSString *name;
@property(nonatomic) unsigned int maxPixelsWide;
@property(nonatomic) unsigned int maxPixelsHigh;
@property(nonatomic) CGSize sizeInMillimeters;
@property(nonatomic) unsigned int serialNum;
@property(nonatomic) unsigned int productID;
@property(nonatomic) unsigned int vendorID;
@end

@interface CGVirtualDisplay : NSObject
@property(nonatomic, readonly) CGDirectDisplayID displayID;
- (instancetype)initWithDescriptor:(CGVirtualDisplayDescriptor *)descriptor;
- (BOOL)applySettings:(CGVirtualDisplaySettings *)settings;
@end

static const double kWidthInMillimeters = 331;

@implementation SFVirtualDisplay {
    CGVirtualDisplay *_display;
}

+ (BOOL)isSupported {
    return NSClassFromString(@"CGVirtualDisplay") && NSClassFromString(@"CGVirtualDisplayDescriptor") &&
           NSClassFromString(@"CGVirtualDisplaySettings") && NSClassFromString(@"CGVirtualDisplayMode");
}

- (nullable instancetype)initWithName:(NSString *)name
                                width:(unsigned int)width
                               height:(unsigned int)height
                               retina:(BOOL)retina
                               vendor:(unsigned int)vendor {
    self = [super init];
    if (!self || !SFVirtualDisplay.isSupported || width == 0 || height == 0) return nil;
    unsigned int scale = retina ? 2 : 1;

    CGVirtualDisplayDescriptor *descriptor = [NSClassFromString(@"CGVirtualDisplayDescriptor") new];
    descriptor.queue = dispatch_get_main_queue();
    descriptor.name = name;
    descriptor.maxPixelsWide = width * scale;
    descriptor.maxPixelsHigh = height * scale;
    descriptor.sizeInMillimeters = CGSizeMake(kWidthInMillimeters, kWidthInMillimeters * height / width);
    descriptor.vendorID = vendor;
    descriptor.productID = scale;
    descriptor.serialNum = width * 10000 + height;

    // Retina needs both sizes: the full pixel size and the "looks like" size.
    Class modeClass = NSClassFromString(@"CGVirtualDisplayMode");
    NSMutableArray *modes = [NSMutableArray array];
    for (unsigned int s = scale; s >= 1; s--) {
        id mode = [[modeClass alloc] initWithWidth:width * s height:height * s refreshRate:60];
        if (mode) [modes addObject:mode];
    }
    CGVirtualDisplaySettings *settings = [NSClassFromString(@"CGVirtualDisplaySettings") new];
    settings.hiDPI = retina ? 1 : 0;
    settings.modes = modes;

    _display = [[NSClassFromString(@"CGVirtualDisplay") alloc] initWithDescriptor:descriptor];
    if (!_display || ![_display applySettings:settings]) return nil;
    return self;
}

- (CGDirectDisplayID)displayID {
    return _display.displayID;
}

@end

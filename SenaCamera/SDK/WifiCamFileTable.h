#import <Foundation/Foundation.h>
#include "ICatchtekControl.h"

@interface WifiCamFileTable : NSObject

@property (nonatomic) vector<shared_ptr<ICatchFile>> fileList;
@property (nonatomic) unsigned long long fileStorage;

-(id)initWithParameters:(vector<shared_ptr<ICatchFile>>)nFileList
         andFileStorage:(unsigned long long)nFileStorage;

@end

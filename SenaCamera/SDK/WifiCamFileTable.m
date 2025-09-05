#import "WifiCamFileTable.h"


@implementation WifiCamFileTable

@synthesize fileList;
@synthesize fileStorage;

-(id)initWithParameters:(vector<shared_ptr<ICatchFile>>)nFileList
         andFileStorage:(unsigned long long)nFileStorage
{
  WifiCamFileTable *table = [[WifiCamFileTable alloc] init];
  table.fileList = nFileList;
  table.fileStorage = nFileStorage;
  return table;
}

@end

#import "BalanceTrailController.h"
#import "AppBackground.h"
#import "GlassCard.h"
#import "RosterVault.h"
#import "CoachoryUI.h"

@interface BalanceTrailCell : UITableViewCell
- (void)configureWithTransaction:(NSDictionary *)transaction;
@end

@implementation BalanceTrailCell

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        self.backgroundColor = UIColor.clearColor;
        self.selectionStyle = UITableViewCellSelectionStyleNone;
    }
    return self;
}

- (void)prepareForReuse {
    [super prepareForReuse];
    for (UIView *view in self.contentView.subviews) { [view removeFromSuperview]; }
}

- (void)configureWithTransaction:(NSDictionary *)transaction {
    GlassCard *card = [[GlassCard alloc] initWithContentInsets:UIEdgeInsetsMake(14, 14, 14, 14)];
    card.cardCornerRadius = 14;
    [self.contentView addSubview:card];
    
    NSInteger change = [transaction[@"changeAmount"] integerValue];
    UIColor *accent = change < 0 ? [UIColor colorWithRed:1.00 green:0.48 blue:0.10 alpha:1.0] : [UIColor colorWithRed:0.10 green:0.73 blue:0.44 alpha:1.0];
    
    UIImageView *icon = [UIImageView new];
    icon.translatesAutoresizingMaskIntoConstraints = NO;
    icon.image = [UIImage imageNamed:change < 0 ? @"Curl" : @"Flexion"];
    icon.contentMode = UIViewContentModeScaleAspectFit;
    [card.contentView addSubview:icon];
    
    UILabel *title = [UILabel new];
    title.translatesAutoresizingMaskIntoConstraints = NO;
    title.text = [CoachoryUI coachoryDisplayNameForCode:transaction[@"type"]] ?: @"Session Update";
    title.font = [UIFont systemFontOfSize:15 weight:UIFontWeightSemibold];
    title.textColor = [UIColor colorWithRed:0.02 green:0.12 blue:0.36 alpha:1.0];
    [card.contentView addSubview:title];
    
    UILabel *date = [UILabel new];
    date.translatesAutoresizingMaskIntoConstraints = NO;
    date.text = transaction[@"date"] ?: @"";
    date.font = [UIFont systemFontOfSize:12 weight:UIFontWeightRegular];
    date.textColor = [CoachoryUI mutedInkColor];
    [card.contentView addSubview:date];
    
    UILabel *changeLabel = [UILabel new];
    changeLabel.translatesAutoresizingMaskIntoConstraints = NO;
    changeLabel.text = [NSString stringWithFormat:@"%+ld", (long)change];
    changeLabel.font = [UIFont systemFontOfSize:18 weight:UIFontWeightMedium];
    changeLabel.textColor = accent;
    changeLabel.textAlignment = NSTextAlignmentRight;
    [card.contentView addSubview:changeLabel];
    
    UILabel *balance = [UILabel new];
    balance.translatesAutoresizingMaskIntoConstraints = NO;
    balance.text = [NSString stringWithFormat:@"%@ left", transaction[@"balanceAfter"] ?: @0];
    balance.font = [UIFont systemFontOfSize:11 weight:UIFontWeightRegular];
    balance.textColor = [CoachoryUI mutedInkColor];
    balance.textAlignment = NSTextAlignmentRight;
    [card.contentView addSubview:balance];
    
    UILabel *notes = [UILabel new];
    notes.translatesAutoresizingMaskIntoConstraints = NO;
    notes.text = [transaction[@"notes"] length] ? transaction[@"notes"] : @"Session balance updated";
    notes.font = [UIFont systemFontOfSize:12 weight:UIFontWeightRegular];
    notes.textColor = [CoachoryUI mutedInkColor];
    notes.numberOfLines = 2;
    [card.contentView addSubview:notes];
    
    [NSLayoutConstraint activateConstraints:@[
        [card.topAnchor constraintEqualToAnchor:self.contentView.topAnchor constant:6],
        [card.leadingAnchor constraintEqualToAnchor:self.contentView.leadingAnchor constant:12],
        [card.trailingAnchor constraintEqualToAnchor:self.contentView.trailingAnchor constant:-12],
        [card.bottomAnchor constraintEqualToAnchor:self.contentView.bottomAnchor constant:-6],
        
        [icon.leadingAnchor constraintEqualToAnchor:card.contentView.leadingAnchor],
        [icon.topAnchor constraintEqualToAnchor:card.contentView.topAnchor],
        [icon.widthAnchor constraintEqualToConstant:36],
        [icon.heightAnchor constraintEqualToConstant:36],
        [title.leadingAnchor constraintEqualToAnchor:icon.trailingAnchor constant:12],
        [title.topAnchor constraintEqualToAnchor:icon.topAnchor],
        [title.trailingAnchor constraintLessThanOrEqualToAnchor:changeLabel.leadingAnchor constant:-10],
        [date.leadingAnchor constraintEqualToAnchor:title.leadingAnchor],
        [date.topAnchor constraintEqualToAnchor:title.bottomAnchor constant:5],
        [changeLabel.trailingAnchor constraintEqualToAnchor:card.contentView.trailingAnchor],
        [changeLabel.topAnchor constraintEqualToAnchor:card.contentView.topAnchor],
        [changeLabel.widthAnchor constraintEqualToConstant:64],
        [balance.trailingAnchor constraintEqualToAnchor:changeLabel.trailingAnchor],
        [balance.topAnchor constraintEqualToAnchor:changeLabel.bottomAnchor constant:4],
        [notes.leadingAnchor constraintEqualToAnchor:title.leadingAnchor],
        [notes.trailingAnchor constraintEqualToAnchor:card.contentView.trailingAnchor],
        [notes.topAnchor constraintEqualToAnchor:date.bottomAnchor constant:10],
        [notes.bottomAnchor constraintEqualToAnchor:card.contentView.bottomAnchor]
    ]];
}

@end

@interface BalanceTrailController ()
@property (nonatomic) NSString *clientId;
@property (nonatomic) NSArray *items;
@end

@implementation BalanceTrailController

- (instancetype)initWithClientId:(NSString *)clientId {
    self = [super initWithStyle:UITableViewStylePlain];
    if (self) { _clientId = clientId; }
    return self;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"";
    self.tableView.backgroundColor = UIColor.clearColor;
    self.tableView.backgroundView = [AppBackground new];
    self.tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    self.tableView.showsVerticalScrollIndicator = NO;
    self.tableView.contentInset = UIEdgeInsetsMake(0, 0, 24, 0);
    [self.tableView registerClass:BalanceTrailCell.class forCellReuseIdentifier:@"balanceCell"];
    [self reloadItems];
    self.tableView.tableHeaderView = [self headerView];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self.navigationController setNavigationBarHidden:YES animated:animated];
    [self reloadItems];
    [self.tableView reloadData];
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    [self.navigationController setNavigationBarHidden:NO animated:animated];
}

- (void)reloadItems {
    NSPredicate *predicate = [NSPredicate predicateWithFormat:@"clientId == %@", self.clientId];
    self.items = [[RosterVault sharedVault].transactions filteredArrayUsingPredicate:predicate];
}

- (UIView *)headerView {
    UIView *header = [[UIView alloc] initWithFrame:CGRectMake(0, 0, self.view.bounds.size.width, 118)];
    header.backgroundColor = UIColor.clearColor;
    
    UIButton *back = [UIButton buttonWithType:UIButtonTypeCustom];
    back.translatesAutoresizingMaskIntoConstraints = NO;
    back.backgroundColor = [UIColor colorWithWhite:1 alpha:0.72];
    back.layer.cornerRadius = 10;
    [back setImage:[[UIImage imageNamed:@"Stamina"] imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal] forState:UIControlStateNormal];
    back.imageView.contentMode = UIViewContentModeScaleAspectFit;
    [back addTarget:self action:@selector(goBack) forControlEvents:UIControlEventTouchUpInside];
    [header addSubview:back];
    
    UILabel *title = [UILabel new];
    title.translatesAutoresizingMaskIntoConstraints = NO;
    title.text = @"Session Balance";
    title.font = [UIFont systemFontOfSize:24 weight:UIFontWeightMedium];
    title.textColor = [UIColor colorWithRed:0.02 green:0.12 blue:0.36 alpha:1.0];
    [header addSubview:title];
    
    UILabel *subtitle = [UILabel new];
    subtitle.translatesAutoresizingMaskIntoConstraints = NO;
    subtitle.text = @"Review session changes";
    subtitle.font = [UIFont systemFontOfSize:12 weight:UIFontWeightRegular];
    subtitle.textColor = [CoachoryUI mutedInkColor];
    [header addSubview:subtitle];
    
    [NSLayoutConstraint activateConstraints:@[
        [back.leadingAnchor constraintEqualToAnchor:header.leadingAnchor constant:12],
        [back.topAnchor constraintEqualToAnchor:header.topAnchor constant:52],
        [back.widthAnchor constraintEqualToConstant:36],
        [back.heightAnchor constraintEqualToConstant:36],
        [title.leadingAnchor constraintEqualToAnchor:back.trailingAnchor constant:14],
        [title.topAnchor constraintEqualToAnchor:back.topAnchor constant:2],
        [subtitle.leadingAnchor constraintEqualToAnchor:title.leadingAnchor],
        [subtitle.topAnchor constraintEqualToAnchor:title.bottomAnchor constant:1]
    ]];
    return header;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return MAX(self.items.count, 1);
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return self.items.count ? 102 : 82;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    if (self.items.count == 0) {
        UITableViewCell *cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:nil];
        cell.backgroundColor = UIColor.clearColor;
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        cell.textLabel.text = @"No balance changes yet";
        cell.textLabel.textAlignment = NSTextAlignmentCenter;
        cell.textLabel.textColor = [CoachoryUI mutedInkColor];
        cell.textLabel.font = [UIFont systemFontOfSize:13 weight:UIFontWeightRegular];
        return cell;
    }
    BalanceTrailCell *cell = [tableView dequeueReusableCellWithIdentifier:@"balanceCell" forIndexPath:indexPath];
    [cell configureWithTransaction:self.items[indexPath.row]];
    return cell;
}

- (void)goBack {
    [self.navigationController popViewControllerAnimated:YES];
}

@end

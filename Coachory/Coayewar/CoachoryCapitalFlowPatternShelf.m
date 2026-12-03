#import "CoachoryCapitalFlowPatternShelf.h"

static NSString * const CoachoryCapitalFlowTitleKey = @"coachory_capital_flow_title";
static NSString * const CoachoryCapitalFlowPurposeKey = @"coachory_capital_flow_purpose";
static NSString * const CoachoryCapitalFlowLayoutKey = @"coachory_capital_flow_layout";
static NSString * const CoachoryCapitalFlowActionKey = @"coachory_capital_flow_action";
static NSString * const CoachoryCapitalFlowIconKey = @"coachory_capital_flow_icon";

@implementation CoachoryCapitalFlowPatternShelf

+ (NSArray<NSDictionary<NSString *, NSString *> *> *)coachoryCapitalFlowSceneCatalog {
    return @[
        @{
            CoachoryCapitalFlowTitleKey: @"Financial Overview",
            CoachoryCapitalFlowPurposeKey: @"View cash, bank cards, investments, and pending payments in one place.",
            CoachoryCapitalFlowLayoutKey: @"Top balance card, cash flow trend, quick actions, and recent activity.",
            CoachoryCapitalFlowActionKey: @"Transfer, receive money, add a record, view all activity",
            CoachoryCapitalFlowIconKey: @"overview"
        },
        @{
            CoachoryCapitalFlowTitleKey: @"Accounts and Cards",
            CoachoryCapitalFlowPurposeKey: @"Manage bank accounts, payment cards, cash accounts, and account switching.",
            CoachoryCapitalFlowLayoutKey: @"Account card list, account type labels, balances, and available limits.",
            CoachoryCapitalFlowActionKey: @"Add an account, view an account, freeze a card",
            CoachoryCapitalFlowIconKey: @"account_cards"
        },
        @{
            CoachoryCapitalFlowTitleKey: @"Income and Expense Records",
            CoachoryCapitalFlowPurposeKey: @"Review income and expenses by date, category, and account.",
            CoachoryCapitalFlowLayoutKey: @"Month switcher, category filters, grouped list, and record summaries.",
            CoachoryCapitalFlowActionKey: @"Add a record, edit a category, export records",
            CoachoryCapitalFlowIconKey: @"transactions"
        },
        @{
            CoachoryCapitalFlowTitleKey: @"Transfers and Payments",
            CoachoryCapitalFlowPurposeKey: @"Support transfers, payment codes, and payment links.",
            CoachoryCapitalFlowLayoutKey: @"Recipient, amount input, destination account, and confirmation summary.",
            CoachoryCapitalFlowActionKey: @"Choose a recipient, enter an amount, confirm a transfer",
            CoachoryCapitalFlowIconKey: @"transfer"
        },
        @{
            CoachoryCapitalFlowTitleKey: @"Bills and Recurring Payments",
            CoachoryCapitalFlowPurposeKey: @"Manage utilities, subscriptions, credit cards, and other recurring bills.",
            CoachoryCapitalFlowLayoutKey: @"Due date, amount, payment status, and automatic payment switch.",
            CoachoryCapitalFlowActionKey: @"Pay now, set a reminder, view a bill",
            CoachoryCapitalFlowIconKey: @"bills"
        },
        @{
            CoachoryCapitalFlowTitleKey: @"Investment Portfolio",
            CoachoryCapitalFlowPurposeKey: @"Review holdings, return changes, asset allocation, and risk notices.",
            CoachoryCapitalFlowLayoutKey: @"Portfolio value, return curve, holdings list, and allocation ring chart.",
            CoachoryCapitalFlowActionKey: @"View holdings, adjust allocation, view the market",
            CoachoryCapitalFlowIconKey: @"portfolio"
        },
        @{
            CoachoryCapitalFlowTitleKey: @"Market Watchlist",
            CoachoryCapitalFlowPurposeKey: @"Track selected stocks, funds, indexes, or exchange rates.",
            CoachoryCapitalFlowLayoutKey: @"Search field, watchlist, price changes, and compact trend charts.",
            CoachoryCapitalFlowActionKey: @"Add an item, view quotes, set an alert",
            CoachoryCapitalFlowIconKey: @"watchlist"
        },
        @{
            CoachoryCapitalFlowTitleKey: @"Security Center",
            CoachoryCapitalFlowPurposeKey: @"Manage sign-in protection, device authorization, card security, and alerts.",
            CoachoryCapitalFlowLayoutKey: @"Security level, verification methods, device list, and risk notices.",
            CoachoryCapitalFlowActionKey: @"Enable biometrics, manage devices, change verification methods",
            CoachoryCapitalFlowIconKey: @"security"
        }
    ];
}

+ (NSArray<NSDictionary<NSString *, NSString *> *> *)coachoryCapitalFlowActionCatalog {
    return @[
        @{
            CoachoryCapitalFlowTitleKey: @"Add Income or Expense",
            CoachoryCapitalFlowPurposeKey: @"Record income or expenses quickly with fewer manual steps.",
            CoachoryCapitalFlowLayoutKey: @"Amount input, category selection, account selection, note, and date.",
            CoachoryCapitalFlowActionKey: @"Save the record",
            CoachoryCapitalFlowIconKey: @"add_record"
        },
        @{
            CoachoryCapitalFlowTitleKey: @"Account Transfer",
            CoachoryCapitalFlowPurposeKey: @"Move funds between different accounts.",
            CoachoryCapitalFlowLayoutKey: @"Source account, destination account, amount, arrival time, and confirmation screen.",
            CoachoryCapitalFlowActionKey: @"Confirm the transfer",
            CoachoryCapitalFlowIconKey: @"move_money"
        },
        @{
            CoachoryCapitalFlowTitleKey: @"Payment Reminder",
            CoachoryCapitalFlowPurposeKey: @"Remind users before bills are due and reduce missed payments.",
            CoachoryCapitalFlowLayoutKey: @"Bill name, due date, amount, and reminder time.",
            CoachoryCapitalFlowActionKey: @"Enable the reminder",
            CoachoryCapitalFlowIconKey: @"reminder"
        },
        @{
            CoachoryCapitalFlowTitleKey: @"Card Protection",
            CoachoryCapitalFlowPurposeKey: @"Provide freeze, unfreeze, and suspicious action confirmation.",
            CoachoryCapitalFlowLayoutKey: @"Card status, recent actions, risk explanation, and confirmation button.",
            CoachoryCapitalFlowActionKey: @"Freeze the card",
            CoachoryCapitalFlowIconKey: @"card_lock"
        },
        @{
            CoachoryCapitalFlowTitleKey: @"Report Export",
            CoachoryCapitalFlowPurposeKey: @"Turn income and expense records into a shareable report for a selected period.",
            CoachoryCapitalFlowLayoutKey: @"Date range, category range, account range, and file format.",
            CoachoryCapitalFlowActionKey: @"Generate the report",
            CoachoryCapitalFlowIconKey: @"export_report"
        }
    ];
}

+ (NSArray<NSDictionary<NSString *, NSString *> *> *)coachoryCapitalFlowVisualCatalog {
    return @[
        @{
            CoachoryCapitalFlowTitleKey: @"Balance Card",
            CoachoryCapitalFlowPurposeKey: @"Highlight the current available balance and total account value.",
            CoachoryCapitalFlowLayoutKey: @"Large amount text, supporting label, change trend, and action entry.",
            CoachoryCapitalFlowActionKey: @"View account details",
            CoachoryCapitalFlowIconKey: @"balance_card"
        },
        @{
            CoachoryCapitalFlowTitleKey: @"Income and Expense Bars",
            CoachoryCapitalFlowPurposeKey: @"Compare income and expenses across dates or months.",
            CoachoryCapitalFlowLayoutKey: @"Timeline, income bars, expense bars, legend, and totals.",
            CoachoryCapitalFlowActionKey: @"Switch the date range",
            CoachoryCapitalFlowIconKey: @"income_expense_bars"
        },
        @{
            CoachoryCapitalFlowTitleKey: @"Asset Allocation Ring",
            CoachoryCapitalFlowPurposeKey: @"Show the proportion of cash, funds, stocks, and other assets.",
            CoachoryCapitalFlowLayoutKey: @"Center total, ring segments, color legend, and percentages.",
            CoachoryCapitalFlowActionKey: @"View asset categories",
            CoachoryCapitalFlowIconKey: @"allocation_ring"
        },
        @{
            CoachoryCapitalFlowTitleKey: @"Return Trend",
            CoachoryCapitalFlowPurposeKey: @"Show how balances or investment returns change over time.",
            CoachoryCapitalFlowLayoutKey: @"Timeline, line chart, range switcher, and key point tips.",
            CoachoryCapitalFlowActionKey: @"View point details",
            CoachoryCapitalFlowIconKey: @"growth_line"
        },
        @{
            CoachoryCapitalFlowTitleKey: @"Status Label",
            CoachoryCapitalFlowPurposeKey: @"Quickly explain the current state of a bill, transfer, or account.",
            CoachoryCapitalFlowLayoutKey: @"Short label, semantic color, and optional supporting icon.",
            CoachoryCapitalFlowActionKey: @"View the status reason",
            CoachoryCapitalFlowIconKey: @"status_mark"
        }
    ];
}

@end

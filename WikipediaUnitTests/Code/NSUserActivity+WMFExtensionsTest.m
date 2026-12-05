#import <XCTest/XCTest.h>
#import "NSUserActivity+WMFExtensions.h"

@interface NSUserActivity_WMFExtensions_wmf_activityForWikipediaScheme_Test : XCTestCase
@end

@implementation NSUserActivity_WMFExtensions_wmf_activityForWikipediaScheme_Test

- (void)testURLWithoutWikipediaSchemeReturnsNil {
    NSURL *url = [NSURL URLWithString:@"http://www.foo.com"];
    NSUserActivity *activity = [NSUserActivity wmf_activityForWikipediaScheme:url];
    XCTAssertNil(activity);
}

- (void)testInvalidArticleURLReturnsNil {
    NSURL *url = [NSURL URLWithString:@"wikipedia://en.wikipedia.org/Foo"];
    NSUserActivity *activity = [NSUserActivity wmf_activityForWikipediaScheme:url];
    XCTAssertNil(activity);
}

- (void)testArticleURL {
    NSURL *url = [NSURL URLWithString:@"wikipedia://en.wikipedia.org/wiki/Foo"];
    NSUserActivity *activity = [NSUserActivity wmf_activityForWikipediaScheme:url];
    XCTAssertEqual(activity.wmf_type, WMFUserActivityTypeLink);
    XCTAssertEqualObjects(activity.webpageURL.absoluteString, @"https://en.wikipedia.org/wiki/Foo");
}

// Existing links and activities use "explore", so it must keep opening Home.
- (void)testLegacyExploreURLOpensHome {
    NSURL *url = [NSURL URLWithString:@"wikipedia://explore"];
    NSUserActivity *activity = [NSUserActivity wmf_activityForWikipediaScheme:url];
    XCTAssertEqual(activity.wmf_type, WMFUserActivityTypeHome);
}

- (void)testHomeURL {
    NSURL *url = [NSURL URLWithString:@"wikipedia://home"];
    NSUserActivity *activity = [NSUserActivity wmf_activityForWikipediaScheme:url];
    XCTAssertEqual(activity.wmf_type, WMFUserActivityTypeHome);
}

- (void)testSavedURL {
    NSURL *url = [NSURL URLWithString:@"wikipedia://saved"];
    NSUserActivity *activity = [NSUserActivity wmf_activityForWikipediaScheme:url];
    XCTAssertEqual(activity.wmf_type, WMFUserActivityTypeSavedPages);
}

- (void)testSearchURL {
    NSURL *url = [NSURL URLWithString:@"wikipedia://en.wikipedia.org/w/index.php?search=dog"];
    NSUserActivity *activity = [NSUserActivity wmf_activityForWikipediaScheme:url];
    XCTAssertEqual(activity.wmf_type, WMFUserActivityTypeLink);
    XCTAssertEqualObjects(activity.webpageURL.absoluteString,
                          @"https://en.wikipedia.org/w/index.php?search=dog&title=Special:Search&fulltext=1");
}

- (void)testPlacesURLWithoutParameters {
    NSURL *url = [NSURL URLWithString:@"wikipedia://places"];
    NSUserActivity *activity = [NSUserActivity wmf_activityForWikipediaScheme:url];
    XCTAssertEqual(activity.wmf_type, WMFUserActivityTypePlaces);
    XCTAssertNil(activity.webpageURL);
}

- (void)testPlacesURLWithArticleURL {
    NSURL *url = [NSURL URLWithString:@"wikipedia://places?WMFArticleURL=https://en.wikipedia.org/wiki/Westlake_Shopping_Center"];
    NSUserActivity *activity = [NSUserActivity wmf_activityForWikipediaScheme:url];
    XCTAssertEqual(activity.wmf_type, WMFUserActivityTypePlaces);
    XCTAssertEqualObjects(activity.webpageURL.absoluteString, @"https://en.wikipedia.org/wiki/Westlake_Shopping_Center");
}

- (void)testPlacesURLWithLocation {
    NSURL *url = [NSURL URLWithString:@"wikipedia://places?WMFLocation=52.0907374,5.1214201"];
    NSUserActivity *activity = [NSUserActivity wmf_activityForWikipediaScheme:url];
    XCTAssertEqual(activity.wmf_type, WMFUserActivityTypePlaces);
    XCTAssertEqual(activity.wmf_location.latitude, 52.0907374);
    XCTAssertEqual(activity.wmf_location.longitude, 5.1214201);
    XCTAssertNil(activity.webpageURL);
}

- (void)testPlacesURLWithInvalidLocation {
    NSURL *url = [NSURL URLWithString:@"wikipedia://places?WMFLocation=InvalidLocation"];
    NSUserActivity *activity = [NSUserActivity wmf_activityForWikipediaScheme:url];
    XCTAssertEqual(activity.wmf_type, WMFUserActivityTypePlaces);
    XCTAssertFalse(CLLocationCoordinate2DIsValid(activity.wmf_location));
    XCTAssertNil(activity.webpageURL);
}

- (void)testPlacesURLWithEmptyLocation {
    NSURL *url = [NSURL URLWithString:@"wikipedia://places?WMFLocation="];
    NSUserActivity *activity = [NSUserActivity wmf_activityForWikipediaScheme:url];
    XCTAssertEqual(activity.wmf_type, WMFUserActivityTypePlaces);
    XCTAssertFalse(CLLocationCoordinate2DIsValid(activity.wmf_location));
    XCTAssertNil(activity.webpageURL);
}

- (void)testPlacesURLWithIncompleteLocation {
    NSURL *url = [NSURL URLWithString:@"wikipedia://places?WMFLocation=52.0907374"];
    NSUserActivity *activity = [NSUserActivity wmf_activityForWikipediaScheme:url];
    XCTAssertEqual(activity.wmf_type, WMFUserActivityTypePlaces);
    XCTAssertFalse(CLLocationCoordinate2DIsValid(activity.wmf_location));
    XCTAssertNil(activity.webpageURL);
}

- (void)testPlacesURLWithOutOfRangeLatitudeLocation {
    NSURL *url = [NSURL URLWithString:@"wikipedia://places?WMFLocation=91,5.1214201"];
    NSUserActivity *activity = [NSUserActivity wmf_activityForWikipediaScheme:url];
    XCTAssertEqual(activity.wmf_type, WMFUserActivityTypePlaces);
    XCTAssertFalse(CLLocationCoordinate2DIsValid(activity.wmf_location));
    XCTAssertNil(activity.webpageURL);
}

- (void)testPlacesURLWithOutOfRangeLongitudeLocation {
    NSURL *url = [NSURL URLWithString:@"wikipedia://places?WMFLocation=52.0907374,181"];
    NSUserActivity *activity = [NSUserActivity wmf_activityForWikipediaScheme:url];
    XCTAssertEqual(activity.wmf_type, WMFUserActivityTypePlaces);
    XCTAssertFalse(CLLocationCoordinate2DIsValid(activity.wmf_location));
    XCTAssertNil(activity.webpageURL);
}

@end

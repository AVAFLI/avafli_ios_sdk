import XCTest
@testable import AvafliSDK

/// 3.4.5: the drawer-on-screen report. The request is a plain authed
/// callable with an empty body; the local once-per-day mark decides whether
/// to send it at all.
final class DrawerViewReportingTests: XCTestCase {

    func testRequestIsTheRecordDrawerViewCallableWithAnEmptyEnvelope() throws {
        let request = RecordDrawerViewRequest()
        XCTAssertEqual(request.path, "recordDrawerView")
        XCTAssertEqual(request.method, "POST")
        let body = try XCTUnwrap(request.body)
        let json = try XCTUnwrap(JSONSerialization.jsonObject(with: body) as? [String: Any])
        XCTAssertEqual((json["data"] as? [String: Any])?.isEmpty, true)
    }

    func testResponseFieldsAreOptionalSoAnOlderOrNewerServerCannotBreakIt() throws {
        let full = try JSONDecoder().decode(RecordDrawerViewResponse.self, from: Data(#"{"recorded":true,"day":"2026-12-10"}"#.utf8))
        XCTAssertEqual(full.recorded, true)
        XCTAssertEqual(full.day, "2026-12-10")
        let empty = try JSONDecoder().decode(RecordDrawerViewResponse.self, from: Data("{}".utf8))
        XCTAssertNil(empty.recorded)
    }

    func testReportIsDueOncePerLocalDay() {
        XCTAssertTrue(Avafli.drawerViewReportDue(lastReportedDay: nil, today: "2026-12-10"))
        XCTAssertTrue(Avafli.drawerViewReportDue(lastReportedDay: "2026-12-09", today: "2026-12-10"))
        XCTAssertFalse(Avafli.drawerViewReportDue(lastReportedDay: "2026-12-10", today: "2026-12-10"))
    }

    /// Not configured → nothing happens and nothing is stored. (The network
    /// path itself needs a registered session and is covered by the backend.)
    func testUnconfiguredSdkNeverMarksTheDay() {
        let key = "winr_last_drawer_seen_"
        UserDefaults.standard.removeObject(forKey: key)
        Avafli.reportDrawerShown()
        XCTAssertNil(UserDefaults.standard.string(forKey: key))
    }
}

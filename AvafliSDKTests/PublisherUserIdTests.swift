//
//  PublisherUserIdTests.swift
//  AvafliSDKTests
//
//  3.3.5: the publisher's own player id (`AvafliUser.id`) rides on
//  `registerDevice` and `submitEmail` as `publisherUserId`, so a known player on
//  a new device resolves to their existing account server-side. The SDK's own
//  minted guest ids are never sent as one, and a payload without an id is
//  byte-for-byte what earlier releases sent.
//

import XCTest
@testable import AvafliSDK

final class PublisherUserIdTests: XCTestCase {

    private func dataDict(_ body: Data?) throws -> [String: Any] {
        let json = try JSONSerialization.jsonObject(with: try XCTUnwrap(body)) as? [String: Any]
        return try XCTUnwrap(json?["data"] as? [String: Any])
    }

    // MARK: - AvafliUser.publisherUserId

    func testSignedInUserExposesItsIdAsPublisherUserId() {
        XCTAssertEqual(AvafliUser(id: "user_123").publisherUserId, "user_123")
    }

    func testPublisherUserIdIsTrimmed() {
        XCTAssertEqual(AvafliUser(id: "  user_123\n").publisherUserId, "user_123")
    }

    func testGuestHasNoPublisherUserId() {
        XCTAssertNil(AvafliUser.guest.publisherUserId)
        XCTAssertNil(AvafliUser(id: "   ").publisherUserId)
    }

    func testSDKMintedGuestIdsAreNeverPublisherUserIds() {
        XCTAssertNil(AvafliUser(id: "avafli_guest_ABC123").publisherUserId)
        XCTAssertNil(AvafliUser(id: "winr_guest_ABC123").publisherUserId)
    }

    // MARK: - registerDevice payload

    func testRegisterDeviceSendsPublisherUserId() throws {
        let request = RegisterDeviceRequest(
            apiKey: "pk_test_123",
            deviceFingerprint: "AAAA-BBBB",
            bundleId: "com.test.app",
            timezone: "America/New_York",
            platformOS: "iOS",
            sdkVersion: "3.3.5",
            publisherUserId: "user_123"
        )
        let data = try dataDict(request.body)
        XCTAssertEqual(data["publisherUserId"] as? String, "user_123")
        // The rest of the payload is untouched.
        XCTAssertEqual(data["apiKey"] as? String, "pk_test_123")
        XCTAssertEqual(data["deviceFingerprint"] as? String, "AAAA-BBBB")
        XCTAssertEqual(data["bundleId"] as? String, "com.test.app")
        XCTAssertEqual(data["timezone"] as? String, "America/New_York")
        XCTAssertEqual(data["platformOS"] as? String, "iOS")
        XCTAssertEqual(data["sdkVersion"] as? String, "3.3.5")
        XCTAssertEqual(data.count, 7)
    }

    func testRegisterDeviceOmitsPublisherUserIdWhenNil() throws {
        let request = RegisterDeviceRequest(
            apiKey: "pk_test_123",
            deviceFingerprint: "AAAA-BBBB",
            bundleId: "com.test.app",
            timezone: "America/New_York",
            platformOS: "iOS",
            sdkVersion: "3.3.5"
        )
        let data = try dataDict(request.body)
        XCTAssertNil(data["publisherUserId"])
        XCTAssertEqual(Set(data.keys), ["apiKey", "deviceFingerprint", "bundleId", "timezone", "platformOS", "sdkVersion"])
    }

    func testRegisterDeviceForGuestOmitsPublisherUserId() throws {
        let request = RegisterDeviceRequest(
            apiKey: "k", deviceFingerprint: "f", bundleId: "b",
            timezone: "t", platformOS: "p", sdkVersion: "v",
            publisherUserId: AvafliUser.guest.publisherUserId
        )
        XCTAssertNil(try dataDict(request.body)["publisherUserId"])
    }

    // MARK: - submitEmail payload

    func testSubmitEmailSendsPublisherUserId() throws {
        let request = SubmitEmailRequest(
            email: "jane@example.com", ageConfirmed: true, marketingConsent: false,
            publisherUserId: "user_123"
        )
        let data = try dataDict(request.body)
        XCTAssertEqual(data["publisherUserId"] as? String, "user_123")
        XCTAssertEqual(data["email"] as? String, "jane@example.com")
        XCTAssertEqual(data["ageConfirmed"] as? Bool, true)
        XCTAssertEqual(data["marketingConsent"] as? Bool, false)
        XCTAssertEqual(data.count, 4)
    }

    func testSubmitEmailOmitsPublisherUserIdWhenNil() throws {
        let request = SubmitEmailRequest(email: "jane@example.com", ageConfirmed: true, marketingConsent: true)
        let data = try dataDict(request.body)
        XCTAssertNil(data["publisherUserId"])
        XCTAssertEqual(Set(data.keys), ["email", "ageConfirmed", "marketingConsent"])
    }
}

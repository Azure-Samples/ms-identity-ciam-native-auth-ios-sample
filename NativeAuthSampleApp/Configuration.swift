//
// Copyright (c) Microsoft Corporation.
// All rights reserved.
//
// This code is licensed under the MIT License.
//
// Permission is hereby granted, free of charge, to any person obtaining a copy
// of this software and associated documentation files(the "Software"), to deal
// in the Software without restriction, including without limitation the rights
// to use, copy, modify, merge, publish, distribute, sublicense, and / or sell
// copies of the Software, and to permit persons to whom the Software is
// furnished to do so, subject to the following conditions :
//
// The above copyright notice and this permission notice shall be included in
// all copies or substantial portions of the Software.
//
// THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
// IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
// FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT.IN NO EVENT SHALL THE
// AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
// LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
// OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN
// THE SOFTWARE.

import MSAL

class Configuration: NSObject {
    enum TestSetup: String {
        case setup1 = "replace_setup_1_client_id_here" // Email + OTP, no attributes
        case setup2 = "replace_setup_2_client_id_here" // Email + password, no attributes
        case setup3 = "replace_setup_3_client_id_here" // Email + OTP, attributes
        case setup4 = "replace_setup_4_client_id_here" // Email + password, attributes
    }

    enum MFARequirement {
        case none
        case scope
        case claim
    }

    static let testSetup: TestSetup = .setup2
    static let mfaRequirement: MFARequirement = .none

    static let clientId = testSetup.rawValue
    static let tenantId = "replace_tenant_id_here"
    static let tenantSubdomain = "replace_tenant_subdomain_here"

    // Set to false to use the original tenant-ID authority.
    static let useCustomAuthority = false
    static let customAuthorityURL = URL(
        string: "https://\(tenantSubdomain).ciamlogin.com/\(tenantId)"
    )!

    static let enableSignInAuthenticationContext = mfaRequirement == .claim
    static let enableSignUpAuthenticationContext = mfaRequirement == .claim
    static let enableResetPasswordAuthenticationContext = mfaRequirement == .claim

    static let enableSignInCustomScope = mfaRequirement == .scope
    static let enableSignUpCustomScope = mfaRequirement == .scope
    static let enableResetPasswordCustomScope = mfaRequirement == .scope

    static let customScope = "replace_scope_here"

    static let authenticationContextClaim = #"{"access_token":{"acrs":{"essential":true,"value":"replace_claim_here"}}}"#

    static func authenticationContextClaimsRequest(enabled: Bool) throws -> MSALClaimsRequest? {
        guard enabled else { return nil }

        var error: NSError?
        let claimsRequest = MSALClaimsRequest(jsonString: authenticationContextClaim, error: &error)
        if let error = error {
            throw error
        }
        return claimsRequest
    }

    // Set to nil to disable test data-center routing.
    static let dataCenter: String? = nil

    static var sliceConfig: MSALSliceConfig? {
        guard let dataCenter = dataCenter else { return nil }
        return MSALSliceConfig(slice: nil, dc: dataCenter)
    }

    static var authorityURL: URL {
        if useCustomAuthority {
            return customAuthorityURL
        }
        return URL(string: "https://\(tenantSubdomain).ciamlogin.com/\(tenantId)")!
    }
}

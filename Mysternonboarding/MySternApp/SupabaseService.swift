// SupabaseService.swift
// Replace YOUR_SUPABASE_URL and YOUR_ANON_KEY with your actual project credentials

import Foundation

// MARK: - Models

struct MySternUser: Codable {
    let id: String
    var email: String
    var fullName: String?
    var createdAt: String?
}

struct UserProfile: Codable {
    var userId: String
    var fullName: String
    var relationship: String
    var gender: String
    var birthDate: String      // "YYYY-MM-DD"
    var birthTime: String?     // "HH:mm" optional
    var birthPlace: String
    var timezone: String
    var palmImageUrl: String?
    var credits: Int

    enum CodingKeys: String, CodingKey {
        case userId       = "user_id"
        case fullName     = "full_name"
        case relationship
        case gender
        case birthDate    = "birth_date"
        case birthTime    = "birth_time"
        case birthPlace   = "birth_place"
        case timezone
        case palmImageUrl = "palm_image_url"
        case credits
    }
}

struct AuthResponse: Codable {
    let accessToken: String
    let tokenType: String
    let user: SupabaseUserRaw

    enum CodingKeys: String, CodingKey {
        case accessToken = "access_token"
        case tokenType   = "token_type"
        case user
    }
}

struct SupabaseUserRaw: Codable {
    let id: String
    let email: String?
}

// MARK: - Service

final class SupabaseService {

    static let shared = SupabaseService()
    private init() {}

    // ⚠️ Replace these with your actual Supabase project values
    private let supabaseURL  = "https://mysternai.com"
    private let anonKey      = "YOUR_ANON_KEY"

    private var accessToken: String? {
        get { UserDefaults.standard.string(forKey: "sb_access_token") }
        set { UserDefaults.standard.set(newValue, forKey: "sb_access_token") }
    }

    var isLoggedIn: Bool { accessToken != nil }

    private var currentUserId: String? {
        UserDefaults.standard.string(forKey: "sb_user_id")
    }

    // MARK: - Auth Headers
    private var authHeaders: [String: String] {
        var h = baseHeaders
        if let token = accessToken { h["Authorization"] = "Bearer \(token)" }
        return h
    }

    private var baseHeaders: [String: String] {
        ["Content-Type": "application/json", "apikey": anonKey]
    }

    // MARK: - Sign Up
    func signUp(email: String, password: String, fullName: String) async throws -> MySternUser {
        let url = URL(string: "\(supabaseURL)/auth/v1/signup")!
        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        req.allHTTPHeaderFields = baseHeaders
        let body: [String: Any] = [
            "email": email,
            "password": password,
            "data": ["full_name": fullName]
        ]
        req.httpBody = try JSONSerialization.data(withJSONObject: body)
        let (data, response) = try await URLSession.shared.data(for: req)
        try checkStatus(response, data: data)
        let auth = try JSONDecoder().decode(AuthResponse.self, from: data)
        accessToken = auth.accessToken
        UserDefaults.standard.set(auth.user.id, forKey: "sb_user_id")
        return MySternUser(id: auth.user.id, email: auth.user.email ?? email, fullName: fullName)
    }

    // MARK: - Sign In
    func signIn(email: String, password: String) async throws -> MySternUser {
        let url = URL(string: "\(supabaseURL)/auth/v1/token?grant_type=password")!
        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        req.allHTTPHeaderFields = baseHeaders
        let body: [String: Any] = ["email": email, "password": password]
        req.httpBody = try JSONSerialization.data(withJSONObject: body)
        let (data, response) = try await URLSession.shared.data(for: req)
        try checkStatus(response, data: data)
        let auth = try JSONDecoder().decode(AuthResponse.self, from: data)
        accessToken = auth.accessToken
        UserDefaults.standard.set(auth.user.id, forKey: "sb_user_id")
        return MySternUser(id: auth.user.id, email: auth.user.email ?? email)
    }

    // MARK: - Forgot Password
    func resetPassword(email: String) async throws {
        let url = URL(string: "\(supabaseURL)/auth/v1/recover")!
        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        req.allHTTPHeaderFields = baseHeaders
        req.httpBody = try JSONSerialization.data(withJSONObject: ["email": email])
        let (data, response) = try await URLSession.shared.data(for: req)
        try checkStatus(response, data: data)
    }

    // MARK: - Sign Out
    func signOut() async throws {
        let url = URL(string: "\(supabaseURL)/auth/v1/logout")!
        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        req.allHTTPHeaderFields = authHeaders
        _ = try? await URLSession.shared.data(for: req)
        accessToken = nil
        UserDefaults.standard.removeObject(forKey: "sb_user_id")
    }

    // MARK: - Create / Upsert Profile
    func upsertProfile(_ profile: UserProfile) async throws {
        let url = URL(string: "\(supabaseURL)/rest/v1/profiles")!
        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        var headers = authHeaders
        headers["Prefer"] = "resolution=merge-duplicates"
        req.allHTTPHeaderFields = headers
        req.httpBody = try JSONEncoder().encode(profile)
        let (data, response) = try await URLSession.shared.data(for: req)
        try checkStatus(response, data: data)
    }

    // MARK: - Fetch Profile
    func fetchProfile() async throws -> UserProfile? {
        guard let uid = currentUserId else { return nil }
        let url = URL(string: "\(supabaseURL)/rest/v1/profiles?user_id=eq.\(uid)&limit=1")!
        var req = URLRequest(url: url)
        req.allHTTPHeaderFields = authHeaders
        let (data, _) = try await URLSession.shared.data(for: req)
        let profiles = try JSONDecoder().decode([UserProfile].self, from: data)
        return profiles.first
    }

    // MARK: - Upload Palm Image
    func uploadPalmImage(_ imageData: Data) async throws -> String {
        guard let uid = currentUserId else { throw AppError.notAuthenticated }
        let fileName = "\(uid)/palm_\(Int(Date().timeIntervalSince1970)).jpg"
        let url = URL(string: "\(supabaseURL)/storage/v1/object/palms/\(fileName)")!
        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        var headers = authHeaders
        headers["Content-Type"] = "image/jpeg"
        req.allHTTPHeaderFields = headers
        req.httpBody = imageData
        let (data, response) = try await URLSession.shared.data(for: req)
        try checkStatus(response, data: data)
        return "\(supabaseURL)/storage/v1/object/public/palms/\(fileName)"
    }

    // MARK: - Error Handling
    private func checkStatus(_ response: URLResponse, data: Data) throws {
        guard let http = response as? HTTPURLResponse else { return }
        guard (200...299).contains(http.statusCode) else {
            // Try to decode Supabase error message
            if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
               let msg = json["error_description"] as? String ?? json["msg"] as? String ?? json["message"] as? String {
                throw AppError.server(msg)
            }
            throw AppError.server("Request failed with status \(http.statusCode)")
        }
    }
}

// MARK: - App Errors
enum AppError: LocalizedError {
    case server(String)
    case notAuthenticated
    case unknown

    var errorDescription: String? {
        switch self {
        case .server(let msg): return msg
        case .notAuthenticated: return "You must be logged in."
        case .unknown: return "An unexpected error occurred."
        }
    }
}

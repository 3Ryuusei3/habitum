//
//  SupabaseConfig.swift
//  Habitum
//
//  Configuration for Supabase client
//

import Foundation
import Supabase

enum SupabaseConfig {
    // MARK: - Supabase Credentials
    static let projectURL = URL(string: "https://ngqfinodsqsdpxidvsxp.supabase.co")!
    static let apiKey = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im5ncWZpbm9kc3FzZHB4aWR2c3hwIiwicm9sZSI6ImFub24iLCJpYXQiOjE3Njc5Nzk1OTMsImV4cCI6MjA4MzU1NTU5M30.QFzxrhElODbzhUa3NOq1QI8wmdK6E-4MWMhBcmIlyGM"

    // MARK: - Shared Client
    static let client = SupabaseClient(
        supabaseURL: projectURL,
        supabaseKey: apiKey
    )
}

// MARK: - Table Names
enum SupabaseTable {
    static let profiles = "profiles"
    static let habits = "habits"
    static let habitCompletions = "habit_completions"
}

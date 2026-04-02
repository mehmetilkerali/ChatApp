//
//  ChatAppApp.swift
//  ChatApp
//
//  Created by arneca on 2.04.2026.
//

import SwiftUI
import SwiftData
import Firebase
import FirebaseAppCheck

@main
struct ChatAppApp: App {
    init() {
        let providerFactory: AppCheckProviderFactory
        
#if DEBUG
        // Simülatör ve geliştirme için Debug Provider
        providerFactory = AppCheckDebugProviderFactory()
        print("🔧 Firebase App Check: Debug Provider aktif (simülatör için)")
#else
        // Gerçek cihaz ve Release build için DeviceCheck / App Attest
        if #available(iOS 14.0, *) {
            providerFactory = AppAttestProviderFactory()
        } else {
            providerFactory = DeviceCheckProviderFactory()
        }
#endif
        
        AppCheck.setAppCheckProviderFactory(providerFactory)
        FirebaseApp.configure()
        
    }
    
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            Item.self,
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        
        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()
    
    var body: some Scene {
        WindowGroup {
            LoginScreen()
        }
        .modelContainer(sharedModelContainer)
    }
}

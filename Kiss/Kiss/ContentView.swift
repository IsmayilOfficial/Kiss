//
//  ContentView.swift
//  Kiss
//
//  Created by Ismayil Tahmazov on 27.06.2020.
//  Modernized in Phase 2 — December 2026.
//

import SwiftUI
import SDWebImageSwiftUI
import FirebaseAuth

private enum KissStyle {
    static let ink = Color(red: 0.12, green: 0.10, blue: 0.15)
    static let muted = Color(red: 0.55, green: 0.52, blue: 0.59)
    static let pink = Color(red: 0.96, green: 0.20, blue: 0.48)
    static let violet = Color(red: 0.48, green: 0.27, blue: 0.83)
    static let canvas = Color(red: 0.97, green: 0.96, blue: 0.98)
}

private struct KissProfile: Identifiable {
    let id: Int
    let name: String
    let age: Int
    let city: String
    let distanceKm: Int
    let bio: String
    let interests: [String]
    let imageURL: String
}


private struct KissPersonalProfile: Codable {
    var name: String = ""
    var age: Int = 18
    var city: String = ""
    var bio: String = ""
    var interests: String = ""
    var photoURL: String = ""

    static func load() -> KissPersonalProfile {
        guard let data = UserDefaults.standard.data(forKey: "kiss.personalProfile"),
              let profile = try? JSONDecoder().decode(KissPersonalProfile.self, from: data) else {
            return KissPersonalProfile()
        }
        return profile
    }

    func save() {
        guard let data = try? JSONEncoder().encode(self) else { return }
        UserDefaults.standard.set(data, forKey: "kiss.personalProfile")
    }

    var isComplete: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !city.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !bio.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
}

private enum KissDiscoveryDecision: String, Codable {
    case passed
    case liked
    case superLiked
}

private struct KissDiscoveryAction: Codable {
    let profileID: Int
    let decision: KissDiscoveryDecision
}

private struct KissProfileCard: View {
    let profile: KissProfile
    @Binding var dragOffset: CGSize
    let onSwipeLeft: () -> Void
    let onSwipeRight: () -> Void

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .bottomLeading) {
                WebImage(url: URL(string: profile.imageURL))
                    .resizable()
                    .placeholder(
                        LinearGradient(
                            gradient: Gradient(colors: [
                                Color(red: 0.88, green: 0.78, blue: 0.88),
                                Color(red: 0.53, green: 0.40, blue: 0.65)
                            ]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .indicator(.activity)
                    .scaledToFill()
                    .frame(width: geometry.size.width, height: geometry.size.height)
                    .clipped()

                LinearGradient(
                    gradient: Gradient(stops: [
                        .init(color: .clear, location: 0.28),
                        .init(color: Color.black.opacity(0.18), location: 0.52),
                        .init(color: Color.black.opacity(0.82), location: 1.0)
                    ]),
                    startPoint: .top,
                    endPoint: .bottom
                )

                VStack(alignment: .leading, spacing: 10) {
                    HStack(spacing: 6) {
                        Image(systemName: "mappin.and.ellipse")
                        Text(profile.city + " · " + "\(profile.distanceKm) km away")
                    }
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.white.opacity(0.88))

                    HStack(alignment: .firstTextBaseline, spacing: 7) {
                        Text(profile.name)
                            .font(.system(size: 34, weight: .bold, design: .rounded))
                        Text("\(profile.age)")
                            .font(.system(size: 27, weight: .medium, design: .rounded))
                        Spacer()
                        Image(systemName: "checkmark.seal.fill")
                            .font(.system(size: 20))
                            .foregroundColor(Color(red: 0.42, green: 0.75, blue: 1))
                    }
                    .foregroundColor(.white)

                    Text(profile.bio)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(.white.opacity(0.9))
                        .lineLimit(2)

                    HStack(spacing: 7) {
                        ForEach(profile.interests, id: \.self) { interest in
                            Text(interest)
                                .font(.system(size: 10, weight: .semibold))
                                .foregroundColor(.white)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 7)
                                .background(Color.white.opacity(0.20))
                                .clipShape(Capsule())
                        }
                    }
                    .padding(.top, 2)
                }
                .padding(19)

                VStack {
                    HStack {
                        Spacer()
                        Text("NEW HERE")
                            .font(.system(size: 9, weight: .heavy, design: .rounded))
                            .tracking(1.2)
                            .foregroundColor(.white)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(KissStyle.pink)
                            .clipShape(Capsule())
                    }
                    Spacer()
                }
                .padding(15)

                if abs(dragOffset.width) > 25 {
                    VStack {
                        HStack {
                            Text(dragOffset.width > 0 ? "LIKE" : "NOPE")
                                .font(.system(size: 22, weight: .black, design: .rounded))
                                .tracking(2)
                                .foregroundColor(.white)
                                .padding(.horizontal, 15)
                                .padding(.vertical, 8)
                                .overlay(RoundedRectangle(cornerRadius: 9).stroke(Color.white, lineWidth: 3))
                                .rotationEffect(.degrees(dragOffset.width > 0 ? -12 : 12))
                            Spacer()
                        }
                        Spacer()
                    }
                    .padding(22)
                }
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
            .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 28, style: .continuous).stroke(Color.white.opacity(0.75), lineWidth: 1))
            .shadow(color: KissStyle.violet.opacity(0.16), radius: 22, y: 12)
            .offset(x: dragOffset.width, y: dragOffset.height * 0.18)
            .rotationEffect(.degrees(Double(dragOffset.width / 22)))
            .gesture(
                DragGesture()
                    .onChanged { value in dragOffset = value.translation }
                    .onEnded { value in
                        if value.translation.width > 90 {
                            onSwipeRight()
                        } else if value.translation.width < -90 {
                            onSwipeLeft()
                        } else {
                            withAnimation(.spring()) { dragOffset = .zero }
                        }
                    }
            )
        }
    }
}

struct ContentView: View {
    @State private var decisions: [Int: KissDiscoveryDecision] = ContentView.loadDecisions()
    @State private var actionHistory: [KissDiscoveryAction] = ContentView.loadActionHistory()
    @State private var dragOffset: CGSize = .zero
    @State private var showDecisionFeedback = false
    @State private var isProcessingDecision = false
    @State private var showFilters = false
    @State private var minimumAge = ContentView.loadPreference("kiss.discovery.minimumAge", defaultValue: 18)
    @State private var maximumAge = ContentView.loadPreference("kiss.discovery.maximumAge", defaultValue: 40)
    @State private var maximumDistance = ContentView.loadPreference("kiss.discovery.maximumDistance", defaultValue: 50)
    @State private var showLikes = false
    @State private var showMessages = false
    @State private var showProfile = false
    @State private var personalProfile = KissPersonalProfile.load()
    @State private var selectedTab = "Discover"

    private let profiles: [KissProfile] = [
        KissProfile(
            id: 1, name: "Sofia", age: 24, city: "Baku",
            distanceKm: 2,
            bio: "Coffee enthusiast, weekend explorer and always looking for a new favourite place.",
            interests: ["Coffee", "Travel", "Photography"],
            imageURL: "https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=1000"
        ),
        KissProfile(
            id: 2, name: "Maya", age: 26, city: "Baku",
            distanceKm: 4,
            bio: "A little bit of art, a lot of music, and spontaneous trips whenever possible.",
            interests: ["Art", "Music", "Hiking"],
            imageURL: "https://images.unsplash.com/photo-1524504388940-b1c1722653e1?w=1000"
        ),
        KissProfile(
            id: 3, name: "Leyla", age: 23, city: "Sumqayit",
            distanceKm: 18,
            bio: "Bookshop browser and sunset chaser. Tell me about a place I should visit.",
            interests: ["Books", "Nature", "Food"],
            imageURL: "https://images.unsplash.com/photo-1529139574466-a303027c1d8b?w=1000"
        )
    ]

    private static let decisionsStorageKey = "kiss.discovery.decisions"
    private static let historyStorageKey = "kiss.discovery.history"

    private static func loadPreference(_ key: String, defaultValue: Int) -> Int {
        let storedValue = UserDefaults.standard.integer(forKey: key)
        return storedValue == 0 ? defaultValue : storedValue
    }

    private static func loadDecisions() -> [Int: KissDiscoveryDecision] {
        guard let data = UserDefaults.standard.data(forKey: decisionsStorageKey),
              let saved = try? JSONDecoder().decode([Int: KissDiscoveryDecision].self, from: data) else {
            return [:]
        }
        return saved
    }

    private static func loadActionHistory() -> [KissDiscoveryAction] {
        guard let data = UserDefaults.standard.data(forKey: historyStorageKey),
              let saved = try? JSONDecoder().decode([KissDiscoveryAction].self, from: data) else {
            return []
        }
        return saved
    }

    private func persistDiscoveryState() {
        if let data = try? JSONEncoder().encode(decisions) {
            UserDefaults.standard.set(data, forKey: ContentView.decisionsStorageKey)
        }
        if let data = try? JSONEncoder().encode(actionHistory) {
            UserDefaults.standard.set(data, forKey: ContentView.historyStorageKey)
        }
    }

    private var filteredUndecidedProfiles: [KissProfile] {
        profiles.filter { profile in
            decisions[profile.id] == nil &&
            profile.age >= minimumAge && profile.age <= maximumAge &&
            profile.distanceKm <= maximumDistance
        }
    }

    private var currentProfile: KissProfile? {
        filteredUndecidedProfiles.first
    }

    private var hasUnreviewedProfiles: Bool {
        profiles.contains { decisions[$0.id] == nil }
    }

    private var minimumAgeBinding: Binding<Double> {
        Binding(get: { Double(minimumAge) }, set: { value in
            minimumAge = min(Int(value), maximumAge)
            persistPreferences()
        })
    }

    private var maximumAgeBinding: Binding<Double> {
        Binding(get: { Double(maximumAge) }, set: { value in
            maximumAge = max(Int(value), minimumAge)
            persistPreferences()
        })
    }

    private var maximumDistanceBinding: Binding<Double> {
        Binding(get: { Double(maximumDistance) }, set: { value in
            maximumDistance = Int(value)
            persistPreferences()
        })
    }

    private func persistPreferences() {
        UserDefaults.standard.set(minimumAge, forKey: "kiss.discovery.minimumAge")
        UserDefaults.standard.set(maximumAge, forKey: "kiss.discovery.maximumAge")
        UserDefaults.standard.set(maximumDistance, forKey: "kiss.discovery.maximumDistance")
    }

    private func resetPreferences() {
        minimumAge = 18
        maximumAge = 40
        maximumDistance = 50
        persistPreferences()
    }

    private var lastDecision: KissDiscoveryDecision? {
        actionHistory.last?.decision
    }

    private var hasCurrentProfile: Bool {
        currentProfile.map { _ in true } ?? false
    }

    @State private var hasCompletedOnboarding = UserDefaults.standard.bool(forKey: "kiss.onboarding.completed")

    var body: some View {
        Group {
            if hasCompletedOnboarding {
                mainAppView
                    .transition(.opacity)
            } else {
                KissOnboardingView {
                    UserDefaults.standard.set(true, forKey: "kiss.onboarding.completed")
                    withAnimation(.easeInOut(duration: 0.3)) {
                        hasCompletedOnboarding = true
                    }
                }
                .transition(.opacity)
            }
        }
    }

    private var mainAppView: some View {
        ZStack {
            KissStyle.canvas.edgesIgnoringSafeArea(.all)

            VStack(spacing: 0) {
                header

                HStack {
                    VStack(alignment: .leading, spacing: 3) {
                        Text("DISCOVER")
                            .font(.system(size: 11, weight: .bold, design: .rounded))
                            .tracking(2.2)
                            .foregroundColor(KissStyle.pink)
                        Text("Find your spark.")
                            .font(.system(size: 27, weight: .bold, design: .rounded))
                            .foregroundColor(KissStyle.ink)
                    }
                    Spacer()
                    Button(action: { showFilters = true }) {
                        Image(systemName: "slider.horizontal.3")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundColor(KissStyle.ink)
                            .frame(width: 44, height: 44)
                            .background(Color.white)
                            .clipShape(Circle())
                            .shadow(color: KissStyle.ink.opacity(0.07), radius: 12, y: 5)
                    }
                    .accessibilityLabel("Discovery preferences")
                }
                .padding(.horizontal, 22)
                .padding(.top, 12)
                .padding(.bottom, 16)

                discoveryCardArea
                    .padding(.horizontal, 18)
                    .padding(.bottom, 17)

                actionBar
                    .padding(.horizontal, 24)
                    .padding(.bottom, 12)
                    .opacity(hasCurrentProfile ? 1 : 0.45)
                    .disabled(!hasCurrentProfile || isProcessingDecision)

                bottomNavigation
            }
            .padding(.top, 4)

            if showDecisionFeedback {
                matchOverlay
                    .transition(.opacity)
                    .zIndex(2)
            }
        }
        .sheet(isPresented: $showFilters) {
            KissDiscoveryPreferencesView(
                minimumAge: minimumAgeBinding,
                maximumAge: maximumAgeBinding,
                maximumDistance: maximumDistanceBinding,
                onReset: resetPreferences
            )
        }
        .sheet(isPresented: $showLikes) {
            KissInfoSheet(symbol: "heart.fill", title: "Your likes", subtitle: "Your liked profiles will live here. Real likes and matching arrive in a later phase.")
        }
        .sheet(isPresented: $showMessages) {
            KissInfoSheet(symbol: "bubble.left.and.bubble.right.fill", title: "Messages", subtitle: "Your conversations will appear here once matching and chat are connected.")
        }
        .sheet(isPresented: $showProfile) {
            KissProfileEditorView(profile: personalProfile) { updatedProfile in
                personalProfile = updatedProfile
                personalProfile.save()
            }
        }
    }

    private var header: some View {
        HStack(spacing: 9) {
            ZStack {
                RoundedRectangle(cornerRadius: 13)
                    .fill(LinearGradient(gradient: Gradient(colors: [KissStyle.pink, KissStyle.violet]), startPoint: .topLeading, endPoint: .bottomTrailing))
                    .frame(width: 38, height: 38)
                Image(systemName: "heart.fill")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.white)
            }
            Text("Kiss")
                .font(.system(size: 25, weight: .heavy, design: .rounded))
                .foregroundColor(KissStyle.ink)
            Spacer()
            HStack(spacing: 6) {
                Circle().fill(Color.green).frame(width: 7, height: 7)
                Text("GOOD VIBES ONLY")
                    .font(.system(size: 9, weight: .bold, design: .rounded))
                    .tracking(1.1)
                    .foregroundColor(KissStyle.muted)
            }
        }
        .padding(.horizontal, 22)
        .padding(.bottom, 12)
    }

    @ViewBuilder
    private var discoveryCardArea: some View {
        if let profile = currentProfile {
            KissProfileCard(
                profile: profile,
                dragOffset: $dragOffset,
                onSwipeLeft: { choosePass() },
                onSwipeRight: { chooseLike() }
            )
            .frame(maxWidth: .infinity)
            .frame(height: 440)
            .accessibilityElement(children: .contain)
        } else {
            emptyDiscoveryState
                .frame(maxWidth: .infinity)
                .frame(height: 440)
        }
    }

    private var emptyDiscoveryState: some View {
        VStack(spacing: 16) {
            Image(systemName: hasUnreviewedProfiles ? "slider.horizontal.3" : "sparkles")
                .font(.system(size: 54, weight: .light))
                .foregroundColor(KissStyle.pink)
            Text(hasUnreviewedProfiles ? "No profiles match" : "You’re all caught up")
                .font(.system(size: 25, weight: .bold, design: .rounded))
                .foregroundColor(KissStyle.ink)
            Text(hasUnreviewedProfiles
                 ? "Try widening your age range or increasing your distance to see more people."
                 : "You’ve explored every demo profile. Reset the demo deck to discover them again.")
                .font(.system(size: 14))
                .multilineTextAlignment(.center)
                .foregroundColor(KissStyle.muted)
                .padding(.horizontal, 28)
            if hasUnreviewedProfiles {
                Button(action: resetPreferences) {
                    Text("Reset preferences")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 24)
                        .padding(.vertical, 13)
                        .background(LinearGradient(gradient: Gradient(colors: [KissStyle.pink, KissStyle.violet]), startPoint: .leading, endPoint: .trailing))
                        .clipShape(Capsule())
                }
                .buttonStyle(PlainButtonStyle())
            } else {
                Button(action: resetDemoDeck) {
                    Text("Reset demo deck")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 24)
                        .padding(.vertical, 13)
                        .background(LinearGradient(gradient: Gradient(colors: [KissStyle.pink, KissStyle.violet]), startPoint: .leading, endPoint: .trailing))
                        .clipShape(Capsule())
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 28, style: .continuous).stroke(KissStyle.violet.opacity(0.10), lineWidth: 1))
    }

    private var actionBar: some View {
        HStack(alignment: .center, spacing: 0) {
            actionButton(symbol: "arrow.uturn.backward", tint: Color(red: 0.91, green: 0.68, blue: 0.25), size: 48) {
                rewind()
            }
            .disabled(actionHistory.isEmpty || isProcessingDecision)
            Spacer()
            actionButton(symbol: "xmark", tint: Color(red: 0.95, green: 0.31, blue: 0.42), size: 58) {
                choosePass()
            }
            Spacer()
            actionButton(symbol: "star.fill", tint: Color(red: 0.35, green: 0.62, blue: 0.91), size: 48) {
                chooseSuperLike()
            }
            Spacer()
            actionButton(symbol: "heart.fill", tint: Color(red: 0.16, green: 0.72, blue: 0.53), size: 58) {
                chooseLike()
            }
        }
    }

    private func actionButton(symbol: String, tint: Color, size: CGFloat, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: size == 58 ? 21 : 17, weight: .bold))
                .foregroundColor(tint)
                .frame(width: size, height: size)
                .background(Color.white)
                .clipShape(Circle())
                .shadow(color: tint.opacity(0.20), radius: 13, y: 6)
                .overlay(Circle().stroke(tint.opacity(0.12), lineWidth: 1))
        }
        .buttonStyle(PlainButtonStyle())
    }

    private var bottomNavigation: some View {
        HStack {
            tabItem("Discover", symbol: "suit.heart.fill") { selectedTab = "Discover" }
            Spacer()
            tabItem("Likes", symbol: "heart") { showLikes = true; selectedTab = "Likes" }
            Spacer()
            tabItem("Chats", symbol: "bubble.left.and.bubble.right") { showMessages = true; selectedTab = "Chats" }
            Spacer()
            tabItem("Profile", symbol: "person.crop.circle") { showProfile = true; selectedTab = "Profile" }
        }
        .padding(.horizontal, 28)
        .padding(.top, 13)
        .padding(.bottom, 8)
        .background(Color.white)
        .overlay(Rectangle().fill(KissStyle.ink.opacity(0.06)).frame(height: 1), alignment: .top)
    }

    private func tabItem(_ title: String, symbol: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 5) {
                Image(systemName: symbol).font(.system(size: 18, weight: .semibold))
                Text(title).font(.system(size: 10, weight: .semibold))
            }
            .foregroundColor(selectedTab == title ? KissStyle.pink : KissStyle.muted)
        }
        .buttonStyle(PlainButtonStyle())
    }

    private var matchOverlay: some View {
        ZStack {
            Color.black.opacity(0.78).edgesIgnoringSafeArea(.all)
            VStack(spacing: 17) {
                Image(systemName: "heart.circle.fill")
                    .font(.system(size: 82))
                    .foregroundColor(KissStyle.pink)
                Text(decisionFeedbackTitle)
                    .font(.system(size: 12, weight: .heavy, design: .rounded))
                    .tracking(2.5)
                    .foregroundColor(.white.opacity(0.8))
                Text(decisionFeedbackHeadline)
                    .font(.system(size: 34, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                Text("Saved in this local demo only. This is not a real like or match.")
                    .font(.system(size: 14))
                    .multilineTextAlignment(.center)
                    .foregroundColor(.white.opacity(0.75))
                    .padding(.horizontal, 24)
                Button(action: { showDecisionFeedback = false }) {
                    Text("Keep discovering")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(LinearGradient(gradient: Gradient(colors: [KissStyle.pink, KissStyle.violet]), startPoint: .leading, endPoint: .trailing))
                        .clipShape(Capsule())
                }
                .padding(.top, 8)
            }
            .padding(30)
        }
    }

    private var decisionFeedbackTitle: String {
        switch lastDecision {
        case .some(.liked): return "LIKE SAVED"
        case .some(.superLiked): return "SUPER LIKE SAVED"
        case .some(.passed), .none: return "DECISION SAVED"
        }
    }

    private var decisionFeedbackHeadline: String {
        switch lastDecision {
        case .some(.liked): return "Nice choice!"
        case .some(.superLiked): return "Standout choice!"
        case .some(.passed), .none: return "Keep exploring"
        }
    }

    private func choosePass() {
        recordDecision(.passed, offset: CGSize(width: -500, height: 20))
    }

    private func chooseLike() {
        recordDecision(.liked, offset: CGSize(width: 500, height: 20))
    }

    private func chooseSuperLike() {
        recordDecision(.superLiked, offset: CGSize(width: 0, height: -500))
    }

    private func recordDecision(_ decision: KissDiscoveryDecision, offset: CGSize) {
        guard !isProcessingDecision, let profile = currentProfile else { return }

        isProcessingDecision = true
        decisions[profile.id] = decision
        actionHistory.append(KissDiscoveryAction(profileID: profile.id, decision: decision))
        persistDiscoveryState()

        withAnimation(.spring()) { dragOffset = offset }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.18) {
            dragOffset = .zero
            isProcessingDecision = false
            if case .passed = decision {
                showDecisionFeedback = false
            } else {
                showDecisionFeedback = true
            }
        }
    }

    private func rewind() {
        guard !isProcessingDecision, let lastAction = actionHistory.popLast() else { return }
        decisions.removeValue(forKey: lastAction.profileID)
        persistDiscoveryState()
        withAnimation(.spring()) {
            dragOffset = .zero
            showDecisionFeedback = false
        }
    }

    private func resetDemoDeck() {
        decisions.removeAll()
        actionHistory.removeAll()
        persistDiscoveryState()
        dragOffset = .zero
        showDecisionFeedback = false
        isProcessingDecision = false
    }
}

private struct KissDiscoveryPreferencesView: View {
    @Environment(\.presentationMode) private var presentationMode
    @Binding var minimumAge: Double
    @Binding var maximumAge: Double
    @Binding var maximumDistance: Double
    let onReset: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 22) {
            HStack {
                VStack(alignment: .leading, spacing: 5) {
                    Text("YOUR DISCOVERY")
                        .font(.system(size: 10, weight: .heavy, design: .rounded))
                        .tracking(2)
                        .foregroundColor(KissStyle.pink)
                    Text("Preferences")
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundColor(KissStyle.ink)
                }
                Spacer()
                Button(action: { presentationMode.wrappedValue.dismiss() }) {
                    Image(systemName: "xmark")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(KissStyle.muted)
                        .frame(width: 34, height: 34)
                        .background(Color.white)
                        .clipShape(Circle())
                }
                .accessibilityLabel("Close preferences")
            }

            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text("Age range")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(KissStyle.ink)
                    Spacer()
                    Text("\(Int(minimumAge))–\(Int(maximumAge))")
                        .font(.system(size: 15, weight: .bold, design: .rounded))
                        .foregroundColor(KissStyle.pink)
                }
                VStack(spacing: 8) {
                    Slider(value: $minimumAge, in: 18...Double(maximumAge), step: 1)
                    Slider(value: $maximumAge, in: Double(minimumAge)...60, step: 1)
                }
                Text("Choose the youngest and oldest ages you want to discover.")
                    .font(.system(size: 12))
                    .foregroundColor(KissStyle.muted)
            }

            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text("Maximum distance")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(KissStyle.ink)
                    Spacer()
                    Text("\(Int(maximumDistance)) km")
                        .font(.system(size: 15, weight: .bold, design: .rounded))
                        .foregroundColor(KissStyle.pink)
                }
                Slider(value: $maximumDistance, in: 5...100, step: 5)
                Text("Only show demo profiles within this distance.")
                    .font(.system(size: 12))
                    .foregroundColor(KissStyle.muted)
            }

            Button(action: onReset) {
                Text("Reset to defaults")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(KissStyle.pink)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 13)
                    .background(KissStyle.pink.opacity(0.08))
                    .clipShape(Capsule())
            }

            Spacer(minLength: 0)
        }
        .padding(24)
        .padding(.top, 12)
        .background(KissStyle.canvas.edgesIgnoringSafeArea(.all))
    }
}

private struct KissOnboardingView: View {
    @State private var page = 0
    let onComplete: () -> Void

    private let pages: [(eyebrow: String, title: String, detail: String, symbol: String)] = [
        ("WELCOME TO KISS", "Find your spark.", "Meet people nearby and discover the little things you have in common.", "heart.fill"),
        ("MAKE IT MEANINGFUL", "More than a swipe.", "Start with shared interests, genuine curiosity, and conversations that feel natural.", "sparkles"),
        ("YOUR STORY, YOUR PACE", "Take it at your pace.", "Choose who you connect with. Your experience should always feel comfortable and in your control.", "hand.raised.fill")
    ]

    private var currentPage: (eyebrow: String, title: String, detail: String, symbol: String) {
        pages[page]
    }

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                KissStyle.canvas.edgesIgnoringSafeArea(.all)

                Circle()
                    .fill(KissStyle.pink.opacity(0.10))
                    .frame(width: geometry.size.width * 0.82)
                    .blur(radius: 2)
                    .offset(x: geometry.size.width * 0.38, y: -geometry.size.height * 0.31)

                Circle()
                    .fill(KissStyle.violet.opacity(0.09))
                    .frame(width: geometry.size.width * 0.72)
                    .blur(radius: 2)
                    .offset(x: -geometry.size.width * 0.42, y: geometry.size.height * 0.36)

                VStack(spacing: 0) {
                    HStack(spacing: 9) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 13)
                                .fill(LinearGradient(gradient: Gradient(colors: [KissStyle.pink, KissStyle.violet]), startPoint: .topLeading, endPoint: .bottomTrailing))
                                .frame(width: 38, height: 38)
                            Image(systemName: "heart.fill")
                                .font(.system(size: 18, weight: .bold))
                                .foregroundColor(.white)
                        }
                        Text("Kiss")
                            .font(.system(size: 25, weight: .heavy, design: .rounded))
                            .foregroundColor(KissStyle.ink)
                        Spacer()
                        Button(action: onComplete) {
                            Text("Skip")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(KissStyle.muted)
                                .padding(.vertical, 10)
                                .padding(.leading, 12)
                        }
                        .accessibilityLabel("Skip onboarding")
                    }
                    .padding(.top, 14)

                    Spacer(minLength: 24)

                    ZStack {
                        Circle()
                            .fill(LinearGradient(gradient: Gradient(colors: [KissStyle.pink.opacity(0.14), KissStyle.violet.opacity(0.14)]), startPoint: .topLeading, endPoint: .bottomTrailing))
                            .frame(width: min(geometry.size.width * 0.66, 270), height: min(geometry.size.width * 0.66, 270))

                        Circle()
                            .stroke(Color.white.opacity(0.9), lineWidth: 1)
                            .frame(width: min(geometry.size.width * 0.53, 218), height: min(geometry.size.width * 0.53, 218))

                        Image(systemName: currentPage.symbol)
                            .font(.system(size: 76, weight: .medium))
                            .foregroundColor(KissStyle.pink)
                            .shadow(color: KissStyle.pink.opacity(0.20), radius: 18, y: 8)
                            .id(page)
                            .transition(.scale.combined(with: .opacity))
                    }
                    .frame(maxWidth: .infinity)
                    .accessibilityHidden(true)

                    Spacer(minLength: 28)

                    VStack(spacing: 14) {
                        Text(currentPage.eyebrow)
                            .font(.system(size: 10, weight: .heavy, design: .rounded))
                            .tracking(2.2)
                            .foregroundColor(KissStyle.pink)

                        Text(currentPage.title)
                            .font(.system(size: 32, weight: .bold, design: .rounded))
                            .foregroundColor(KissStyle.ink)
                            .multilineTextAlignment(.center)
                            .minimumScaleFactor(0.8)
                            .lineLimit(2)

                        Text(currentPage.detail)
                            .font(.system(size: 15, weight: .regular))
                            .foregroundColor(KissStyle.muted)
                            .multilineTextAlignment(.center)
                            .lineSpacing(5)
                            .fixedSize(horizontal: false, vertical: true)
                            .frame(maxWidth: 310)
                    }
                    .padding(.horizontal, 22)
                    .id(page)
                    .transition(.opacity.combined(with: .move(edge: .bottom)))

                    Spacer(minLength: 26)

                    HStack(spacing: 8) {
                        ForEach(0..<pages.count, id: \.self) { index in
                            Capsule()
                                .fill(index == page ? KissStyle.pink : KissStyle.pink.opacity(0.18))
                                .frame(width: index == page ? 24 : 7, height: 7)
                        }
                    }
                    .accessibilityElement()
                    .accessibilityLabel("Page \(page + 1) of \(pages.count)")

                    Button(action: advance) {
                        HStack(spacing: 9) {
                            Text(page == pages.count - 1 ? "Get started" : "Continue")
                                .font(.system(size: 16, weight: .bold))
                            Image(systemName: "arrow.right")
                                .font(.system(size: 13, weight: .bold))
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 17)
                        .background(LinearGradient(gradient: Gradient(colors: [KissStyle.pink, KissStyle.violet]), startPoint: .leading, endPoint: .trailing))
                        .clipShape(Capsule())
                        .shadow(color: KissStyle.pink.opacity(0.22), radius: 15, y: 7)
                    }
                    .buttonStyle(PlainButtonStyle())
                    .padding(.top, 25)
                    .accessibilityHint(page == pages.count - 1 ? "Opens the discovery screen" : "Moves to the next introduction page")

                    Text("A little introduction before you explore.")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(KissStyle.muted.opacity(0.85))
                        .padding(.top, 13)
                        .padding(.bottom, 12)
                }
                .padding(.horizontal, 24)
            }
        }
    }

    private func advance() {
        if page < pages.count - 1 {
            withAnimation(.easeInOut(duration: 0.25)) { page += 1 }
        } else {
            onComplete()
        }
    }
}

private final class KissAuthManager: ObservableObject {
    static let shared = KissAuthManager()

    @Published private(set) var user: User?
    @Published private(set) var isLoading = false
    @Published var statusMessage: String?

    private var authListener: AuthStateDidChangeListenerHandle?

    private init() {
        user = Auth.auth().currentUser
        authListener = Auth.auth().addStateDidChangeListener { [weak self] _, user in
            DispatchQueue.main.async {
                self?.user = user
            }
        }
    }

    deinit {
        if let listener = authListener {
            Auth.auth().removeStateDidChangeListener(listener)
        }
    }

    func createAccount(email: String, password: String) {
        isLoading = true
        statusMessage = nil
        Auth.auth().createUser(withEmail: email, password: password) { [weak self] result, error in
            DispatchQueue.main.async {
                self?.isLoading = false
                if let error = error {
                    self?.statusMessage = error.localizedDescription
                    return
                }
                guard let user = result?.user else {
                    self?.statusMessage = "The account could not be created. Please try again."
                    return
                }
                user.sendEmailVerification { verificationError in
                    DispatchQueue.main.async {
                        if let verificationError = verificationError {
                            self?.statusMessage = "Account created, but the verification email could not be sent: \(verificationError.localizedDescription)"
                        } else {
                            self?.statusMessage = "Account created. Check your inbox to verify your email address."
                        }
                    }
                }
            }
        }
    }

    func signIn(email: String, password: String) {
        isLoading = true
        statusMessage = nil
        Auth.auth().signIn(withEmail: email, password: password) { [weak self] _, error in
            DispatchQueue.main.async {
                self?.isLoading = false
                self?.statusMessage = error?.localizedDescription ?? "You are signed in."
            }
        }
    }

    func sendPasswordReset(email: String) {
        guard !email.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            statusMessage = "Enter your email address first."
            return
        }
        isLoading = true
        Auth.auth().sendPasswordReset(withEmail: email) { [weak self] error in
            DispatchQueue.main.async {
                self?.isLoading = false
                self?.statusMessage = error?.localizedDescription ?? "If an account exists for that address, a password reset email has been sent."
            }
        }
    }

    func refreshEmailVerificationStatus() {
        guard let currentUser = Auth.auth().currentUser else { return }
        isLoading = true
        currentUser.reload { [weak self] error in
            DispatchQueue.main.async {
                self?.isLoading = false
                if let error = error {
                    self?.statusMessage = error.localizedDescription
                } else {
                    self?.user = Auth.auth().currentUser
                    self?.statusMessage = self?.user?.isEmailVerified == true
                        ? "Your email is verified."
                        : "Your email is not verified yet."
                }
            }
        }
    }

    func signOut() {
        do {
            try Auth.auth().signOut()
            statusMessage = "You have been signed out."
        } catch {
            statusMessage = error.localizedDescription
        }
    }
}

private struct KissAuthenticationView: View {
    @Environment(\.presentationMode) private var presentationMode
    @ObservedObject private var auth = KissAuthManager.shared
    @State private var email = ""
    @State private var password = ""
    @State private var isCreatingAccount = false

    private var normalizedEmail: String {
        email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    }

    var body: some View {
        NavigationView {
            Form {
                Section {
                    Picker("Account action", selection: $isCreatingAccount) {
                        Text("Sign in").tag(false)
                        Text("Create account").tag(true)
                    }
                    .pickerStyle(SegmentedPickerStyle())
                }

                Section(header: Text("EMAIL ACCOUNT")) {
                    TextField("Email address", text: $email)
                        .keyboardType(.emailAddress)
                        .textContentType(.emailAddress)
                        .autocapitalization(.none)
                        .disableAutocorrection(true)
                    SecureField("Password (at least 6 characters)", text: $password)
                        .textContentType(isCreatingAccount ? .newPassword : .password)
                }

                Section {
                    Button(action: submit) {
                        HStack {
                            Spacer()
                            Text(auth.isLoading ? "Please wait…" : (isCreatingAccount ? "Create account" : "Sign in"))
                                .fontWeight(.semibold)
                            Spacer()
                        }
                    }
                    .disabled(auth.isLoading || normalizedEmail.isEmpty || password.count < 6)

                    if !isCreatingAccount {
                        Button("Forgot password?") {
                            auth.sendPasswordReset(email: normalizedEmail)
                        }
                        .disabled(auth.isLoading || normalizedEmail.isEmpty)
                    }
                }

                if let message = auth.statusMessage {
                    Section {
                        Text(message)
                            .font(.footnote)
                            .foregroundColor(KissStyle.muted)
                    }
                }

                Section {
                    Text("Authentication uses Firebase Email/Password. Enable this provider in your Firebase Console before testing. New accounts receive an email verification message.")
                        .font(.footnote)
                        .foregroundColor(KissStyle.muted)
                }
            }
            .navigationBarTitle("Kiss account", displayMode: .inline)
            .navigationBarItems(trailing: Button("Done") {
                presentationMode.wrappedValue.dismiss()
            })
        }
    }

    private func submit() {
        guard normalizedEmail.contains("@") else {
            auth.statusMessage = "Enter a valid email address."
            return
        }
        guard password.count >= 6 else {
            auth.statusMessage = "Your password must contain at least 6 characters."
            return
        }
        if isCreatingAccount {
            auth.createAccount(email: normalizedEmail, password: password)
        } else {
            auth.signIn(email: normalizedEmail, password: password)
        }
    }
}

private struct KissProfileEditorView: View {
    @Environment(\.presentationMode) private var presentationMode
    @State private var profile: KissPersonalProfile
    @ObservedObject private var auth = KissAuthManager.shared
    @State private var showAuthentication = false
    let onSave: (KissPersonalProfile) -> Void

    init(profile: KissPersonalProfile, onSave: @escaping (KissPersonalProfile) -> Void) {
        _profile = State(initialValue: profile)
        self.onSave = onSave
    }

    private var cleanedProfile: KissPersonalProfile {
        var value = profile
        value.name = value.name.trimmingCharacters(in: .whitespacesAndNewlines)
        value.city = value.city.trimmingCharacters(in: .whitespacesAndNewlines)
        value.bio = value.bio.trimmingCharacters(in: .whitespacesAndNewlines)
        value.interests = value.interests.trimmingCharacters(in: .whitespacesAndNewlines)
        value.photoURL = value.photoURL.trimmingCharacters(in: .whitespacesAndNewlines)
        return value
    }

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("ACCOUNT")) {
                    if let user = auth.user {
                        HStack(spacing: 8) {
                            Image(systemName: "checkmark.shield.fill")
                                .foregroundColor(KissStyle.pink)
                            Text(user.email ?? "Signed in")
                                .foregroundColor(KissStyle.ink)
                        }
                        Text(user.isEmailVerified ? "Email verified" : "Email not verified yet")
                            .font(.footnote)
                            .foregroundColor(KissStyle.muted)
                        if !user.isEmailVerified {
                            Button("Resend verification email") {
                                user.sendEmailVerification { error in
                                    DispatchQueue.main.async {
                                        auth.statusMessage = error?.localizedDescription ?? "Verification email sent."
                                    }
                                }
                            }
                            Button("I've verified my email — refresh status") {
                                auth.refreshEmailVerificationStatus()
                            }
                        }
                        Button(action: { auth.signOut() }) {
                            Text("Sign out").foregroundColor(.red)
                        }
                        if let message = auth.statusMessage {
                            Text(message).font(.footnote).foregroundColor(KissStyle.muted)
                        }
                    } else {
                        Text("Sign in or create an account to establish your identity.")
                            .font(.footnote)
                            .foregroundColor(KissStyle.muted)
                        Button("Sign in or create account") {
                            showAuthentication = true
                        }
                    }
                }

                Section(header: Text("YOUR DETAILS")) {
                    TextField("Display name", text: $profile.name)
                        .textContentType(.name)
                    Stepper(value: $profile.age, in: 18...99) {
                        HStack {
                            Text("Age")
                            Spacer()
                            Text(String(profile.age)).foregroundColor(KissStyle.muted)
                        }
                    }
                    TextField("City", text: $profile.city)
                        .textContentType(.addressCity)
                }

                Section(header: Text("ABOUT YOU")) {
                    ZStack(alignment: .topLeading) {
                        if profile.bio.isEmpty {
                            Text("A few words about yourself...")
                                .foregroundColor(.secondary)
                                .padding(.top, 8)
                                .padding(.leading, 5)
                        }
                        TextEditor(text: $profile.bio).frame(minHeight: 110)
                    }
                    TextField("Interests, separated by commas", text: $profile.interests)
                }

                Section(header: Text("PROFILE PHOTO")) {
                    TextField("Image URL (optional)", text: $profile.photoURL)
                        .keyboardType(.URL)
                        .autocapitalization(.none)
                }

                Section {
                    HStack(alignment: .top, spacing: 10) {
                        Image(systemName: "lock.shield").foregroundColor(KissStyle.pink)
                        Text("Your profile details are still saved only on this device. Firebase handles account credentials; cloud profile sync and photo uploads are not connected yet.")
                            .font(.footnote)
                            .foregroundColor(KissStyle.muted)
                    }
                    .padding(.vertical, 4)
                }
            }
            .navigationBarTitle("Your profile", displayMode: .inline)
            .sheet(isPresented: $showAuthentication) {
                KissAuthenticationView()
            }
            .navigationBarItems(
                leading: Button("Cancel") { presentationMode.wrappedValue.dismiss() },
                trailing: Button("Save") {
                    onSave(cleanedProfile)
                    presentationMode.wrappedValue.dismiss()
                }
                .disabled(!cleanedProfile.isComplete)
            )
        }
    }
}

private struct KissInfoSheet: View {
    @Environment(\.presentationMode) private var presentationMode
    let symbol: String
    let title: String
    let subtitle: String

    var body: some View {
        VStack(spacing: 18) {
            Capsule().fill(KissStyle.muted.opacity(0.25)).frame(width: 38, height: 5).padding(.top, 12)
            Image(systemName: symbol)
                .font(.system(size: 34, weight: .semibold))
                .foregroundColor(KissStyle.pink)
                .padding(.top, 20)
            Text(title)
                .font(.system(size: 25, weight: .bold, design: .rounded))
                .foregroundColor(KissStyle.ink)
            Text(subtitle)
                .font(.system(size: 15))
                .multilineTextAlignment(.center)
                .foregroundColor(KissStyle.muted)
                .padding(.horizontal, 24)
            Button(action: { presentationMode.wrappedValue.dismiss() }) {
                Text("Got it")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 15)
                    .background(KissStyle.pink)
                    .clipShape(Capsule())
            }
            .padding(.horizontal, 28)
            Spacer()
        }
        .background(KissStyle.canvas.edgesIgnoringSafeArea(.all))
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}

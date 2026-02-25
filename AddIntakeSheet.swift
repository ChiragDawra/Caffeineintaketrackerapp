import SwiftUI

struct AddIntakeSheet: View {
    @EnvironmentObject var store: CaffeineStore
    @Binding var isPresented: Bool

    @State private var selectedCategory: DrinkCategory = .coffee
    @State private var selectedPreset: DrinkPreset? = nil
    @State private var customName: String = ""
    @State private var selectedType: DrinkType = .coffee
    @State private var caffeineAmount: Double = 95
    @State private var selectedTime: Date = Date()
    @State private var showCustomForm = false
    @State private var confirmPressed = false

    enum DrinkCategory: String, CaseIterable {
        case coffee = "Coffee"
        case tea = "Tea"
        case energy = "Energy"
        case soda = "Soda"
        case custom = "Custom"

        var icon: String {
            switch self {
            case .coffee: return "☕"
            case .tea: return "🍵"
            case .energy: return "⚡"
            case .soda: return "🥤"
            case .custom: return "✏️"
            }
        }

        var presets: [DrinkPreset] {
            switch self {
            case .coffee:
                return DrinkPreset.presets.filter { $0.type == .coffee || $0.type == .espresso }
            case .tea:
                return DrinkPreset.presets.filter { $0.type == .tea }
            case .energy:
                return DrinkPreset.presets.filter { $0.type == .energyDrink }
            case .soda:
                return DrinkPreset.presets.filter { $0.type == .soda }
            case .custom:
                return []
            }
        }

        var defaultType: DrinkType {
            switch self {
            case .coffee: return .coffee
            case .tea: return .tea
            case .energy: return .energyDrink
            case .soda: return .soda
            case .custom: return .other
            }
        }
    }

    var canAdd: Bool {
        if selectedCategory == .custom {
            return !customName.isEmpty
        }
        return selectedPreset != nil
    }

    var addButtonLabel: String {
        if selectedCategory == .custom {
            return customName.isEmpty ? "Enter a name above" : "Add \(customName)"
        }
        if let p = selectedPreset {
            return "Add \(p.name)"
        }
        return "Select a drink"
    }

    var body: some View {
        NavigationView {
            ZStack {
                AppTheme.bgSecondary.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 0) {
                        // Drag indicator
                        RoundedRectangle(cornerRadius: 3)
                            .fill(AppTheme.border)
                            .frame(width: 40, height: 4)
                            .padding(.top, 12)
                            .padding(.bottom, 20)

                        VStack(spacing: 20) {

                            // ── CATEGORY TABS ──────────────────────────────
                            VStack(alignment: .leading, spacing: 10) {
                                Text("Category")
                                    .font(AppFont.caption(12))
                                    .foregroundColor(AppTheme.textMuted)
                                    .textCase(.uppercase)
                                    .kerning(0.8)
                                    .padding(.horizontal, 16)

                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 10) {
                                        ForEach(DrinkCategory.allCases, id: \.self) { cat in
                                            CategoryTab(
                                                category: cat,
                                                isSelected: selectedCategory == cat
                                            ) {
                                                withAnimation(.easeInOut(duration: 0.2)) {
                                                    selectedCategory = cat
                                                    selectedPreset = nil
                                                    customName = ""
                                                    if cat == .custom {
                                                        showCustomForm = true
                                                        selectedType = .other
                                                        caffeineAmount = 80
                                                    } else {
                                                        showCustomForm = false
                                                        selectedType = cat.defaultType
                                                    }
                                                }
                                            }
                                        }
                                    }
                                    .padding(.horizontal, 16)
                                }
                            }

                            // ── PRESETS GRID (for non-custom) ──────────────
                            if selectedCategory != .custom {
                                VStack(alignment: .leading, spacing: 12) {
                                    Text("Quick Add")
                                        .font(AppFont.headline(15))
                                        .foregroundColor(AppTheme.textPrimary)
                                        .padding(.horizontal, 16)

                                    if selectedCategory.presets.isEmpty {
                                        Text("No presets available")
                                            .font(AppFont.caption(13))
                                            .foregroundColor(AppTheme.textMuted)
                                            .padding(.horizontal, 16)
                                    } else {
                                        LazyVGrid(
                                            columns: [GridItem(.flexible()), GridItem(.flexible())],
                                            spacing: 10
                                        ) {
                                            ForEach(selectedCategory.presets) { preset in
                                                PresetCard(
                                                    preset: preset,
                                                    isSelected: selectedPreset?.id == preset.id
                                                ) {
                                                    withAnimation(.spring(response: 0.3)) {
                                                        selectedPreset = preset
                                                        customName = preset.name
                                                        selectedType = preset.type
                                                        caffeineAmount = preset.caffeine
                                                    }
                                                }
                                            }
                                        }
                                        .padding(.horizontal, 16)
                                    }
                                }
                            }

                            // ── CUSTOM FORM ────────────────────────────────
                            if selectedCategory == .custom || selectedPreset != nil {
                                Divider()
                                    .background(AppTheme.border)
                                    .padding(.horizontal, 16)

                                VStack(alignment: .leading, spacing: 16) {
                                    Text(selectedCategory == .custom ? "Custom Drink" : "Customize")
                                        .font(AppFont.headline(16))
                                        .foregroundColor(AppTheme.textPrimary)

                                    // Name field
                                    VStack(alignment: .leading, spacing: 6) {
                                        Text("Drink Name")
                                            .font(AppFont.caption(12))
                                            .foregroundColor(AppTheme.textMuted)
                                        TextField("e.g. Morning Latte", text: $customName)
                                            .font(AppFont.body(15))
                                            .foregroundColor(AppTheme.textPrimary)
                                            .padding(12)
                                            .background(AppTheme.bgTertiary)
                                            .clipShape(RoundedRectangle(cornerRadius: 10))
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 10)
                                                    .stroke(AppTheme.border, lineWidth: 1)
                                            )
                                    }

                                    // Drink Type (custom only)
                                    if selectedCategory == .custom {
                                        VStack(alignment: .leading, spacing: 6) {
                                            Text("Drink Type")
                                                .font(AppFont.caption(12))
                                                .foregroundColor(AppTheme.textMuted)
                                            ScrollView(.horizontal, showsIndicators: false) {
                                                HStack(spacing: 8) {
                                                    ForEach(DrinkType.allCases, id: \.self) { type in
                                                        DrinkTypeChip(type: type, isSelected: selectedType == type) {
                                                            selectedType = type
                                                        }
                                                    }
                                                }
                                            }
                                        }
                                    }

                                    // Caffeine amount
                                    VStack(alignment: .leading, spacing: 8) {
                                        HStack {
                                            Text("Caffeine Amount")
                                                .font(AppFont.caption(12))
                                                .foregroundColor(AppTheme.textMuted)
                                            Spacer()
                                            Text(String(format: "%.0f mg", caffeineAmount))
                                                .font(AppFont.headline(14))
                                                .foregroundColor(AppTheme.brand)
                                                .monospacedDigit()
                                        }

                                        // Visual caffeine gauge
                                        ZStack(alignment: .leading) {
                                            RoundedRectangle(cornerRadius: 6)
                                                .fill(AppTheme.bgTertiary)
                                                .frame(height: 10)
                                            RoundedRectangle(cornerRadius: 6)
                                                .fill(
                                                    LinearGradient(
                                                        colors: caffeineGradient,
                                                        startPoint: .leading,
                                                        endPoint: .trailing
                                                    )
                                                )
                                                .frame(width: max(10, CGFloat(caffeineAmount / 500)) * (UIScreen.main.bounds.width - 64), height: 10)
                                                .animation(.easeOut(duration: 0.2), value: caffeineAmount)
                                        }

                                        Slider(value: $caffeineAmount, in: 0...500, step: 5)
                                            .tint(AppTheme.brand)

                                        HStack {
                                            Text("0 mg").font(AppFont.caption(10)).foregroundColor(AppTheme.textMuted)
                                            Spacer()
                                            Text("500 mg").font(AppFont.caption(10)).foregroundColor(AppTheme.textMuted)
                                        }
                                    }

                                    // Time picker
                                    VStack(alignment: .leading, spacing: 6) {
                                        Text("Time")
                                            .font(AppFont.caption(12))
                                            .foregroundColor(AppTheme.textMuted)
                                        HStack {
                                            Image(systemName: "clock")
                                                .foregroundColor(AppTheme.brand)
                                                .font(.system(size: 14))
                                            DatePicker("", selection: $selectedTime, displayedComponents: .hourAndMinute)
                                                .datePickerStyle(.compact)
                                                .labelsHidden()
                                                .colorScheme(.dark)
                                        }
                                        .padding(12)
                                        .background(AppTheme.bgTertiary)
                                        .clipShape(RoundedRectangle(cornerRadius: 10))
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 10)
                                                .stroke(AppTheme.border, lineWidth: 1)
                                        )
                                    }
                                }
                                .padding(.horizontal, 16)
                            }

                            // ── ADD BUTTON ─────────────────────────────────
                            VStack(spacing: 10) {
                                Button {
                                    if canAdd {
                                        withAnimation(.spring(response: 0.3)) {
                                            confirmPressed = true
                                        }
                                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                                            addEntry()
                                        }
                                    }
                                } label: {
                                    HStack(spacing: 8) {
                                        Image(systemName: confirmPressed ? "checkmark" : "plus")
                                            .font(.system(size: 16, weight: .bold))
                                        Text(canAdd ? addButtonLabel : "Select a drink above")
                                            .font(AppFont.headline(16))
                                    }
                                    .foregroundColor(canAdd ? .black : AppTheme.textMuted)
                                    .frame(maxWidth: .infinity)
                                    .padding(16)
                                    .background(
                                        canAdd
                                        ? LinearGradient(
                                            colors: [AppTheme.brand, AppTheme.brandDark],
                                            startPoint: .leading,
                                            endPoint: .trailing
                                          )
                                        : LinearGradient(
                                            colors: [AppTheme.bgTertiary, AppTheme.bgTertiary],
                                            startPoint: .leading,
                                            endPoint: .trailing
                                          )
                                    )
                                    .clipShape(RoundedRectangle(cornerRadius: 14))
                                    .shadow(color: canAdd ? AppTheme.brand.opacity(0.3) : .clear, radius: 10, y: 4)
                                    .scaleEffect(confirmPressed ? 0.97 : 1.0)
                                    .animation(.spring(response: 0.2), value: confirmPressed)
                                }

                                if canAdd {
                                    // Caffeine summary preview
                                    HStack(spacing: 8) {
                                        Image(systemName: "info.circle")
                                            .font(.system(size: 11))
                                            .foregroundColor(AppTheme.textMuted)
                                        Text("This will add \(Int(caffeineAmount)) mg to today's total")
                                            .font(AppFont.caption(11))
                                            .foregroundColor(AppTheme.textMuted)
                                    }
                                }
                            }
                            .padding(.horizontal, 16)
                        }
                        .padding(.bottom, 40)
                    }
                }
            }
            .navigationTitle("Add Caffeine Intake")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        isPresented = false
                    }
                    .foregroundColor(AppTheme.textSecondary)
                }
            }
        }
        .preferredColorScheme(.dark)
    }

    var caffeineGradient: [Color] {
        if caffeineAmount < 150 { return [AppTheme.statusGood.opacity(0.7), AppTheme.statusGood] }
        if caffeineAmount < 300 { return [AppTheme.statusWarn.opacity(0.7), AppTheme.statusWarn] }
        return [AppTheme.statusBad.opacity(0.7), AppTheme.statusBad]
    }

    private func addEntry() {
        let name: String
        if selectedCategory == .custom {
            name = customName.isEmpty ? selectedType.rawValue : customName
        } else {
            name = customName.isEmpty ? (selectedPreset?.name ?? selectedType.rawValue) : customName
        }

        let entry = CaffeineEntry(
            drinkName: name,
            drinkType: selectedType,
            caffeineAmount: caffeineAmount,
            servingSize: 240,
            timestamp: selectedTime
        )
        store.addEntry(entry)
        isPresented = false
    }
}

// MARK: - Category Tab

struct CategoryTab: View {
    let category: AddIntakeSheet.DrinkCategory
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                ZStack {
                    RoundedRectangle(cornerRadius: 14)
                        .fill(isSelected ? AppTheme.brand.opacity(0.2) : AppTheme.bgCard)
                        .frame(width: 56, height: 56)
                        .overlay(
                            RoundedRectangle(cornerRadius: 14)
                                .stroke(
                                    isSelected ? AppTheme.brand : AppTheme.border,
                                    lineWidth: isSelected ? 1.5 : 1
                                )
                        )
                    Text(category.icon)
                        .font(.system(size: 26))
                }
                Text(category.rawValue)
                    .font(AppFont.caption(11))
                    .foregroundColor(isSelected ? AppTheme.brand : AppTheme.textMuted)
            }
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Preset Card

struct PresetCard: View {
    let preset: DrinkPreset
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(preset.type.icon)
                        .font(.system(size: 24))
                    Spacer()
                    if isSelected {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(AppTheme.brand)
                            .font(.system(size: 16))
                            .transition(.scale.combined(with: .opacity))
                    }
                }
                Text(preset.name)
                    .font(AppFont.caption(13))
                    .foregroundColor(AppTheme.textPrimary)
                    .lineLimit(1)
                HStack(spacing: 4) {
                    Text(String(format: "%.0f mg", preset.caffeine))
                        .font(AppFont.caption(11))
                        .foregroundColor(AppTheme.brand)
                    Text("·")
                        .foregroundColor(AppTheme.textMuted)
                    Text(preset.serving)
                        .font(AppFont.caption(11))
                        .foregroundColor(AppTheme.textMuted)
                }
            }
            .padding(14)
            .background(isSelected ? AppTheme.brand.opacity(0.12) : AppTheme.bgCard)
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(isSelected ? AppTheme.brand : AppTheme.border, lineWidth: isSelected ? 1.5 : 1)
            )
            .shadow(color: isSelected ? AppTheme.brand.opacity(0.2) : .clear, radius: 8, y: 2)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Drink Type Chip

struct DrinkTypeChip: View {
    let type: DrinkType
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Text(type.icon)
                    .font(.system(size: 14))
                Text(type.rawValue)
                    .font(AppFont.caption(12))
                    .foregroundColor(isSelected ? .black : AppTheme.textSecondary)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(isSelected ? AppTheme.brand : AppTheme.bgTertiary)
            .clipShape(Capsule())
            .overlay(
                Capsule()
                    .stroke(isSelected ? AppTheme.brand : AppTheme.border, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
}

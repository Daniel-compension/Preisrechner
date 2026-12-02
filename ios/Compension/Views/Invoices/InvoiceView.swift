import SwiftUI
import PhotosUI

struct InvoiceView: View {
    @EnvironmentObject var authManager: AuthManager
    @Environment(\.dismiss) private var dismiss

    @State private var submission = InvoiceSubmission()
    @State private var contracts: [Contract] = []
    @State private var selectedPhoto: PhotosPickerItem?
    @State private var receiptImage: UIImage?
    @State private var isSubmitting = false
    @State private var showSuccess = false
    @State private var errorMessage: String?

    var body: some View {
        NavigationStack {
            Form {
                // Vertrag auswählen
                Section("Vertrag") {
                    if contracts.isEmpty {
                        Text("Lade Verträge …")
                            .foregroundStyle(.secondary)
                    } else {
                        Picker("Vertrag", selection: $submission.contractId) {
                            Text("Bitte wählen …").tag("")
                            ForEach(contracts.filter { $0.insuranceType.uppercased() == "BKV" }) { c in
                                Text("\(c.insurer) (\(c.policyNumber))").tag(c.id)
                            }
                        }
                    }
                }

                // Kategorie
                Section("Leistungsart") {
                    Picker("Kategorie", selection: $submission.category) {
                        ForEach(InvoiceSubmission.InvoiceCategory.allCases, id: \.self) { cat in
                            Text(cat.rawValue).tag(cat)
                        }
                    }
                    .pickerStyle(.menu)
                }

                // Rechnungsdetails
                Section("Rechnungsdetails") {
                    DatePicker("Rechnungsdatum", selection: $submission.date, displayedComponents: .date)
                        .environment(\.locale, Locale(identifier: "de_DE"))
                    HStack {
                        Text("Betrag")
                        Spacer()
                        TextField("0,00", text: $submission.amount)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                        Text("€")
                            .foregroundStyle(.secondary)
                    }
                    TextField("Beschreibung (optional)", text: $submission.description, axis: .vertical)
                        .lineLimit(3...5)
                }

                // Beleg
                Section("Beleg hochladen") {
                    PhotosPicker(
                        selection: $selectedPhoto,
                        matching: .images,
                        photoLibrary: .shared()
                    ) {
                        HStack {
                            Image(systemName: "camera.fill")
                                .foregroundStyle(Color.pistachio)
                            Text(receiptImage == nil ? "Foto aufnehmen / auswählen" : "Foto ändern")
                        }
                    }
                    .onChange(of: selectedPhoto) { _, item in
                        Task {
                            if let data = try? await item?.loadTransferable(type: Data.self) {
                                receiptImage = UIImage(data: data)
                                submission.receiptImageData = data
                            }
                        }
                    }

                    if let img = receiptImage {
                        Image(uiImage: img)
                            .resizable()
                            .scaledToFit()
                            .frame(maxHeight: 200)
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                    }
                }

                if let err = errorMessage {
                    Section {
                        Label(err, systemImage: "exclamationmark.circle.fill")
                            .foregroundStyle(.red)
                            .font(.caption)
                    }
                }
            }
            .navigationTitle("Rechnung einreichen")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Einreichen") {
                        Task { await submit() }
                    }
                    .disabled(isSubmitting || submission.contractId.isEmpty || submission.amount.isEmpty)
                    .bold()
                }
                ToolbarItem(placement: .topBarLeading) {
                    Button("Abbrechen") { dismiss() }
                }
            }
            .overlay {
                if isSubmitting {
                    Color.black.opacity(0.3).ignoresSafeArea()
                    ProgressView("Wird eingereicht …")
                        .padding(32)
                        .background(Color.white)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                }
            }
            .task { await loadContracts() }
            .alert("Rechnung eingereicht ✓", isPresented: $showSuccess) {
                Button("OK") { dismiss() }
            } message: {
                Text("Ihre Rechnung wurde erfolgreich zur Erstattung eingereicht.")
            }
        }
    }

    private func loadContracts() async {
        do {
            let pid = authManager.currentUser?.personId
            contracts = try await APIClient.shared.fetchContracts(personId: pid)
        } catch {}
    }

    private func submit() async {
        isSubmitting = true
        errorMessage = nil
        let amountStr = submission.amount.replacingOccurrences(of: ",", with: ".")
        guard let amount = Double(amountStr) else {
            errorMessage = "Ungültiger Betrag"
            isSubmitting = false
            return
        }
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        let dateStr = formatter.string(from: submission.date)
        do {
            _ = try await APIClient.shared.submitInvoice(
                contractId: submission.contractId,
                description: submission.description,
                amount: amount,
                date: dateStr,
                category: submission.category.rawValue,
                imageData: submission.receiptImageData
            )
            showSuccess = true
        } catch {
            errorMessage = error.localizedDescription
        }
        isSubmitting = false
    }
}

#Preview {
    InvoiceView().environmentObject(AuthManager())
}

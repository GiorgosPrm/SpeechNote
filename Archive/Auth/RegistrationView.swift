

import SwiftUI
import SpeechNoteSharedDTO

struct RegistrationView: View {
    
    @EnvironmentObject private var model: SpeechNoteModel
    @EnvironmentObject private var appState: AppState
    
    @State private var username: String = ""
    @State private var password: String = ""
    @State private var errorMessage: String = ""
    
    private var isFormValid: Bool {
        username.isEmptyOrWhiteSpace && !password.isEmptyOrWhiteSpace && (password.count >= 6 && password.count <= 10)
    }
    
    private func register() async {
        do {
            let registerResponseDTO = try await model.register(username: username, password: password)
            if !registerResponseDTO.error{
                // home screen
                appState.routes.append(.login)
            } else {
                errorMessage = registerResponseDTO.reason ?? ""
            }
            
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    
    var body: some View {
        Form {
            TextField("username", text: $username)
                .textFieldStyle(.roundedBorder)
                .textInputAutocapitalization(.never)
                .keyboardType(.emailAddress)
            SecureField("upassword", text: $password)
                .textFieldStyle(.roundedBorder)
                .textInputAutocapitalization(.never)
                .keyboardType(.emailAddress)
            
            HStack{
                Button("Register"){
                    
                }
                .buttonStyle(.borderless)
                .disabled(!isFormValid)
                Spacer()
                
                Button("Log In") {
                    appState.routes.append(.login)
                }.buttonStyle(.borderless)
                
                Text(errorMessage)
            }
            .navigationTitle("Registration")
        }
    }
}

struct RegistrationScreenContainer: View {
    
    @EnvironmentObject private var model: SpeechNoteModel
    @EnvironmentObject private var appState: AppState
    
    var body: some View {
        NavigationStack (path: $appState.routes){
            RegistrationView()
                .navigationDestination(for: Route.self) {route in
                    switch route {
                    case .register:
                        RegistrationView()
                    case .login:
                        LoginView()
                    case .homeScreen:
                        HomeScreen()
                    }
                }
        }
        .environmentObject(model)
        .environmentObject(appState)
    }
}
    
struct RegistrationView_Previews: PreviewProvider {
    static var previews: some View {
        RegistrationScreenContainer()
            .environmentObject(AppState())
            .environmentObject(SpeechNoteModel())
    }
}

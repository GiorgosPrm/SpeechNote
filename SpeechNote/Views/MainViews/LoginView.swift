
import SwiftUI
import SpeechNoteSharedDTO
 
struct LoginView: View {
    
    @EnvironmentObject private var model: SpeechNoteModel
    @EnvironmentObject private var appState: AppState
    
    @State private var username: String = ""
    @State private var password: String = ""
    @State private var errorMessage: String = ""
    
    private var isFormValid: Bool {
        username.isEmptyOrWhiteSpace && !password.isEmptyOrWhiteSpace
    }
    
    private func login() async {
        do {
            let loginResponseDTO = try await model.login(username: username,password: password)
            if loginResponseDTO.error {
                errorMessage = loginResponseDTO.reason ?? ""
            } else {
                appState.routes.append(.homeScreen)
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
                Button("LogIn"){
                    Task {
                        await login()
                    }
                }
                .buttonStyle(.borderless)
                .disabled(!isFormValid)
                Spacer()
                
                Text(errorMessage)
            }
            .navigationTitle("LogIn")
        }
    }
}

struct LoginView_Previews: PreviewProvider {
    static var previews: some View{
        NavigationStack{
            LoginView()
                .environmentObject(SpeechNoteModel())
                .environmentObject(AppState())
        }
    }
}
